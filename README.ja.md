<div align="center">

# sapstack

<img src="docs/assets/mascot/standard-en.png" alt="sapstack のマスコット、Ms. Standard。マグカップを持ち、少し笑って片手を上げている" width="360" />

**「標準なので、できません。…あ、ちょっと待ってください。できる方法、探してみます。」**<br />
<sub>Ms. Standard。経理でこの言葉を聞いていた人が、SAP 運用に移って言う側になりました。([紹介](MASCOT.md#in-english)、英語)</sub>

AI コーディングツールに入れる SAP 開発・運用の知識

[![npm](https://img.shields.io/npm/v/@boxlogodev/sapstack-mcp?label=npm&color=cb3837)](https://www.npmjs.com/package/@boxlogodev/sapstack-mcp)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[한국어](README.md) · [English](README.en.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Tiếng Việt](README.vi.md)

</div>

SAP の仕事を AI に任せると、存在しない T-code を作ったり、確認せずに「解決しました」と言ったりすることがあります。sapstack は、AI に SAP 担当者と同じ進め方をさせるオープンソースのプラグインです。

- **開発**: ABAP、設定変更、移送を、依頼からエビデンスまで手順どおりに進めます。まず標準でできるかを確認します。
- **運用**: 障害を仮説、確認、対処、ロールバックの順に絞り込みます。SAP への接続は不要です。
- **知識**: 23 モジュールの T-code、業務手順、ECC と S/4HANA の違いを根拠に答えます。

## インストール

Claude Code で 2 行入力します。全モジュール、エージェント、コマンド、開発スタックが入ります。

```
/plugin marketplace add BoxLogoDev/sapstack
/plugin install sapstack@sapstack
```

あとは普段の言葉で質問してください。作業を任せるときは次のように始めます。

```
/sapstack:standard-mode 出荷先のない受注伝票は保存できないようにしたい。S/4HANA 2023、オンプレミス
/sapstack:sap-dev-help 何から始めればいいか分かりません
F110 を実行したら、1 社だけ 'No valid payment method' が出ます
```

- 1 モジュールだけでよければ、2 行目を `/plugin install sap-fi@sapstack` のように変えます。**`sapstack` か個別モジュールか、どちらか一方を選んでください。** 両方入れるとスキルが二重に表示されます。
- 個別モジュールに入るのは、そのモジュールのスキルだけです。コンサルタントエージェント、コマンド、`data/` は `sapstack` にだけ入っています。
- コマンドにはプラグイン名が付きます。例: `/sapstack:sap-fi-closing`
- 初めての方は [5 分スタート](docs/quickstart-5min.md)(韓国語)をどうぞ。

## 開発スタック

入口は 1 つ、`/sapstack:standard-mode`(Ms. Standard モード)です。作業に合うプレイブックを選び、その手順を ToDo リストにして進めます。

| 状況 | プレイブック |
|---|---|
| 仕組みや実現可否を知りたい | [investigation](plugins/sap-dev/skills/standard-mode/playbooks/investigation.md) |
| 壊れた、ダンプした、遅い | [incident-fix](plugins/sap-dev/skills/standard-mode/playbooks/incident-fix.md) · [short-dump](plugins/sap-dev/skills/standard-mode/playbooks/short-dump.md) · [performance](plugins/sap-dev/skills/standard-mode/playbooks/performance.md) |
| 機能を変える、新しく作る | [enhancement](plugins/sap-dev/skills/standard-mode/playbooks/enhancement.md) · [new-development](plugins/sap-dev/skills/standard-mode/playbooks/new-development.md) · [interface](plugins/sap-dev/skills/standard-mode/playbooks/interface.md) · [config-change](plugins/sap-dev/skills/standard-mode/playbooks/config-change.md) |
| S/4HANA へ移す、整理する | [custom-code-migration](plugins/sap-dev/skills/standard-mode/playbooks/custom-code-migration.md) · [refactoring](plugins/sap-dev/skills/standard-mode/playbooks/refactoring.md) |
| レビューして移送する | [code-review](plugins/sap-dev/skills/standard-mode/playbooks/code-review.md) · [transport-release](plugins/sap-dev/skills/standard-mode/playbooks/transport-release.md) |

スキルを単独で呼ぶこともできます。

| スキル | 答える問い |
|---|---|
| [fit-to-standard](plugins/sap-dev/skills/fit-to-standard/SKILL.md) | 標準、設定、拡張、アドオンのどれが適切で、コストはどれくらいか |
| [abap-test-first](plugins/sap-dev/skills/abap-test-first/SKILL.md) | 直す前に、どのテストが失敗するべきか |
| [abap-interrogate](plugins/sap-dev/skills/abap-interrogate/SKILL.md) | どの入力がこの変更を壊すか |
| [transport-blast-radius](plugins/sap-dev/skills/transport-blast-radius/SKILL.md) | この移送は他の何を壊し、どう戻すか |

判断の根拠になる主張には証拠レベルが付きます。聞いた(said)、読んだ(read)、ツールで検査した(checked)、DEV で実行した(ran in DEV)、実際のシステムで確認した(observed in target)。「解決」と言うのは最後のレベルだけです。

DEV または abapGit リポジトリ向けの ABAP とテストを書きます。共有オブジェクトの有効化、リリース、インポートは人が行います。QAS と PRD には書き込みません。詳細: [開発ガイド](docs/sap-dev.md)(韓国語)

構成は Lauren Tan の [pstack](https://github.com/cursor/plugins/tree/main/pstack)(MIT)を参考にしました。文章と SAP の内容は sapstack のために書き起こしたものです。

## 運用: Evidence Loop

障害は一度で断定せず、4 ターンで絞り込みます。仮説には反証条件が、対処にはロールバック計画が付きます。

```
症状      「MIGO で入庫を転記しようとしても、ずっとエラーになります」
1 受付    リリース、移動タイプ、M7 メッセージの番号と全文を聞く
2 仮説    A. 品目の期間が開いていない。MMRV の当期が転記日付に合っていれば棄却
          B. 勘定設定 (OBYC) がない。期間のメッセージなら棄却
3 確認    運用担当者が MMRV を照会して結果を伝える
4 検証    A で確定。担当者が会社コードと期間を確認し、MMPV で開く。
          期間の繰越は戻しにくいため、実行前にその点を伝える
```

よくある状況にはコマンドがあります。全 22 個は[ワークフロー](docs/workflow.md)(韓国語)にあります。

| 状況 | 開始点 |
|---|---|
| 月次、四半期、年次決算 | `sap-fi-closing` · `sap-quarter-close` · `sap-year-end` |
| 入庫、支払、韓国の電子税金計算書 | `sap-migo-debug` · `sap-payment-run-debug` · `sap-korean-tax-invoice-debug` |
| 移送失敗、性能、S/4HANA 準備状況 | `sap-transport-debug` · `sap-performance-check` · `sap-s4-readiness` |
| IMG 設定、マスタデータ | `sap-img-guide` · `sap-master-data-check` |
| 複数ターンの診断 | `sap-session-start` · `sap-session-add-evidence` · `sap-session-next-turn` |
| モジュールが分からない、SAP が初めて | `sap-tutor` エージェント |

## モジュール

| 領域 | プラグイン |
|---|---|
| 財務 | [sap-fi](plugins/sap-fi/) · [sap-co](plugins/sap-co/) · [sap-tr](plugins/sap-tr/) |
| ロジスティクス | [sap-mm](plugins/sap-mm/) · [sap-sd](plugins/sap-sd/) · [sap-pp](plugins/sap-pp/) · [sap-pm](plugins/sap-pm/) · [sap-qm](plugins/sap-qm/) · [sap-wm](plugins/sap-wm/) · [sap-ewm](plugins/sap-ewm/) |
| 人事 | [sap-hcm](plugins/sap-hcm/) · [sap-sfsf](plugins/sap-sfsf/) |
| 技術 | [sap-abap](plugins/sap-abap/) · [sap-s4-migration](plugins/sap-s4-migration/) · [sap-btp](plugins/sap-btp/) · [sap-basis](plugins/sap-basis/) · [sap-bc](plugins/sap-bc/) · [sap-cloud](plugins/sap-cloud/) |
| クラウド、連携、貿易 | [sap-ibp](plugins/sap-ibp/) · [sap-sac](plugins/sap-sac/) · [sap-ariba](plugins/sap-ariba/) · [sap-integration-cloud](plugins/sap-integration-cloud/) · [sap-gts](plugins/sap-gts/) |
| 診断 | [sap-session](plugins/sap-session/) |

各モジュールに、英語のスキルと、韓国語、英語、中国語、日本語、ドイツ語、ベトナム語のクイックガイドがあります。IMG ガイドは 16 モジュール分、76 件です。`sap-bc` は、ネットワーク分離、電子税金計算書、K-SOX など韓国の Basis の話題を扱います。

共有データは [`data/`](data/) にあります。T-code レジストリ、症状 90 件(韓国語と英語、一部は日本語、中国語、ドイツ語、ベトナム語)、SAP Note と KBA 101 件、同義語、24 段階の決算手順、3 業種。[`country/`](country/) には 6 か国分の資料があります。

## その他のツール

| ツール | 方法 |
|---|---|
| Codex CLI、Copilot、Cursor、Continue.dev、Aider、Kiro、Cody、Windsurf、JetBrains AI | リポジトリをクローンすると、各ツール用の指示ファイルが入っています。[ツール別ガイド](docs/multi-ai-compatibility.md)(韓国語) |
| Claude Desktop などの MCP クライアント | `npm install -g @boxlogodev/sapstack-mcp`。20 ツール、10 プロンプト、セッション保存 |
| VS Code | Evidence Loop のセッションを管理する拡張機能。Marketplace にはまだありません。ソースは [`extension/`](extension/) にあります |

npm パッケージは別にリリースしています。開発スタックは npm パッケージにも VS Code 拡張機能にもまだ含まれていません。

## 限界

- SAP への接続機能は含まれていません。DEV に接続した ADT や MCP ツールがすでにある場合も、使うのは DEV だけです。
- 開発スタックを実際の SAP システムで最初から最後まで動かした記録は、まだありません。ABAP の例は abaplint による構文検査だけを行いました。
- 診断精度と削減時間は測定していません。[評価ツール](docs/eval/methodology.md)はありますが、実測の記録はありません。
- 英語、中国語、日本語、ドイツ語、ベトナム語のクイックガイドは AI が書いた草稿で、[レビュー待ち](docs/TRANSLATION-REVIEW.md)です。
- 間違えることがあります。本番の前にテストし、判断は担当者が行ってください。貼り付ける前に顧客名と個人情報を消してください。

## 関連資料

- 原則: [ETHOS](ETHOS.md) · 全ルール: [CLAUDE.md](CLAUDE.md)
- 学ぶ: [チュートリアル](docs/tutorial.md) · [5 つのシナリオ](docs/scenarios/) · [用語集](docs/glossary.md) · [FAQ](docs/faq.md)
- 監査とセキュリティの参考資料: [コンプライアンス](docs/compliance/) · [SECURITY](SECURITY.md)
- 今後: [ロードマップ](docs/roadmap.md) · [変更履歴](CHANGELOG.md)
- 参加: [貢献ガイド](CONTRIBUTING.md) · [Issue](https://github.com/BoxLogoDev/sapstack/issues)

## ライセンス

[MIT](LICENSE)。sapstack は SAP SE とは関係のない非公式のコミュニティプロジェクトです。SAP および関連製品名は SAP SE の商標です。
