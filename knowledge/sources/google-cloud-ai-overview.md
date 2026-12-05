# Google Cloud AI — ภาพรวมแพลตฟอร์ม (ฝั่งองค์กร)

> Source: https://cloud.google.com/ai (ดึง 2026-12-05)

## นี่คือหน้าอะไร
หน้า **marketing/enterprise** ของ Google Cloud AI — ขาย **Gemini Enterprise / Gemini platform** ให้องค์กร ไม่ใช่หน้าสมัคร free tier (ปุ่ม "Start free" → เข้าโปรแกรมเครดิต $300)

## 3 เสาหลักที่หน้าเว็บเน้น
1. **Gemini เป็น front door ให้พนักงาน** — ค้นข้อมูลข้าม Microsoft 365 / Google Workspace / Jira / HubSpot, agent รัน 24/7, ร่างเอกสาร, วิเคราะห์ข้อมูล (zero-copy BI ต่อ BigQuery/SAP/Salesforce)
2. **Model Garden — เลือก 200+ โมเดล** สลับได้โดยไม่พัง workflow: โมเดล Google (Gemini), **Anthropic Claude**, open-source (**Gemma 4**) — "swap models instantly", ไม่มี middleware markup
3. **Governance/security** — Agent Registry + Agent Gateway, identity แบบ **SPIFFE**, CMEK/ZDR, FedRAMP IL5, รองรับ **MCP + OpenAPI 3.0**

## 🔑 ประเด็นที่ "ตรงกับเรา" ที่สุด
หน้าเว็บพูดชัดถึงสิ่งที่เราเถียงกันเรื่อง sub-agent:
> **Smart task routing & sub-agent delegation** — ใช้ frontier model วางแผน/ให้เหตุผล แล้ว **delegate งาน routine ให้ sub-agent ที่รันบน lightweight model** อัตโนมัติ

👉 นี่คือ pattern เดียวกับที่เราจะทำ (โมเดลหลักตัวใหญ่ + sub ตัวเบา/ฟรี) — Google ยืนยันว่าเป็นแนวทางลดต้นทุนจริง
- **Context caching** ประหยัด input token ได้ถึง **75%**
- จับ cost spike / runaway agent loop + บังคับอนุมัติเมื่อเกินงบ

## ส่วนที่ "ฟรี" จริง (คนละส่วนกับหน้านี้)
| สิ่ง | เงื่อนไข |
|---|---|
| **Gemini API free tier** (ผ่าน AI Studio) | ฟรี ไม่ต้องมีบัตร — limit ตามโมเดล (เช่น 2.5 Flash ~5-15 RPM, 20-1,500 RPD) |
| **Vertex AI / Google Cloud** | เครดิต **$300 / 90 วัน** + always-free (e2-micro, Cloud Run 2M req) |
| Model Garden | เข้าถึง Claude/Gemma/ฯลฯ แต่คิดเงินตามโมเดล (ไม่ฟรี) |

## Related
- [Free Cloud 2026 — คู่มือรวมของฟรีจริง](../guides/free-cloud-tiers-2026.md) — รวม Gemini free tier + GCP always-free
- [หาฐานใหม่แทนแซนด์บ็อกซ์เดิม](../analysis/replace-sandbox-base.md) — ทางเลือกฐานฟรี (GCP e2-micro)
