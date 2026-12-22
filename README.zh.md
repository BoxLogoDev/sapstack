<div align="center">

# sapstack

<img src="docs/assets/mascot/standard-en.png" alt="sapstack 吉祥物 Ms. Standard，手拿马克杯，微微一笑，抬起一只手" width="360" />

**“这是标准功能，改不了。……不过等一下，我找找走得通的办法。”**<br />
<sub>Ms. Standard。以前在财务部听别人说这句话，后来调到 SAP 运维，轮到自己说了。（[介绍](MASCOT.md#in-english)，英文）</sub>

给 AI 编程工具用的 SAP 开发与运维知识

[![npm](https://img.shields.io/npm/v/@boxlogodev/sapstack-mcp?label=npm&color=cb3837)](https://www.npmjs.com/package/@boxlogodev/sapstack-mcp)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[한국어](README.md) · [English](README.en.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Tiếng Việt](README.vi.md)

</div>

把 SAP 工作交给 AI，它有时会编出不存在的 T-code，或者没有核实就说“已解决”。sapstack 是一个开源插件，让 AI 按 SAP 团队的方式做事。

- **开发**：ABAP、配置变更和传输，从需求到证据按步骤推进。先看标准功能能不能满足。
- **运维**：按假设、检查、修复、回滚的顺序缩小故障范围。不需要连接 SAP。
- **知识**：依据 23 个模块的 T-code、业务流程以及 ECC 与 S/4HANA 的差异来回答。

## 安装

在 Claude Code 中输入两行，即可装好所有模块、代理、命令和开发栈。

```
/plugin marketplace add BoxLogoDev/sapstack
/plugin install sapstack@sapstack
```

然后用平时的说法提问。要交办任务时，这样开始。

```
/sapstack:standard-mode 销售订单没有送达方时不允许保存。S/4HANA 2023，本地部署
/sapstack:sap-dev-help 不知道从哪里开始
F110 跑完，只有一个供应商报 'No valid payment method'
```

- 只需要一个模块时，把第二行换成 `/plugin install sap-fi@sapstack` 这样的命令。**`sapstack` 和单个模块只选一种。** 两种都装，每个技能会出现两次。
- 单个模块只包含它自己的技能。顾问代理、命令和 `data/` 只随 `sapstack` 提供。
- 命令前要带插件名，例如 `/sapstack:sap-fi-closing`。
- 第一次使用，请看 [5 分钟入门](docs/quickstart-5min.md)（韩文）。

## 开发栈

入口只有一个：`/sapstack:standard-mode`（Ms. Standard 模式）。它为任务选择合适的剧本，并把其中的步骤变成待办清单逐项执行。

| 情况 | 剧本 |
|---|---|
| 想知道原理，或能不能做到 | [investigation](plugins/sap-dev/skills/standard-mode/playbooks/investigation.md) |
| 出故障、出 dump、运行慢 | [incident-fix](plugins/sap-dev/skills/standard-mode/playbooks/incident-fix.md) · [short-dump](plugins/sap-dev/skills/standard-mode/playbooks/short-dump.md) · [performance](plugins/sap-dev/skills/standard-mode/playbooks/performance.md) |
| 修改或新建功能 | [enhancement](plugins/sap-dev/skills/standard-mode/playbooks/enhancement.md) · [new-development](plugins/sap-dev/skills/standard-mode/playbooks/new-development.md) · [interface](plugins/sap-dev/skills/standard-mode/playbooks/interface.md) · [config-change](plugins/sap-dev/skills/standard-mode/playbooks/config-change.md) |
| 迁移到 S/4HANA 或整理代码 | [custom-code-migration](plugins/sap-dev/skills/standard-mode/playbooks/custom-code-migration.md) · [refactoring](plugins/sap-dev/skills/standard-mode/playbooks/refactoring.md) |
| 评审并传输 | [code-review](plugins/sap-dev/skills/standard-mode/playbooks/code-review.md) · [transport-release](plugins/sap-dev/skills/standard-mode/playbooks/transport-release.md) |

也可以单独调用某个技能。

| 技能 | 回答的问题 |
|---|---|
| [fit-to-standard](plugins/sap-dev/skills/fit-to-standard/SKILL.md) | 该用标准、配置、扩展还是自开发，成本多大？ |
| [abap-test-first](plugins/sap-dev/skills/abap-test-first/SKILL.md) | 修复之前，哪个测试应该先失败？ |
| [abap-interrogate](plugins/sap-dev/skills/abap-interrogate/SKILL.md) | 什么输入会让这个变更出错？ |
| [transport-blast-radius](plugins/sap-dev/skills/transport-blast-radius/SKILL.md) | 这个传输会影响别处的什么，怎么退回来？ |

作为判断依据的每个结论都标明证据等级：听说（said）、读过（read）、用工具检查过（checked）、在 DEV 运行过（ran in DEV）、在目标系统确认过（observed in target）。只有达到最后一级才说“已解决”。

它为 DEV 或 abapGit 仓库编写 ABAP 和测试。激活共享对象、释放和导入由人来做。它不会写入 QAS 或 PRD。详见[开发指南](docs/sap-dev.md)（韩文）

结构参考了 Lauren Tan 的 [pstack](https://github.com/cursor/plugins/tree/main/pstack)（MIT）。文字和 SAP 内容是为 sapstack 重新编写的。

## 运维：Evidence Loop

故障不会一次就下结论，而是用四轮逐步缩小范围。每个假设都有推翻它的条件，每个修复都有回滚计划。

```
症状      “用 MIGO 做收货，一直过不了账”
1 受理    询问版本、移动类型、M7 消息的编号和全文
2 假设    A. 物料期间没有打开。如果 MMRV 的当前期间与过账日期相符，则排除
          B. 缺少科目确定 (OBYC)。如果消息说的是期间，则排除
3 收集    运维人员查看 MMRV 并反馈结果
4 验证    确认是 A。负责人核对公司代码和期间后，用 MMPV 打开。
          期间结转很难撤回，所以执行前先说明这一点
```

常见情况有对应的命令。全部 22 个见[工作流指南](docs/workflow.md)（韩文）。

| 情况 | 从这里开始 |
|---|---|
| 月结、季结、年结 | `sap-fi-closing` · `sap-quarter-close` · `sap-year-end` |
| 收货、付款运行、韩国电子税务发票 | `sap-migo-debug` · `sap-payment-run-debug` · `sap-korean-tax-invoice-debug` |
| 传输失败、性能、S/4HANA 准备度 | `sap-transport-debug` · `sap-performance-check` · `sap-s4-readiness` |
| IMG 配置、主数据 | `sap-img-guide` · `sap-master-data-check` |
| 多轮诊断 | `sap-session-start` · `sap-session-add-evidence` · `sap-session-next-turn` |
| 不清楚是哪个模块，或刚接触 SAP | `sap-tutor` 代理 |

## 模块

| 领域 | 插件 |
|---|---|
| 财务 | [sap-fi](plugins/sap-fi/) · [sap-co](plugins/sap-co/) · [sap-tr](plugins/sap-tr/) |
| 物流 | [sap-mm](plugins/sap-mm/) · [sap-sd](plugins/sap-sd/) · [sap-pp](plugins/sap-pp/) · [sap-pm](plugins/sap-pm/) · [sap-qm](plugins/sap-qm/) · [sap-wm](plugins/sap-wm/) · [sap-ewm](plugins/sap-ewm/) |
| 人事 | [sap-hcm](plugins/sap-hcm/) · [sap-sfsf](plugins/sap-sfsf/) |
| 技术 | [sap-abap](plugins/sap-abap/) · [sap-s4-migration](plugins/sap-s4-migration/) · [sap-btp](plugins/sap-btp/) · [sap-basis](plugins/sap-basis/) · [sap-bc](plugins/sap-bc/) · [sap-cloud](plugins/sap-cloud/) |
| 云、集成、贸易 | [sap-ibp](plugins/sap-ibp/) · [sap-sac](plugins/sap-sac/) · [sap-ariba](plugins/sap-ariba/) · [sap-integration-cloud](plugins/sap-integration-cloud/) · [sap-gts](plugins/sap-gts/) |
| 诊断 | [sap-session](plugins/sap-session/) |

每个模块都有英文技能，以及韩、英、中、日、德、越六种语言的快速指南。IMG 指南共 76 份，覆盖 16 个模块。`sap-bc` 介绍韩国的 Basis 主题，例如网络隔离、电子税务发票和 K-SOX。

公共数据在 [`data/`](data/)：T-code 登记表、90 个症状（韩文和英文，部分有日、中、德、越文）、101 条 SAP Note 和 KBA、同义词、24 步结账顺序、3 个行业。[`country/`](country/) 有 6 个国家的资料。

## 其他工具

| 工具 | 方法 |
|---|---|
| Codex CLI、Copilot、Cursor、Continue.dev、Aider、Kiro、Cody、Windsurf、JetBrains AI | 克隆仓库，里面有各工具的指令文件。[各工具说明](docs/multi-ai-compatibility.md)（韩文） |
| Claude Desktop 等 MCP 客户端 | `npm install -g @boxlogodev/sapstack-mcp`。20 个工具、10 个提示词、会话保存 |
| VS Code | 管理 Evidence Loop 会话的扩展，尚未在 Marketplace 发布，源代码在 [`extension/`](extension/) |

npm 包单独发布。npm 包和 VS Code 扩展目前都不包含开发栈。

## 局限

- 不包含 SAP 连接工具。如果您已有连接 DEV 的 ADT 或 MCP 工具，也只在 DEV 上使用。
- 开发栈还没有在真实 SAP 系统上从头到尾运行的记录。ABAP 示例只用 abaplint 检查过语法。
- 没有测量过诊断准确率和节省的时间。[评估工具](docs/eval/methodology.md)已有，但还没有实测记录。
- 英、中、日、德、越文快速指南是 AI 写的初稿，[等待审校](docs/TRANSLATION-REVIEW.md)。
- 它可能出错。上生产之前先测试，由负责人决定。粘贴之前请删除客户名称和个人信息。

## 更多

- 原则：[ETHOS](ETHOS.md) · 全部规则：[CLAUDE.md](CLAUDE.md)
- 学习：[教程](docs/tutorial.md) · [5 个场景](docs/scenarios/) · [术语表](docs/glossary.md) · [FAQ](docs/faq.md)
- 审计与安全参考：[合规](docs/compliance/) · [SECURITY](SECURITY.md)
- 后续：[路线图](docs/roadmap.md) · [变更记录](CHANGELOG.md)
- 参与：[贡献指南](CONTRIBUTING.md) · [Issue](https://github.com/BoxLogoDev/sapstack/issues)

## 许可证

[MIT](LICENSE)。sapstack 是非官方社区项目，与 SAP SE 无关。SAP 及相关产品名称是 SAP SE 的商标。
