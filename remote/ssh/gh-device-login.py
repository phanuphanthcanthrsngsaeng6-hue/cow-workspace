#!/usr/bin/env python3
"""GitHub device-flow login -> ได้ token ที่มี scope gist (สำหรับสะพานถาวร)"""
import json, sys, time, urllib.request, urllib.parse, os

CLIENT_ID = os.environ.get("GH_CLIENT_ID", "178c6fc778ccc68e1d6a")  # GitHub CLI public client_id
SCOPE = os.environ.get("GH_SCOPE", "gist read:user")
OUT = os.path.expanduser("~/.cow_gh_token")

def post(url, data):
    req = urllib.request.Request(url, data=urllib.parse.urlencode(data).encode(),
                                 headers={"Accept": "application/json", "User-Agent": "cow-bridge"})
    return json.load(urllib.request.urlopen(req, timeout=30))

dc = post("https://github.com/login/device/code",
          {"client_id": CLIENT_ID, "scope": SCOPE})
print("USER_CODE:", dc.get("user_code"))
print("VERIFY_URL:", dc.get("verification_uri"))
print("DEVICE_CODE:", dc.get("device_code"))
print("EXPIRES_IN:", dc.get("expires_in"), "INTERVAL:", dc.get("interval"))
interval = int(dc.get("interval", 5))
deadline = time.time() + int(dc.get("expires_in", 900))
while time.time() < deadline:
    time.sleep(interval)
    r = post("https://github.com/login/oauth/access_token",
             {"client_id": CLIENT_ID, "device_code": dc["device_code"],
              "grant_type": "urn:ietf:params:oauth:grant-type:device_code"})
    err = r.get("error")
    if err == "authorization_pending":
        continue
    if err == "slow_down":
        interval += 5; continue
    if err:
        print("ERROR:", err, r.get("error_description", "")); sys.exit(1)
    tok = r.get("access_token")
    if tok:
        with open(OUT, "w") as f: f.write(tok)
        os.chmod(OUT, 0o600)
        print("TOKEN_SAVED:", OUT, "scope=", r.get("scope"))
        sys.exit(0)
print("TIMEOUT")
sys.exit(2)
