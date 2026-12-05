- 2026-12-05 收录 sources/cloud-is-free-project-3.md（ydamni/cloud-is-free Project 3：AWS Free Tier 上 ECS on EC2 + RDS MySQL + EFS，跑 phpMyAdmin/Metabase）。原文 11 个 part 已抓取解析（tmp/p3/）。
- 2026-12-05 新增 concepts/puter-model-catalog-pricing.md（Puter 隐藏 endpoint /puterai/chat/models/details 提供完整定价；允许列表 cost=0 才是真免费）+ concepts/puter-free-models.md（22 个真免费模型 + kimi-k3.1-pro:free 实测：1M 上下文可用、不支持 stream、偶发空回复）。
- 2026-12-05 新增 guides/free-cloud-tiers-2026.md（免费云总览：Compute/PaaS/DB/Object Storage/LLM 免费额度 + 各平台陷阱；来源 flaviocopes、Oracle OCI Guide、agentdeals、Cloudflare docs）。
- 2026-12-05 新增 analysis/replace-sandbox-base.md（替新底座方案：原沙箱 8vCPU/32GB/EPYC/avx512 但无 root、glibc 2.31、无 Docker、临时 overlay；候选 Oracle Always Free(12GB ARM)/Contabo $4.95/Netcup/Hetzner）。
- 2026-12-05 新增 analysis/cowagent-migration-plan.md + 脚本 remote/migrate-cow.sh（export/import；因沙箱无 rsync 改用 tar；secrets 分离到独立 tgz；import 在 root 主机上装 docker/node/systemd unit）。
- 2026-12-05 收录 sources/google-cloud-ai-overview.md（cloud.google.com/ai 企业版 Gemini 概览：Model Garden 200+ 模型、smart task routing/sub-agent、context caching 省 75%；免费部分=Gemini API free tier + GCP $300 试用）。
- 2026-12-05 新增 guides/gcp-free-e2-micro-setup.md + websites/files/gcp-bootstrap.sh（GCP e2-micro 建站指南：IPv4 陷阱 $3.65/月、必须 Standard disk、1GB 需 swap；bootstrap 自动建 swap/装 docker/node/cloudflared）。
- 2026-12-05 新增 concepts/puter-storage-and-quota.md（Puter 存储实测：/df 仅 200MB/账户、/metering/usage、无 signup API、反多账户 velocity、self-host 仍计费、User-Pays 模型、文件>200MB 的替代方案 MEGA 20GB/Oracle 200GB/R2）。

## [2026-12-05] ingest | Kali Linux vs Parrot Security OS

## [2026-12-05] ingest | Kali vs Parrot — ผลติดตั้งจริง (proot rootfs ทั้งคู่)

## [2026-12-05] synthesize | puter-api bridge :8742 restart ที่ทนทาน

## [2026-12-05] synthesize | SSH key หลุดผ่าน public dir → rotate + audit ช่องทางเปิด

## [2026-12-05] synthesize | ใส่รหัส VNC (แทน -nopw) + ทดสอบ handshake

## [2026-12-05] synthesize | push workspace ขึ้น GitHub (cow-workspace, private)
