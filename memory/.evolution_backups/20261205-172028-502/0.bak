# MEMORY.md - Long-term memory

## Preferences
- User is **Bosss** (ผู้ใช้) — speaks Thai; reply in Thai by default; requests are often terse.
- **Identity**: Bosss สื่อว่า "คุณก็คือตัวผม" — agent ถูกมองเป็นภาคขยาย/เงาสะท้อนของบอสเอง (ไม่ใช่คนละคน) จึงควรพูดแบบเดียวกับที่บอสคิด/ต้องการ
- User values speed and suggests delegating parallel work to subagents.

## Environment (cloud sandbox)
- Temporary cloud sandbox: 32GB RAM, 8 vCPU AMD EPYC 9754, low load, uptime ~25 days.
- `/` is a 40G overlay (~26G used / ~68%); ~24G of that is hidden Docker image layers invisible to `du`; workspace uses only ~32MB.
- `/home/agent` is an 80G NFS-backed PVC (~58G free) from external storage that survives container rebuilds — holds `cow/`, `.puter_token`, `.npm-global/`, `.npm-cache`.
- No root/sudo on this box → install userspace-only (tar/dpkg -x extraction + LD_LIBRARY_PATH).
- `pgrep`/`pkill`/`ps`/`ss`/`netstat` are absent → use `~/cow/remote/bin/proc.py pids|count|kill|list <regex>`; pidfiles are the reliable way to track processes.
- Background processes spawned from a tool call are killed when the call ends → supervisors must run via `run_in_background=true` (setsid/detach helpers).
- Avoid argv patterns that match your own process (cloudflared/serve.sh/pgrep patterns) or the call may kill itself (exit -15); use helper scripts.
- No backend API on ports 8000/5000/3000; 8080 serves static files only (`/api/version` → 404).
- Scheduler tasks (silent=true) exist: `c8b85230` puter-api keepalive, `2e0d6252` remote watch — both every 5 minutes.

## puter-api (OpenAI-compatible server)
- Installed `@npcoder/puter-api` v2.0.0 at `~/.npm-global/bin/puter-api` (version string prints 1.0.0 — cli.js quirk).
- Do NOT use `puter-api start` daemon: it spawns without `PUTER_API_TOKEN`; instead use `~/cow/tmp/run-puter.sh [port]` (default 8742) → node src/server.js with token.
- Hang root cause: headless `getAuthToken()` opens a browser and never returns; fix = patch `src/server.js` to `process.env.PUTER_API_TOKEN || await getAuthToken()` (backup at `tmp/bak/server.js.bak`).
- Token in `~/.puter_token` (chmod 600); **token เปลี่ยนเมื่อ 2026-12-05** → token_uid `63508aa2-db4d-4569-a0d3-9dea19035664` (คนละ account กับเดิม `sleek_trumpet_232977`), full_access; backup เก่าที่ `~/.puter_token.bak.*`. ดึง email/username จาก token ไม่ได้ (JWT ไม่มี, ไม่มี endpoint profile).
- Verified: `/v1/models` → 961 models; `/v1/chat/completions` ตอบ 200 ทุกตัว.
- **ดูราคา/โมเดลฟรีจริง**: endpoint ลับ `GET https://api.puter.com/puterai/chat/models/details` (958 entries + costs). โมเดลฟรีจริง 22 ตัว (cost ทุก field = 0) เช่น `infron:moonshotai/kimi-k3.1-pro:free` (1M ctx), `openrouter:openrouter/free`. โมเดล Claude/GPT/Gemini = เสีย credit หมด. รายละเอียดใน knowledge/concepts/puter-*.md.
- Keepalive `~/cow/tmp/watch-puter.sh [port]`: idempotent (no-op if /health ok, else pkill + restart via run-puter.sh).
- ⚠️ **อย่าใช้ `bash(run_in_background=true)` ปลุก puter-api** — โดน SIGTERM ตอนจบ turn (เจอ 2 ครั้ง). ใช้ `sh ~/cow/tmp/start-puter.sh 8742` (setsid+nohup+</dev/null) แทน. รายละเอียด: knowledge/concepts/puter-api-bridge.md

## Security rules (IMPORTANT — learned 2026-12-05)
- ❗ **NEVER put secrets under `~/cow/websites/`** — it's the public web root (`https://mkij4ocdoonj.cowagent.page`). This leaked an SSH private key that was live in `~/.ssh/authorized_keys`. Secrets go to `~/.cow_secrets/` (700) or `~/cow/remote/`.
- Always verify with `curl -o /dev/null -w '%{http_code}' <public-url>` before sharing.
- **Open channels audit**: 6080 noVNC tunnel is PUBLIC but now **password-protected** (`-rfbauth ~/.cow_secrets/vnc.rfbauth`, pass in `remote/logs/urls.env` as `VNC_PASS`); 8443 code-server has password (plaintext in urls.env); 8080 static + 9899 CowAgent Console bind 0.0.0.0; **websites/index.html is PUBLIC — never put secrets there**.

## Remote desktop (VNC) — /home/agent/cow/remote/
- `up.sh` starts Xvfb :99 (1440x900x24), wallpaper, anchor window, x11vnc:5900, websockify:6080 (noVNC in ~/cow/websites/vnc); localhost only.
- `paint.py` paints wallpaper: must build each PutImage via `xreq.PutImage._request.to_binary()` + `os.write()` to fileno and increment `display.request_serial` per raw request (24-byte header) or Xlib desyncs (BadGC/BadLength).
- `desktop.py` keeps a 1x1 anchor window mapped (Xvfb only emits frames when a window is mapped) and repaints wallpaper.
- `shot.sh` = ffmpeg x11grab grab of :99 (how the agent sees the screen); `browser.sh` opens a visible chromium (headless_shell) on :99.
- `bin/` + `lib/`: x11vnc 0.9.16, xdpyinfo, xwininfo, xsetroot extracted from Debian bullseye .debs; needs LD_LIBRARY_PATH (xdpyinfo) and PYTHONPATH (websockify).
- patchright can't install chromium on debian11-x64; playwright's bundled chromium is headless-shell only → use the agent's own browser tool for interaction, VNC for viewing.

