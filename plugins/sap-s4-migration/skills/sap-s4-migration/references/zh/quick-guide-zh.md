<!-- Claude-authored draft (community review welcome) -->

# sap-s4-migration 快速指南 (简体中文)

> ECC → S/4HANA 迁移速查参考. 完整细节见 `SKILL.md` 和 `references/simplification-items.md`.

## 🔑 环境信息收集

1. 当前 ECC 版本 (EhP) + 数据库 + Unicode 状态
2. 目标 S/4HANA 版本 (2022/2023/2025)
3. 部署模式 (本地 / RISE / Cloud PE)
4. 国家本地化依赖度

## 🛣 三条路径

| 路径 | 说明 | 适用场景 |
|------|------|----------|
| **Brownfield (系统转换)** | 现有系统就地转换 | 保留流程的大型企业 |
| **Greenfield (全新实施)** | 新建 + 数据迁移 | 需要流程重塑的中型企业 |
| **Selective (选择性迁移)** | 按组织/周期/功能选择迁移 | 多子公司分阶段切换 |

## ⚠️ 主要风险

### Brownfield
- 大量自定义代码改造 (ACDOCA 适配)
- 用 BSEG 汇总总账的 Z 程序 → 转向基于 ACDOCA 的视图
- 验证 CVI (客户/供应商 → BP) 和国家版本定制

### Greenfield
- 数据迁移范围与策略
- 主数据清理 (质量越差迁移越难)
- 流程再设计决策速度

### Selective
- 范围定义复杂度高
- 中间态数据一致性验证

## 📚 关键工具

- **Simplification Item-Check**: `/SDF/RC_START_CHECK` — 必须执行, 由 SUM 调用
- **SAP Readiness Check**: 运行 `RC_COLLECT_ANALYSIS_DATA` 后上传 — 用于规划 (SNOTE 2913617)
- **SUM (Software Update Manager)**: Brownfield 主工具
- **DMO (Database Migration Option)**: 数据库 + 软件同步转换
- **非 Unicode ECC**: 分两步 — 先做带 Unicode 转换的升级, 再做 S/4HANA 转换

## 🇨🇳 中国本地化风险

- **金税系统改造** — 增值税专用发票接口可能需重构 (考虑 SAP DRC)
- **CVI 税号** — 按国家分配税类别, 无效税号会阻止加载
- **中国版本 Note** — Country Version China 专属 Note 大量
- **合作伙伴工具** — 依赖之前先确认成本和范围

## ⚠️ 必经步骤
1. 执行 **Readiness Check** (AS-IS 影响分析)
2. 执行 **Custom Code ATC** (`S4HANA_READINESS_<版本>` 变式)
3. **双切换模拟** — 至少 2 轮
4. **业务用户 UAT** — 推荐 STG 环境

## 🤖 相关代理 / 命令
- `agents/sap-s4-migration-advisor.md`
- `/sap-s4-readiness --auto`

## 📖 参考
- `../simplification-items.md`
