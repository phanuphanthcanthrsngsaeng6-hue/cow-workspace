# cloud-is-free — Project 3: Database and Containers

**来源**: https://github.com/ydamni/cloud-is-free/blob/main/projects/project-3/README.md
**仓库**: `ydamni/cloud-is-free` — 「Learn how to setup Cloud projects... for free」（AWS Free Tier 零成本实操教程合集）
**收录日期**: 2026-12-05
**一句话**: 在 AWS Free Tier 内、以 **$0** 成本，用 **ECS(EC2 承载) + RDS + EFS** 跑起 phpMyAdmin 与 Metabase 两个容器，并做数据可视化。

---

## 目标架构

- **RDS (MySQL, db.t2/t3.micro)** 放在 **私有子网** — 存数据。
- **ECS Cluster 跑在 EC2 (t2.micro)** 上，实例放在 **公有子网** — 跑容器。
  - 为什么不用 Fargate：Fargate **不在** Free Tier，EC2 属于。
- **EFS** 挂载给容器做持久化（容器停止即被删除，配置会丢）。
- 容器镜像（Docker Hub，公开仓库）：
  - `docker.io/phpmyadmin:latest` — DBMS，增删改数据（端口 80→实例 8080）
  - `metabase/metabase:latest` — 数据可视化/出图（端口 3000→实例 3000）

## Free Tier 额度（关键约束）

| 服务 | 免费额度 |
|---|---|
| VPC & Subnets | 免费 |
| RDS | 750 h/月 db.t2.micro + 20 GB 存储 + 20 GB 备份 |
| EC2 | 750 h/月 t2.micro |
| EBS | 30 GB (gp2/magnetic) + 1 GB 快照 |
| ECS | 依赖 EC2 计费 |
| EFS | 5 GB 存储 |

## 11 部分流程（part-1 … part-11）

1. **What the project is about** — 定义 DB / 容器；RDS 存数据，ECS 跑工具。
2. **Create a VPC & Subnets** — 2 个 AZ、2 公有 + 2 私有子网；不开 NAT Gateway（收费）；开 DNS hostnames/resolution（EFS 必需）；公有子网启用 auto-assign public IPv4。
3. **Create a RDS MySQL database** — Standard create + Free tier 模板；关存储自动扩容与自动备份；拒绝公网访问；选同一 AZ（us-east-1a）。
4. **Deploy an ECS Cluster in EC2** — EC2 Linux + Networking；On-Demand t2.micro ×1；Root EBS 30 GiB；绑项目 VPC 的公有子网；安全组入站加 **MySQL/Aurora(3306)**，源 = ECS Cluster 安全组。
5. **phpMyAdmin Task Definition** — 资源极小(182 MiB / 224 CPU)；Task role / execution role 均 None；Network mode default；**Hard memory limit 182 MiB**；端口 80→8080；环境变量 `PMA_HOST` = RDS endpoint；Task 安全组放行 8080 仅 My IP。
6. **Metabase Task Definition** — 800 MiB / 800 CPU；端口 3000→3000；无环境变量；首次启动配置语言/管理员/连库。**踩坑点：容器停止即删除 → 首次配置丢失**。
7. **Add EFS to Metabase** — 建 EFS 安全组(NFS 入站, 源=Cluster SG)；EFS 用 One Zone + Bursting，关备份/生命周期；Mount Target 到公有子网；Task Definition **新版本(rev 2)** 加 volume(EFS, root `/`)；容器挂载到 `/mnt`；环境变量 `MB_DB_FILE=/mnt/metabase.db`。
8. **Create database structure with phpMyAdmin** — 建库 `computer_store` + 三表：`products`(id,name,category,price,stock)、`customers`(id,first_name,last_name,age,email)、`orders`(id,customer_id,product_id,order_date,cost)，附完整 CREATE/INSERT 示例 SQL。
9. **Create dashboards with Metabase** — 4 个统计：最畅销商品 / 最畅销品类 / 最佳客户 / 销售额；给出 JOIN + GROUP BY 的 SQL 示例。
10. **Why ECS & EC2 instead of EC2 only** — VM vs 容器对比；EC2 pay-as-you-go vs Fargate pay-as-you-use；二者互补。
11. **And the bill** — 解读 AWS 账单（**美式小数分隔符**：逗号分千、点分小数，易误读千倍）；实测一个月 Free Tier 最高用 93%，**总花费 $0**。

## 可复用的知识点

- AWS 账单数字用**美式记法**（`,` = 千分位，`.` = 小数点），别看到 `1,012` 误读成一百万。
- ECS on EC2 的资源分配以「**CPU units 1024 / 内存 ~982 MiB**」为实例上限来切分容器。
- 容器默认无状态：**停止即销毁** → 需要持久化就挂 EFS（或其他卷）。
- 拉 Docker Hub 镜像的 ECS 写法：`docker.io/image:tag`。
- 端口映射建议都 >1024，避免与系统服务冲突。
- 为避免 Free Tier 超额：关 RDS 自动备份/存储自动扩容、关 ECS/EBS 之外的多余服务、EFS 关备份与生命周期。

## 相关
- 仓库主教程（其他 project）：https://github.com/ydamni/cloud-is-free
- phpMyAdmin: https://www.phpmyadmin.net/
- Metabase: https://www.metabase.com/
