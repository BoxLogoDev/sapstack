<!-- Claude-authored draft (community review welcome) -->

# sap-ewm 快速指南 (简体中文)

## 🔑 环境信息收集

SAP EWM (Extended Warehouse Management) 工作前确认:

### 1. SAP 平台与部署
- **S/4HANA On-Premise**: 嵌入式 EWM 自 1610 起, 基于 S/4HANA 的分散式 EWM 自 1809 FPS 起
- **RISE (Private Cloud)**: 可用 EWM, 升级时间由客户安排
- **Cloud Public Edition**: 仓库管理范围不同 (请核对 scope item)

### 2. EWM 部署架构
- **Embedded**: 与 S/4HANA 同实例
- **Decentralized**: 独立实例 + RFC/ALE (需要独立运行或大批量时)

### 3. DC 规模与复杂度
- 日处理量 (入/出库行)
- 多存储策略 (FIFO/LIFO)、越库、退货中心
- MM/SD/TM 集成深度

### 4. 本地化要求
- **电商**: 当日/次日达 → 自动拣货/分拣
- **法规**: 配送地址保护、电子签收 (快递对接)
- **运营**: 夜间/24h → 系统稳定性 critical

## 📚 关键 T-code 与角色

### 监控
| T-code | 功能 |
|--------|------|
| **/SCWM/MON** | 集成监控仪表板 |
| **/SCWM/LS03** | 显示仓位 |

### 入库
| T-code | 功能 |
|--------|------|
| **/SCWM/PRDI** | 维护内向交货单, 收货过账 |
| **/SCWM/TODLV_I** | 创建上架仓库任务 |
| **/SCWM/TO_CONF** | 确认仓库任务 (桌面) |

流程: MM PO → 内向交货单 → EWM (/SCWM/PRDI) → 扫描 + QC → /SCWM/TODLV_I 自动 bin → RF 确认。

### 出库
| T-code | 功能 |
|--------|------|
| **/SCWM/WAVE** | 波次计划与执行 |
| **/SCWM/TODLV_O** | 创建拣货仓库任务 (不经波次) |
| **/SCWM/PACK** | 打包与标签 |
| **/SCWM/PRDO** | 外向交货订单, 发货过账 |

流程: SD SO → 外向交货单 → EWM → /SCWM/WAVE 分组 → /SCWM/RFUI (条码) → /SCWM/PACK 打包 → /SCWM/PRDO 发货过账 → 快递签收。

### RF / 移动
| T-code | 功能 |
|--------|------|
| **/SCWM/RFUI** | RF 终端基础 |
| **/SCWM/RSRC** | 维护 RF 资源 (用户, 叉车) |

### 结算 / 接口
| T-code | 功能 |
|--------|------|
| **/SCWM/PI_CREATE, /SCWM/PI_PROCESS** | 实物盘点 (创建 / 处理) |
| **/SCWM/TU** | 运输单元 (装车, TM 对接) |
| **VLPOD** | 签收 (ERP 交货单) |

## 🇨🇳 中国本地化

### 在线履约中心日常运营 (数值为示例)
- 上午(06-12): 入库集中 — /SCWM/PRDI + /SCWM/TODLV_I (目标: 收货→bin < 2h)
- 正午(12-17): 拣货集中 — /SCWM/WAVE 分 3-4 波, 并行 /SCWM/RFUI + /SCWM/PACK (300-500 行/h)
- 傍晚(17-22): 快递揽收 — /SCWM/PRDO + VLPOD (签收 API → 客户追踪)

### 自动化集成
- 分拣机, 输送线, AS/RS: Material Flow System (PLC 连接) 或 WCS 接口

### 退货中心
- /SCWM/PRDI (退货区单独 bin) → QC → 再发货 or 报废
- 电商退货率高 (大促后) → 专门追踪必要

### 地址隐私
- 保护配送地址; 拣货角色不授予地址查看权限
- 留存期满清除地址

## ⚠️ Embedded vs Decentralized

| | Embedded | Decentralized |
|---|---|---|
| 优 | 简单, 无需复制主数据 | 高吞吐, 独立, 易扩展 |
| 缺 | 与 ERP 共用资源和停机时间 | 配置复杂, 需监控接口 |
| 推荐 | 可与 ERP 一起运行的仓库 | 24h 运营, 多个 ERP, 大批量 (按 sizing 判断) |

参考架构: S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data) → EWM (Decentralized) → API/EDI → TM → Sorter/RF/快递系统。

## 常见问题

| 症状 | 原因 | 诊断 | 解决 |
|-----|------|------|-----|
| 拣货延迟 (波次积压) | bin 不足/物品布局 | /SCWM/MON | 检查补货 (/SCWM/REPL) 和存储类型搜索 |
| 签收未对接 | 未发货过账/快递 API | /SCWM/PRDO, VLPOD | 检查快递 API |
| RF 错误 (找不到货) | 扫描数据不一致 | RF 日志 | 复核条码 |
| 库存不一致 | 未确认收发货 | /SCWM/ERP_STOCKCHECK (EWM vs ERP) | 过账未清收发货, 循环盘点 |
| 性能下降 | 量 > 容量 | /SCWM/MON, ST03N | 调波次/扩容 |

## 📊 KPI (目标值为示例)
- 入库吞吐 (100-200/h)
- 拣货准确率 (/SCWM/MON 错误 < 0.5%)
- 配送时间 (订单创建→打印运单 < 30 分)
- 库存准确率 (> 99.5%)
- 系统可用度 (99.9% SLA)

## 流程详解 (Process Flows)

Inbound:
```
MM PO → 内向交货单 → 分发到 EWM
/SCWM/PRDI: 检查内向交货单, 收货过账
扫描 + QC → 异常则退货指示
/SCWM/TODLV_I: 自动 bin 分配 → RF 确认
```

Outbound:
```
SD SO → 外向交货单 → 分发到 EWM
/SCWM/WAVE: 分 3-4 波次
/SCWM/RFUI: 拣货 (条码) → RF 扫描确认
/SCWM/PACK 打包 → /SCWM/PRDO 发货过账 → 快递签收
```

RF 作业:
```
1. 登录 → 选作业类型 (入库 / 拣货 / 打包)
2. 扫描产品条码或输入位置
3. 系统比对预期数量 → 确认或告警
4. 确认: RF 按钮 → 服务器即时更新
```

日常运营:
```
06-12 入库: /SCWM/PRDI + /SCWM/TODLV_I
12-17 拣货: /SCWM/WAVE + /SCWM/RFUI + /SCWM/PACK
17-22 发运: /SCWM/PRDO + VLPOD 快递揽收
```

参考架构:
```
S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data)
  → EWM (Decentralized) → API/EDI
  → TM → Sorter / RF / 快递系统
```

退货:
```
客户退货 → /SCWM/PRDI (退货区 bin)
QC → 良品: 再发货 / 不良: 报废或返厂
/SCWM/MON 追踪; 留存期满清除地址
```

## 相关
- `../../SKILL.md` — 完整 EWM 指南
- `../img/overview.md` — IMG 设置
- `../best-practices/operational.md` — 运营指南
