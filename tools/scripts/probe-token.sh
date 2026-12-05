#!/bin/sh
# probe ว่า token ยังใช้ได้ไหม (ไม่ต้องรัน server)
cd "$HOME/.npm-global/lib/node_modules/@npcoder/puter-api" || exit 1
PUTER_API_TOKEN=$(cat "$HOME/.puter_token") node -e '
import("@heyputer/puter.js/src/init.cjs").then(async ({init})=>{
  const p = init(process.env.PUTER_API_TOKEN);
  try {
    const who = await p.auth.whoami({});
    console.log("WHOAMI OK:", JSON.stringify(who).slice(0,300));
  } catch(e) { console.log("WHOAMI FAIL:", e.message); }
  try {
    const r = await p.ai.chat([{role:"user",content:"Reply exactly: pong"}], {model:"infron:moonshotai/kimi-k3.1-pro:free", max_tokens:30});
    console.log("CHAT OK:", JSON.stringify(r.message?.content ?? r).slice(0,120));
  } catch(e) { console.log("CHAT FAIL:", e.message); }
});
' 2>&1 | tail -10
