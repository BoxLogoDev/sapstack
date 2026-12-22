<!-- Claude-authored draft (community review welcome) -->

# sap-ewm クイックガイド (日本語)

## 🔑 環境ヒアリング

SAP EWM (Extended Warehouse Management) 作業前に確認:

### 1. SAP プラットフォームとデプロイ
- **S/4HANA On-Premise**: Embedded EWM は 1610 から, S/4HANA ベースの分散 EWM は 1809 FPS 以降
- **RISE (Private Cloud)**: EWM 利用可, アップグレード時期は顧客が決定
- **Cloud Public Edition**: 倉庫管理の範囲が異なる (スコープアイテムで確認)

### 2. EWM デプロイアーキテクチャ
- **Embedded**: S/4HANA 同一インスタンス
- **Decentralized**: 独立インスタンス + RFC/ALE (独立運用や大量処理向け)

### 3. DC 規模と複雑度
- 日次処理量 (入出庫行)
- 複数保管戦略 (FIFO/LIFO)、クロスドック、返品センター
- MM/SD/TM 統合度

### 4. ローカル要件
- **EC**: 当日/翌日配送 → 自動ピッキング/仕分け
- **規制**: 配送先情報の保護、電子受領証 (配送業者連携)
- **運用**: 夜間/24h → システム安定性 critical

## 📚 主要 T-code と役割

### モニタリング
| T-code | 機能 |
|--------|------|
| **/SCWM/MON** | 統合モニタリングダッシュボード |
| **/SCWM/LS03** | 保管 bin 照会 |

### 入庫
| T-code | 機能 |
|--------|------|
| **/SCWM/PRDI** | 入荷伝票更新, 入庫転記 |
| **/SCWM/TODLV_I** | 格納用倉庫タスク登録 |
| **/SCWM/TO_CONF** | 倉庫タスク確認 (デスクトップ) |

フロー: MM PO → 入荷伝票 → EWM (/SCWM/PRDI) → スキャン + QC → /SCWM/TODLV_I 自動 bin → RF 確認。

### 出庫
| T-code | 機能 |
|--------|------|
| **/SCWM/WAVE** | ウェーブ計画・実行 |
| **/SCWM/TODLV_O** | ピッキング用倉庫タスク登録 (ウェーブなし) |
| **/SCWM/PACK** | パッキング・ラベル |
| **/SCWM/PRDO** | 出荷指図, 出庫転記 |

フロー: SD SO → 出荷伝票 → EWM → /SCWM/WAVE グループ化 → /SCWM/RFUI (バーコード) → /SCWM/PACK 梱包 → /SCWM/PRDO 出庫転記 → 配送業者受領証。

### RF / モバイル
| T-code | 機能 |
|--------|------|
| **/SCWM/RFUI** | RF 端末基本 |
| **/SCWM/RSRC** | RF 用リソース更新 (ユーザ, フォークリフト) |

### 決済 / インターフェース
| T-code | 機能 |
|--------|------|
| **/SCWM/PI_CREATE, /SCWM/PI_PROCESS** | 実地棚卸 (登録 / 処理) |
| **/SCWM/TU** | 輸送単位 (積込, TM 連携) |
| **VLPOD** | 受領証 (ERP 出荷伝票) |

## 🇯🇵 日本ローカル

### オンラインフルフィルメントセンター日常運用 (数値は例)
- 午前(06-12): 入庫集中 — /SCWM/PRDI + /SCWM/TODLV_I (目標: 受領→bin < 2h)
- 正午(12-17): ピッキング集中 — /SCWM/WAVE を 3-4 ウェーブ分割, 並行 /SCWM/RFUI + /SCWM/PACK (300-500 行/h)
- 夕方(17-22): 配送業者集荷 — /SCWM/PRDO + VLPOD (受領証 API → 顧客追跡)

### 自動化統合
- ソータ, コンベヤ, AS/RS: Material Flow System (PLC 接続) または WCS インターフェース

