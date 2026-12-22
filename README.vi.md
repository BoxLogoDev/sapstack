<div align="center">

# sapstack

<img src="docs/assets/mascot/standard-en.png" alt="Ms. Standard, linh vật của sapstack, cầm cốc, cười nhẹ và giơ một tay" width="360" />

**"Cái này là standard nên không sửa được. …Mà khoan, để em tìm cách khác xem."**<br />
<sub>Ms. Standard. Trước ở phòng tài chính thì phải nghe câu đó, giờ sang vận hành SAP thì phải nói câu đó. ([Giới thiệu](MASCOT.md#in-english), tiếng Anh)</sub>

Kiến thức phát triển và vận hành SAP cho công cụ lập trình AI

[![npm](https://img.shields.io/npm/v/@boxlogodev/sapstack-mcp?label=npm&color=cb3837)](https://www.npmjs.com/package/@boxlogodev/sapstack-mcp)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

[한국어](README.md) · [English](README.en.md) · [中文](README.zh.md) · [日本語](README.ja.md) · [Deutsch](README.de.md) · [Tiếng Việt](README.vi.md)

</div>

Giao việc SAP cho AI, đôi khi nó bịa ra một T-code không tồn tại, hoặc nói "đã xong" khi chưa kiểm tra gì. sapstack là plugin mã nguồn mở giúp AI làm việc theo cách của một đội SAP.

- **Phát triển**: ABAP, cấu hình và transport, đi từng bước từ yêu cầu đến bằng chứng. Việc đầu tiên là xem standard có đáp ứng được không.
- **Vận hành**: khoanh vùng sự cố theo thứ tự giả thuyết, kiểm tra, xử lý, rollback. Không cần kết nối SAP.
- **Kiến thức**: T-code, quy trình nghiệp vụ và khác biệt giữa ECC và S/4HANA cho 23 module.

## Cài đặt

Hai dòng trong Claude Code. Bạn có đủ mọi module, agent, lệnh và bộ công cụ phát triển.

```
/plugin marketplace add BoxLogoDev/sapstack
/plugin install sapstack@sapstack
```

Sau đó cứ hỏi theo cách nói thường ngày. Khi muốn giao việc, hãy bắt đầu như sau.

```
/sapstack:standard-mode Chặn lưu đơn bán hàng khi thiếu ship-to party. S/4HANA 2023, on-premise
/sapstack:sap-dev-help Tôi không biết bắt đầu từ đâu
Chạy F110 xong, chỉ một nhà cung cấp báo 'No valid payment method'
```

- Chỉ cần một module? Thay dòng thứ hai bằng, ví dụ, `/plugin install sap-fi@sapstack`. **Chỉ chọn một: `sapstack` hoặc từng module riêng.** Cài cả hai thì mỗi skill hiện hai lần.
- Module riêng chỉ có skill của chính nó. Agent tư vấn, các lệnh và `data/` chỉ có trong `sapstack`.
- Trước tên lệnh có tên plugin, ví dụ `/sapstack:sap-fi-closing`.
- Mới dùng lần đầu? Xem [bắt đầu trong 5 phút](docs/quickstart-5min.md) (tiếng Hàn).

## Bộ công cụ phát triển

Chỉ có một lối vào: `/sapstack:standard-mode` (chế độ Ms. Standard). Nó chọn playbook hợp với công việc và làm lần lượt các bước như một danh sách việc cần làm.

| Tình huống | Playbook |
|---|---|
| Muốn biết cách hoạt động, hoặc có làm được không | [investigation](plugins/sap-dev/skills/standard-mode/playbooks/investigation.md) |
| Hỏng, bị dump, chạy chậm | [incident-fix](plugins/sap-dev/skills/standard-mode/playbooks/incident-fix.md) · [short-dump](plugins/sap-dev/skills/standard-mode/playbooks/short-dump.md) · [performance](plugins/sap-dev/skills/standard-mode/playbooks/performance.md) |
| Sửa hoặc làm mới một chức năng | [enhancement](plugins/sap-dev/skills/standard-mode/playbooks/enhancement.md) · [new-development](plugins/sap-dev/skills/standard-mode/playbooks/new-development.md) · [interface](plugins/sap-dev/skills/standard-mode/playbooks/interface.md) · [config-change](plugins/sap-dev/skills/standard-mode/playbooks/config-change.md) |
| Chuyển sang S/4HANA hoặc dọn dẹp | [custom-code-migration](plugins/sap-dev/skills/standard-mode/playbooks/custom-code-migration.md) · [refactoring](plugins/sap-dev/skills/standard-mode/playbooks/refactoring.md) |
| Review và chuyển transport | [code-review](plugins/sap-dev/skills/standard-mode/playbooks/code-review.md) · [transport-release](plugins/sap-dev/skills/standard-mode/playbooks/transport-release.md) |

Cũng có thể gọi riêng từng skill.

| Skill | Câu hỏi được trả lời |
|---|---|
| [fit-to-standard](plugins/sap-dev/skills/fit-to-standard/SKILL.md) | Dùng standard, cấu hình, mở rộng hay tự phát triển, và chi phí ra sao? |
| [abap-test-first](plugins/sap-dev/skills/abap-test-first/SKILL.md) | Test nào phải fail trước khi sửa? |
| [abap-interrogate](plugins/sap-dev/skills/abap-interrogate/SKILL.md) | Dữ liệu đầu vào nào làm hỏng thay đổi này? |
| [transport-blast-radius](plugins/sap-dev/skills/transport-blast-radius/SKILL.md) | Transport này làm hỏng gì ở nơi khác, và quay lại bằng cách nào? |

Mỗi kết luận làm căn cứ cho quyết định đều ghi mức bằng chứng: nghe nói (said), đã đọc (read), đã kiểm tra bằng công cụ (checked), đã chạy trên DEV (ran in DEV), đã thấy trên hệ thống đích (observed in target). Chỉ nói "đã xong" ở mức cuối cùng.

Nó viết ABAP và test cho DEV hoặc cho kho abapGit. Kích hoạt đối tượng dùng chung, release và import là việc của con người. Nó không bao giờ ghi vào QAS hay PRD. Chi tiết: [hướng dẫn phát triển](docs/sap-dev.md) (tiếng Hàn)

Cấu trúc tham khảo [pstack](https://github.com/cursor/plugins/tree/main/pstack) của Lauren Tan (MIT). Phần chữ và nội dung SAP được viết mới cho sapstack.

## Vận hành: Evidence Loop

Sự cố được khoanh vùng qua bốn lượt, không kết luận ngay trong một lượt. Mỗi giả thuyết có điều kiện để bác bỏ. Mỗi cách xử lý có kế hoạch rollback.

```
Triệu chứng   "Em nhập kho bằng MIGO mà cứ báo lỗi mãi"
1 Tiếp nhận   Hỏi release, movement type, số và nội dung thông báo M7
2 Giả thuyết  A. Kỳ vật tư chưa mở. Bác bỏ nếu kỳ hiện tại trong MMRV khớp ngày hạch toán
              B. Thiếu account determination (OBYC). Bác bỏ nếu thông báo nói về kỳ
3 Thu thập    Người vận hành xem MMRV và báo lại
4 Xác minh    A đúng. Người phụ trách kiểm tra company code và kỳ, rồi mở bằng MMPV.
              Chuyển kỳ rất khó hoàn tác, nên phải nói rõ điều đó trước khi chạy
```

Các tình huống hay gặp đều có lệnh. Đủ 22 lệnh nằm trong [hướng dẫn quy trình](docs/workflow.md) (tiếng Hàn).

| Tình huống | Bắt đầu với |
|---|---|
| Khóa sổ tháng, quý, năm | `sap-fi-closing` · `sap-quarter-close` · `sap-year-end` |
| Nhập kho, chạy thanh toán, hóa đơn thuế điện tử Hàn Quốc | `sap-migo-debug` · `sap-payment-run-debug` · `sap-korean-tax-invoice-debug` |
| Transport lỗi, hiệu năng, mức sẵn sàng cho S/4HANA | `sap-transport-debug` · `sap-performance-check` · `sap-s4-readiness` |
| Cấu hình IMG, dữ liệu chủ | `sap-img-guide` · `sap-master-data-check` |
| Chẩn đoán qua nhiều lượt | `sap-session-start` · `sap-session-add-evidence` · `sap-session-next-turn` |
| Chưa rõ module nào, hoặc mới học SAP | Agent `sap-tutor` |

## Module

| Mảng | Plugin |
|---|---|
| Tài chính | [sap-fi](plugins/sap-fi/) · [sap-co](plugins/sap-co/) · [sap-tr](plugins/sap-tr/) |
| Logistics | [sap-mm](plugins/sap-mm/) · [sap-sd](plugins/sap-sd/) · [sap-pp](plugins/sap-pp/) · [sap-pm](plugins/sap-pm/) · [sap-qm](plugins/sap-qm/) · [sap-wm](plugins/sap-wm/) · [sap-ewm](plugins/sap-ewm/) |
| Nhân sự | [sap-hcm](plugins/sap-hcm/) · [sap-sfsf](plugins/sap-sfsf/) |
| Kỹ thuật | [sap-abap](plugins/sap-abap/) · [sap-s4-migration](plugins/sap-s4-migration/) · [sap-btp](plugins/sap-btp/) · [sap-basis](plugins/sap-basis/) · [sap-bc](plugins/sap-bc/) · [sap-cloud](plugins/sap-cloud/) |
| Cloud, tích hợp, thương mại | [sap-ibp](plugins/sap-ibp/) · [sap-sac](plugins/sap-sac/) · [sap-ariba](plugins/sap-ariba/) · [sap-integration-cloud](plugins/sap-integration-cloud/) · [sap-gts](plugins/sap-gts/) |
| Chẩn đoán | [sap-session](plugins/sap-session/) |

Mỗi module có một skill tiếng Anh và hướng dẫn nhanh bằng tiếng Hàn, Anh, Trung, Nhật, Đức và Việt. Có 76 hướng dẫn IMG cho 16 module. `sap-bc` nói về các chủ đề Basis ở Hàn Quốc như tách mạng, hóa đơn thuế điện tử và K-SOX.

Dữ liệu dùng chung nằm trong [`data/`](data/): danh mục T-code, 90 triệu chứng (tiếng Hàn và tiếng Anh, khoảng một phần tư có thêm tiếng Nhật, Trung, Đức và Việt), 112 SAP Note và KBA, từ đồng nghĩa, trình tự khóa sổ 24 bước và 3 ngành. [`country/`](country/) có tài liệu cho 6 quốc gia.

## Công cụ khác

| Công cụ | Cách dùng |
|---|---|
| Codex CLI, Copilot, Cursor, Continue.dev, Aider, Kiro, Cody, Windsurf, JetBrains AI | Clone kho mã. Trong đó có tệp hướng dẫn cho từng công cụ. [Hướng dẫn theo công cụ](docs/multi-ai-compatibility.md) (tiếng Hàn) |
| Claude Desktop và các MCP client khác | `npm install -g @boxlogodev/sapstack-mcp`. 20 công cụ, 10 prompt, lưu phiên |
| VS Code | Tiện ích quản lý phiên Evidence Loop. Chưa có trên Marketplace, mã nguồn nằm trong [`extension/`](extension/) |

Gói npm được phát hành riêng. Gói npm và tiện ích VS Code đều chưa có bộ công cụ phát triển.

## Giới hạn

- Không kèm công cụ kết nối SAP. Nếu bạn đã có ADT hoặc công cụ MCP nối với DEV, nó chỉ được dùng trên DEV.
- Chưa có ghi nhận nào về việc chạy trọn bộ công cụ phát triển trên hệ thống SAP thật. Các ví dụ ABAP mới chỉ được kiểm tra cú pháp bằng abaplint.
- Chưa đo độ chính xác chẩn đoán hay thời gian tiết kiệm. Đã có [công cụ đánh giá](docs/eval/methodology.md) nhưng chưa có kết quả đo.
- Hướng dẫn nhanh tiếng Anh, Trung, Nhật, Đức và Việt là bản nháp do AI viết, [đang chờ rà soát](docs/TRANSLATION-REVIEW.md).
- Nó có thể sai. Hãy test trước khi đưa lên production, và để người phụ trách quyết định. Xóa tên khách hàng và dữ liệu cá nhân trước khi dán.

## Xem thêm

- Nguyên tắc: [ETHOS](ETHOS.md) · Toàn bộ quy tắc: [CLAUDE.md](CLAUDE.md)
- Học: [hướng dẫn từng bước](docs/tutorial.md) · [5 tình huống](docs/scenarios/) · [bảng thuật ngữ](docs/glossary.md) · [FAQ](docs/faq.md)
- Tham khảo về kiểm toán và bảo mật: [tuân thủ](docs/compliance/) · [SECURITY](SECURITY.md)
- Sắp tới: [lộ trình](docs/roadmap.md) · [nhật ký thay đổi](CHANGELOG.md)
- Tham gia: [đóng góp](CONTRIBUTING.md) · [issue](https://github.com/BoxLogoDev/sapstack/issues)

## Giấy phép

[MIT](LICENSE). sapstack là dự án cộng đồng không chính thức, không liên kết với SAP SE. SAP và tên các sản phẩm liên quan là nhãn hiệu của SAP SE.
