#!/usr/bin/env python3
"""
agy-api — OpenAI-compatible HTTP server ที่ห่อ Antigravity CLI (agy)

Endpoints:
  GET  /health
  GET  /v1/models
  POST /v1/chat/completions

usage: python3 server.py [port]   (default 8743)
"""
import json
import os
import subprocess
import sys
import time
import uuid
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HOME = os.path.expanduser("~")
AGY = os.path.join(HOME, ".local", "bin", "agy")
ENV = dict(os.environ)
ENV["PATH"] = os.path.join(HOME, ".local", "bin") + ":" + ENV.get("PATH", "")

MODELS = [
    "gemini-4-hydrogen-low",
    "gemini-4-hydrogen-medium",
    "gemini-4-hydrogen-high",
    "gemini-4-hydrogen-xhigh",
]
DEFAULT_MODEL = "gemini-4-hydrogen-medium"

# effort ตามระดับโมเดล (ประหยัดสุดตามที่บอสต้องการ)
EFFORT = {
    "gemini-4-hydrogen-low": "low",
    "gemini-4-hydrogen-medium": "medium",
    "gemini-4-hydrogen-high": "high",
    "gemini-4-hydrogen-xhigh": "xhigh",
}


def messages_to_prompt(messages):
    """แปลง OpenAI messages -> prompt เดียว (system + history + user สุดท้าย)"""
    sys_parts, convo = [], []
    for m in messages:
        role = m.get("role", "user")
        content = m.get("content", "")
        if isinstance(content, list):  # multimodal -> เอาแต่ text
            content = " ".join(
                c.get("text", "") for c in content if isinstance(c, dict) and c.get("type") == "text"
            )
        if not content:
            continue
        if role == "system":
            sys_parts.append(content)
        elif role == "assistant":
            convo.append("Assistant: " + content)
        else:
            convo.append("User: " + content)

    parts = []
    if sys_parts:
        parts.append("[System instructions]\n" + "\n".join(sys_parts))
    if convo:
        parts.append("\n".join(convo))
    parts.append("ตอบเฉพาะคำตอบสุดท้าย ไม่ต้องอธิบายขั้นตอน ไม่ต้องใช้ tool")
    return "\n\n".join(parts)


def run_agy(prompt, model):
    effort = EFFORT.get(model, "low")
    cmd = [AGY, "--model", model, "--effort", effort, "--output-format", "json", "-p", prompt]
    t0 = time.time()
    try:
        p = subprocess.run(
            cmd, capture_output=True, text=True, timeout=300, env=ENV, stdin=subprocess.DEVNULL
        )
    except subprocess.TimeoutExpired:
        return None, "timeout (300s)", time.time() - t0
    out = (p.stdout or "").strip()
    if not out:
        err = (p.stderr or "").strip()[:800]
        return None, err or "empty output", time.time() - t0
    # stdout อาจมีหลายบรรทัด -> หา JSON object สุดท้าย
    data = None
    for line in reversed(out.splitlines()):
        line = line.strip()
        if line.startswith("{"):
            try:
                data = json.loads(line)
                break
            except json.JSONDecodeError:
                continue
    if data is None:
        return None, "cannot parse json: " + out[:400], time.time() - t0
    if data.get("status") != "SUCCESS":
        return None, json.dumps(data)[:600], time.time() - t0
    return data, None, time.time() - t0


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def _send(self, code, obj):
        body = json.dumps(obj, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        sys.stderr.write("[agy-api] " + fmt % args + "\n")

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "*")
        self.send_header("Access-Control-Allow-Methods", "GET,POST,OPTIONS")
        self.end_headers()

    def do_GET(self):
        if self.path.rstrip("/") in ("/health", ""):
            return self._send(200, {"status": "ok", "provider": "agy", "models": MODELS})
        if self.path.rstrip("/") == "/v1/models":
            now = int(time.time())
            return self._send(
                200,
                {
                    "object": "list",
                    "data": [
                        {"id": m, "object": "model", "created": now, "owned_by": "google-antigravity"}
                        for m in MODELS
                    ],
                },
            )
        return self._send(404, {"error": {"message": "not found"}})

    def do_POST(self):
        if self.path.rstrip("/") != "/v1/chat/completions":
            return self._send(404, {"error": {"message": "not found"}})
        try:
            n = int(self.headers.get("Content-Length", 0))
            req = json.loads(self.rfile.read(n) or b"{}")
        except Exception as e:
            return self._send(400, {"error": {"message": f"bad request: {e}"}})

        model = req.get("model") or DEFAULT_MODEL
        if model not in MODELS:
            model = DEFAULT_MODEL
        prompt = messages_to_prompt(req.get("messages", []))
        if not prompt.strip():
            return self._send(400, {"error": {"message": "empty messages"}})

        data, err, elapsed = run_agy(prompt, model)
        if err:
            return self._send(
                502, {"error": {"message": f"agy failed: {err}", "type": "upstream_error"}}
            )

        text = data.get("response", "")
        usage = data.get("usage", {})
        cid = "chatcmpl-" + uuid.uuid4().hex[:24]
        resp = {
            "id": cid,
            "object": "chat.completion",
            "created": int(time.time()),
            "model": model,
            "choices": [
                {"index": 0, "message": {"role": "assistant", "content": text}, "finish_reason": "stop"}
            ],
            "usage": {
                "prompt_tokens": usage.get("input_tokens", 0),
                "completion_tokens": usage.get("output_tokens", 0),
                "total_tokens": usage.get("total_tokens", 0),
            },
        }
        return self._send(200, resp)


def main():
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8743
    srv = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    sys.stderr.write(f"[agy-api] listening on http://127.0.0.1:{port}\n")
    srv.serve_forever()


if __name__ == "__main__":
    main()