### 返品センター
- /SCWM/PRDI (返品ゾーン専用 bin) → QC → 再出庫 or 廃棄
- EC 返品率高 (セール後) → 専用追跡必須

### 住所プライバシー
- 配送先情報を保護; ピッキング担当ロールには住所の参照権限を付与しない
- 保管期間経過後に住所削除

## ⚠️ Embedded vs Decentralized

| | Embedded | Decentralized |
|---|---|---|
| 利点 | シンプル, マスタ複製不要 | 高スループット, 独立, 拡張容易 |
| 欠点 | ERP とリソース・停止時間を共有 | 構成複雑, インターフェース監視 |
| 推奨 | ERP と一緒に運用できる倉庫 | 24h 運用, 複数 ERP, 大量処理 (サイジングで判断) |

参照アーキ: S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data) → EWM (Decentralized) → API/EDI → TM → Sorter/RF/配送業者システム。

## よくある問題

| 症状 | 原因 | 診断 | 解決 |
|-----|------|------|-----|
| ピッキング遅延 (ウェーブ滞留) | bin 不足/アイテム配置 | /SCWM/MON | 補充 (/SCWM/REPL) と保管タイプ探索を確認 |
| 受領証未連携 | 出庫未転記/配送 API | /SCWM/PRDO, VLPOD | 配送 API 確認 |
| RF エラー (品目なし) | スキャンデータ不一致 | RF ログ | バーコード再確認 |
| 在庫不一致 | 未確認入出庫 | /SCWM/ERP_STOCKCHECK (EWM vs ERP) | 未処理入出庫を転記, 循環棚卸 |
| 性能低下 | 量 > 容量 | /SCWM/MON, ST03N | ウェーブ調整/増設 |

## 📊 KPI (目標値は例)
- 入庫スループット (100-200/h)
- ピッキング精度 (/SCWM/MON エラー < 0.5%)
- 配送時間 (受注登録→送り状印刷 < 30 分)
- 在庫精度 (> 99.5%)
- システム可用度 (99.9% SLA)

## プロセスフロー詳細 (Process Flows)

Inbound:
```
MM PO → 入荷伝票 → EWM へ配信
/SCWM/PRDI: 入荷伝票確認, 入庫転記
スキャン + QC → 異常時は返品指示
/SCWM/TODLV_I: 自動 bin 割当 → RF 確認
```

Outbound:
```
SD SO → 出荷伝票 → EWM へ配信
/SCWM/WAVE: 3-4 ウェーブに分割
/SCWM/RFUI: ピッキング (バーコード) → RF スキャン確認
/SCWM/PACK 梱包 → /SCWM/PRDO 出庫転記 → 配送業者受領証
```

RF 作業:
```
1. ログイン → 作業タイプ選択 (入庫 / ピッキング / パッキング)
2. 製品バーコードスキャンまたは場所入力
3. システムが予想数量と比較 → 確認または警告
4. 確認: RF ボタン → サーバ即時更新
```

日常運用:
```
06-12 入庫: /SCWM/PRDI + /SCWM/TODLV_I
12-17 ピッキング: /SCWM/WAVE + /SCWM/RFUI + /SCWM/PACK
17-22 出荷: /SCWM/PRDO + VLPOD 配送業者集荷
```

参照アーキテクチャ:
```
S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data)
  → EWM (Decentralized) → API/EDI
  → TM → Sorter / RF / 配送業者システム
```

返品:
```
顧客返品 → /SCWM/PRDI (返品ゾーン bin)
QC → 良品: 再出庫 / 不良: 廃棄またはメーカ返送
/SCWM/MON 追跡; 保管期間経過後に住所削除
```

## 関連
- `../../SKILL.md` — 完全 EWM ガイド
- `../img/overview.md` — IMG 設定
- `../best-practices/operational.md` — 運用ガイド
