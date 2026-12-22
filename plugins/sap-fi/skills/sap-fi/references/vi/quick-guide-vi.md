<!-- Claude-authored draft (community review welcome) -->

# sap-fi Hướng dẫn nhanh (Tiếng Việt)

> Tham khảo nhanh SAP FI (Kế toán tài chính). Chi tiết đầy đủ trong `SKILL.md` và `references/closing-checklist.md`.

## 🔑 Thu thập thông tin môi trường

1. SAP release (ECC 6.0 EhPx / S/4HANA 19xx-23xx)
2. Mô hình triển khai (on-premise / RISE / Cloud PE)
3. Biến thể năm tài chính (K4 năm dương lịch hoặc tùy chỉnh)
4. Mã công ty (người dùng cung cấp — không giả định)
5. Mã thông báo lỗi + T-code nơi xảy ra

## 📚 Mô-đun cốt lõi

### AP — Phải trả nhà cung cấp
- Lỗi hạch toán **FB60 / MIRO**:
  - Mã thuế chưa gán → kiểm tra **FTXP**
  - Vượt dung sai → **OMR6** giới hạn theo mã công ty
  - Sai khớp IV theo GR → so sánh PO item Invoice tab với số lượng nhập kho
- Chạy thanh toán **F110**:
  - Thiếu phương thức thanh toán (LFB1-ZWELS)
  - Ngân hàng chưa xác định → **FBZP**
  - Tệp DME chưa tạo → **DMEE** theo phương thức thanh toán
- Khấu trừ thuế (mở rộng) — gán loại thuế khấu trừ cho mã công ty trong SPRO

### AR — Phải thu khách hàng
- **FD32** (ECC) / **UKM_BP** (S/4 FSCM): quản lý tín dụng
- **F150** đòi nợ → **FBMP** quy trình đòi nợ
- **VKM1** (danh sách chứng từ bị khóa) → giải phóng trong **VKM3** (đơn hàng) / **VKM5** (giao hàng)
- Ứng trước: **F-37** (yêu cầu), **F-29** (hạch toán), **F-39** (xóa nợ)

### GL — Sổ cái
- Xung đột trạng thái trường khi nhập chứng từ — hai nguồn: **OBC4** (nhóm trạng thái trường, gán cho tài khoản trong **FS00**) + **OB41** (mã hạch toán). Bắt buộc + ẩn = lỗi. **OBD4** (nhóm tài khoản) chỉ điều khiển các trường của dữ liệu gốc tài khoản
- Đánh giá ngoại tệ — **FAGL_FC_VAL** (luôn chạy Test Run trước)
- Đối trừ tự động — **F.13** (Test Run trước)
- Chuyển số dư — **F.16** (ECC) / **FAGLGVTR** (New G/L, S/4HANA)

### AA — Kế toán tài sản
- Chạy khấu hao — **AFAB**
- Chuyển tài sản — **ABUMN**
- Đóng năm — **AJAB** (S/4HANA 1909 trở lên: **FAA_CMP**)

## 🚨 Vấn đề thường gặp

### "FB01 không thể hạch toán vào tài khoản đối chiếu nhà cung cấp"
- Nguyên nhân: LFB1-AKONT là tài khoản đối chiếu
- Giải pháp: Hạch toán vào nhà cung cấp: **FB60**, hoặc FB01 với mã nhà cung cấp và mã hạch toán nhà cung cấp (ví dụ 31). Không thể nhập tài khoản đối chiếu như một dòng G/L.

### "F110 không chọn được mục nào"
- Nhà cung cấp thiếu phương thức thanh toán (XK03 → LFB1.ZWELS trống)
- Hoặc mục chưa đến hạn — kiểm tra ngày đến hạn
- Hoặc mã công ty chưa kích hoạt trong run thanh toán

### "Không khớp mã thuế trong MIRO"
- Mã thuế bị vô hiệu hóa hạch toán (FTXP)
- Quy trình thuế theo mã công ty đã thay đổi
- Đảo + nhập lại với mã đúng

### "Kỳ kế toán đã đóng — không thể hạch toán"
- OB52 → điều chỉnh nhóm phân quyền (không mở kỳ trước tùy tiện)
- Đối chiếu trạng thái chuyển số dư cuối năm (F.16 / FAGLGVTR)

## 🔧 Bảng T-code chính

| Lĩnh vực | T-code |
|---|---|
| Hạch toán chứng từ | FB01, FB50, FB60, FB70 |
| Hiển thị chứng từ | FB03 |
| Chi tiết GL | FBL3N, FAGLB03 (số dư) |
| Chi tiết nhà cung cấp | FBL1N |
| Chi tiết khách hàng | FBL5N |
| Thanh toán | F110, F-58 |
| Đóng sổ | F.05, F.13, F.16, FAGL_FC_VAL, FAGLGVTR |
| Kỳ | OB52 |
| Cấu hình | FBZP, FBMP, FTXP, OMR6, OBYC |
| Đối chiếu | F.03 (ECC) / FAGLF03 (New G/L) |

## ECC vs S/4HANA điểm chính

- **GL**: ACDOCA (Universal Journal) là bảng chi tiết chính trong S/4; BKPF/BSEG vẫn được ghi
- **AR Tín dụng**: FD32 → UKM_BP (FSCM)
- **AA**: AA cổ điển → New Asset Accounting (bắt buộc trong S/4)
- **Bank**: FI12 → FI12 cộng với BAM (Bank Account Management) cho dữ liệu gốc tài khoản ngân hàng

## 🇻🇳 Bản địa hóa Việt Nam

- **VAT (Thuế GTGT)**: thuế suất 0%, 5%, 10% (8% là mức giảm tạm thời đến 31/12/2026) — cấu hình FTXP
- **Hóa đơn điện tử (E-Invoice)**: theo Nghị định 123/2020/NĐ-CP (sửa đổi bởi Nghị định 70/2025/NĐ-CP) — bắt buộc từ 7/2022
- **PIT (Thuế TNCN)**: khấu trừ tại nguồn — cấu hình Extended Withholding Tax trong SPRO
- **Báo cáo thuế GTGT**: hàng tháng/quý
- **Báo cáo tài chính**: VAS (Chuẩn mực kế toán Việt Nam) song song IFRS
- **Bảo hiểm xã hội**: SI/HI/UI — tích hợp với HCM module
- **Cơ quan thuế (GDT, nay là Cục Thuế)**: kết nối hệ thống thuế điện tử

## ⚠️ Ngoài phạm vi

- Hóa đơn bán hàng (dùng SD)
- Kế toán trung tâm chi phí (dùng CO)
- Theo dõi chi phí sản xuất (dùng CO + PP)
- Quản lý tiền (dùng plugin TR)

## 📚 Tham khảo

- `closing-checklist.md` — danh sách kiểm tra đóng sổ tháng/quý/năm
- `tcode-reference.md` — danh sách T-code đầy đủ
- `../../../../../sap-co/skills/sap-co/SKILL.md` — tích hợp kế toán chi phí
- `../../../../../sap-tr/skills/sap-tr/SKILL.md` — tích hợp quản lý tiền
