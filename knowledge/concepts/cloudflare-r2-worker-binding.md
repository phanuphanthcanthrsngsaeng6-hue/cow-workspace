# Cloudflare R2 + Workers — การผูก binding

**สรุป**: วิธีทำให้ Worker เข้าถึง R2 bucket ผ่าน `env.<BINDING>`

## 1. ประกาศ binding ใน wrangler config

`wrangler.jsonc`:
```jsonc
{
  "r2_buckets": [
    { "binding": "MY_BUCKET", "bucket_name": "my-bucket" }
  ]
}
```
`wrangler.toml`:
```toml
[[r2_buckets]]
binding = "MY_BUCKET"
bucket_name = "my-bucket"
```
- `binding` ต้องเป็นชื่อตัวแปร JS ที่ถูกต้อง (ห้ามใช้ **`ASSETS`** — สงวนไว้)
- เลือกใช้ config อย่างใดอย่างหนึ่ง (jsonc **หรือ** toml) ไม่ใช่ทั้งคู่

## 2. ใช้ใน Worker
```js
export default {
  async fetch(request, env) {
    const obj = await env.MY_BUCKET.get("some-key");
    if (obj === null) return new Response("Not found", { status: 404 });
    return new Response(obj.body);
  }
};
```

## 3. Dev / Deploy
```bash
npx wrangler dev        # bucket จำลองในเครื่อง (default)
npx wrangler types      # (TS) gen types จาก binding
npx wrangler deploy
```

## หมายเหตุสำคัญ
- `wrangler dev` จำลอง bucket ในเครื่อง; อยากต่อ bucket จริงตอน dev → `"remote": true`
- bucket ใน jurisdiction (เช่น EU) → `"jurisdiction": "eu"`
- เพิ่มผ่าน dashboard ได้: Worker → Settings → Bindings → Add → R2 bucket
- ต้องมี credential: `wrangler login` หรือ env `CLOUDFLARE_API_TOKEN` (อย่า hardcode)

## เทมเพลตในเครื่องนี้
`~/cow/tmp/worker-r2-demo/` — โปรเจกต์พร้อมใช้ (jsonc + toml + src/index.js + package.json + README)

## อ้างอิง
- https://developers.cloudflare.com/r2/api/workers/workers-api-usage/
- https://developers.cloudflare.com/workers/wrangler/configuration/
