<!-- Claude-authored draft (community review welcome) -->

# sap-cloud 快速指南 (简体中文)

> SAP S/4HANA Cloud Public Edition (Cloud PE) — 强制 Clean Core, Key User 扩展, 每年两次主要发布。

## 🔑 环境信息收集
1. **Cloud PE 版本** — 2502/2508/2602/2608 (YYMM, 2 月和 8 月为主要发布)
2. **Extension Tier** — Tier 1 (Key User) / Tier 2 (Side-by-Side BTP) / Tier 3 (On-Stack ABAP Cloud)
3. **部署** — 仅 Cloud PE (禁止本地 SE38/SE80/SMOD/CMOD)
4. **Change Control** — Fit-to-Standard 阶段 vs Operations 阶段

## 📚 要点

### Clean Core 原则 (不可协商)
- 不修改 SAP 标准代码/表
- 客户无 STMS → 用 software collection 和传输应用, Test → Production
- 扩展仅通过 3-Tier 模型

### Key User Extensibility (Tier 1)
- **Custom Fields**: Custom Fields 应用 → 启用用途 → 发布
- **Custom Logic**: 在 Custom Logic 应用中实现已发布的 BAdI (受限 ABAP)
- **Custom CDS Views**: 只读分析
- **Custom Business Objects**: 在应用中定义节点和字段, 生成 UI/服务

### Fit-to-Standard
- 适配标准流程 — 仅 gap 转 Tier 1/2/3 扩展
- 工作坊 → scope 决策 → CBC 配置

### Cloud ALM
- 实施/运维生命周期 (面向云客户, Solution Manager 之后的方向)
- 任务与测试管理、运维监控; 扩展通过 software collection 传输

## 🇨🇳 中国本地化
- **发布升级强制** (每年两次) — 无法回避; 提前审查 What's New 和 FSD
- **本地化** — 确认金税电子发票/国家版本内容在 Cloud PE 标准 scope
- **Clean Core 培训** — 从定制 Z 开发转向 Key User 扩展

## 🚨 常见问题

### "找不到标准 T-code"
- 原因: Cloud PE 禁止 SE38/SE80/SMOD/CMOD
- 解决: 用 Key User Extensibility 替代 (Custom Logic/Fields)

### "发布升级后定制损坏"
- 原因: 使用 deprecated API
- 解决: What's New 预审 + Test 系统回归测试

## ⚠️ 禁止事项
- ❌ 假设本地 T-code (SE38/SE80/SMOD/CMOD/SE16N)
- ❌ 修改标准对象 (违反 Clean Core)
- ❌ 试图回避发布升级

## 📖 相关
- `../../SKILL.md` — 详细本文
- `../img/fit-to-standard.md` / `../img/key-user-extensibility.md`
- `sap-btp` — Tier 2 Side-by-Side
- `sap-s4-migration` — On-Prem → Cloud PE 转换