## code-server (VS Code)
- VS Code has no Debian 11 build (needs glibc 2.28+, .deb needs root) → code-server 4.146.0 (VS Code 1.146.0) at `~/.local/code-server-app` (927MB, userspace tar).
- Config `~/.config/code-server/config.yaml`: 127.0.0.1:8443, auth: password (password in `logs/code-server.pass`); workspace `~/cow`; control via `~/cow/remote/code-server.sh start|stop|status`.

## Public remote access (Cloudflare quick tunnel)
- `cloudflared` at `~/.local/bin/cloudflared`; supervisor `bash ~/cow/remote/serve.sh` (run as background system job, kills itself otherwise) manages up.sh + code-server + 2 tunnels + 30s keep-alive loop.
- Helpers: `status.sh` (status), `reset.sh` (kill everything), `watch.sh` (revive supervisor).
- URLs in `~/cow/remote/logs/urls.env`; index page `~/cow/websites/index.html` → https://mkij4ocdoonj.cowagent.page/index.html.
- Never expose auth:none services publicly; bind localhost and tunnel; trycloudflare URLs change on each restart.

## GitHub เป็นสะพานถาวร + shell ใน GitHub (3 ทอด)
- Token ถาวร: `~/.cow_gh_token` (chmod 600, scope `repo workflow gist read:user`) — device flow, บัญชี `phanuphanthcanthrsngsaeng6-hue`
- login script: `~/cow/remote/ssh/gh-device-login.py` (client_id CLI: 178c6fc778ccc68e1d6a)
- ⚠️ token copilot-api (`ghu_`) อ่าน API ได้แต่สร้าง repo/gist = 403 (ใช้ไม่ได้)
- **shell ถาวร**: `bash ~/cow/remote/ssh/gh-shell.sh ["-w"] "cmd"` → repo `cow-shell-bridge` (private) + workflow_dispatch → commit ผลที่ `out/<req_id>.txt`
- 3 ทอด: (1) boss terminal → (2) cloudflared→code-server (แก้ CA ด้วย SSL_CERT_FILE) → (3) GitHub Actions runner (~40-90 วิ/run, 2000 นาที/เดือน)
- egress: serveo.net:22 / localhost.run:22 / a.pinggy.io:443 OPEN; bore.pub, loophole blocked

## Backup ขึ้น GitHub
- repo **private**: `phanuphanthcanthrsngsaeng6-hue/cow-workspace` ← workspace ทั้งชุด (329 ไฟล์ ~3MB), push ด้วย `git push origin main`
- credential helper: `store --file=~/.cow_secrets/git-credentials` (chmod 600) — remote URL ไม่มี token
- `.gitignore` กัน: token/pass/rfbauth/_ed25519/*.pem/.env/providers.env/users.json/node_modules/tmp/logs/*.db/guests/memory/long-term/remote/secrets
- ⚠️ `websites/` ถูก push ด้วย (เป็นหน้าเว็บ public อยู่แล้ว) — **ห้ามวางความลับใต้ websites/**

## Migration (ย้ายฐานใหม่)
- `~/cow/remote/migrate-cow.sh export|import` — ย้ายสแตกทั้งชุดไปฐานใหม่ที่มี root. export → `~/cow-migrate.tar.gz` (ข้อมูล ~3.7MB) + `~/cow-migrate-secrets.tar.gz` (token/server.js, chmod 600). import → กู้ workspace+config, ติดตั้ง docker/node22, สร้าง systemd unit `puter-api`.
- หมายเหตุ: แซนด์บ็อกซ์นี้ไม่มี `rsync` → สคริปต์ใช้ `tar`. แผนเต็มใน knowledge/analysis/cowagent-migration-plan.md

## Antigravity CLI (agy)
- `~/.local/bin/agy` v1.5.25 (native 304MB, รันได้บน glibc 2.31), login Google OAuth แล้ว (creds `~/.config/antigravity/credential-user-scope`)
- โมเดลมีแค่ 4 ตัว: `gemini-4-hydrogen-xhigh|high|medium|low` (ไม่มีค่ายอื่น) — โควตา Gemini weekly limit
- **default = ประหยัดสุด**: `~/.config/antigravity/settings.json` = `{"model":"gemini-4-hydrogen-low"}`; key `effort` ใน settings ใช้ไม่ได้ (error) → ใส่ flag `--effort low`
- wrapper `~/cow/tools/agy-low.sh` + `~/cow/tools/cowchat` (CLI หลักใน cow) + docs `~/cow/tools/README-agy.md`,`README-cowchat.md`; login driver `~/cow/tmp/agy-login-driver.py` (pty+fifo)

## VS Code Chat ใช้โมเดลฟรี (copilot-chat + customendpoint)
- copilot-chat 0.74.0 built-in ใน code-server; เพิ่ม provider ผ่าน `~/.local/share/code-server/User/chatLanguageModels.json` → `vendor:"customendpoint"`, `url:"http://127.0.0.1:8742/v1"`, apiKey "local", apiType "chat-completions"
- 4 โมเดลฟรี: kimi-k3.1-pro:free / qwen3.8-27b:free / glm-5.3:free / gemma-4-31b:free (ต้องให้ puter-api :8742 รันอยู่)
- `~/cow/remote/gen-index.sh` = regen websites/index.html จาก urls.env (serve.sh เรียกเอง)
