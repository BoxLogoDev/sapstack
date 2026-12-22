<!-- Claude-authored draft (community review welcome) -->

# sap-wm Hướng dẫn nhanh (Tiếng Việt)

## 🔑 Thu thập thông tin môi trường

Trước khi làm SAP WM (Warehouse Management) xác nhận:

### 1. Phiên bản SAP & hỗ trợ
- **ECC 6.0**: WM được hỗ trợ (EhP 6-8: bảo trì chính đến hết 2027, gia hạn tùy chọn đến hết 2030)
- **S/4HANA**: WM (LE-WM) không phải kiến trúc đích, chỉ có trong compatibility scope. Quyền sử dụng: on-premise đến hết tháng 5/2026, hợp đồng thuê bao cloud (vd RISE) đến hết 2030. Thay thế: EWM hoặc Stock Room Management

### 2. Chế độ cấu hình WM
- **Standard WM**: quản lý tồn theo bin (quant), có putaway/picking strategy
- **Lean WM**: không quản lý tồn theo bin; transfer order chỉ dùng làm danh sách picking

### 3. Cấu hình barcode/RF
- Dùng RF terminal
- Máy in barcode & chính sách nhãn
- Phụ thuộc mạng di động

### 4. Môi trường logistics
- **Giao hàng TMĐT**: B2C lượng ngày lớn
- **Phân phối B2B**: nhập/xuất hàng loạt
- **Trung tâm hoàn trả**: trả hàng + kiểm tra chất lượng

## 📚 T-code chính & vai trò

### Inbound (Nhập)
| T-code | Chức năng |
|--------|------|
| **MIGO** | Ghi nhận nhập hàng (tạo transfer requirement, TR) |
| **LT04** | Tạo transfer order (TO) cất hàng từ TR |
| **LT12** | Xác nhận TO |
| **LT15** | Hủy TO |

Luồng: MIGO tham chiếu PO → TR → LT04 gợi ý bin → LT12 hoặc RF xác nhận (cập nhật tồn theo bin).

### Storage (Lưu trữ)
| T-code | Chức năng |
|--------|------|
| **LX02** | Danh sách tồn kho |
| **LS24 / LS25** | Quant theo vật tư / theo bin |

LX02: tồn hiện tại theo bin, gồm cả loại tồn (kiểm tra chất lượng, bị khóa). Hàng chậm luân chuyển: LX14 (tần suất di chuyển).

### Outbound (Xuất)
| T-code | Chức năng |
|--------|------|
| **LT03** | Tạo TO picking cho delivery |
| **VL02N** | Post goods issue |
| **VL06G** | Danh sách delivery chờ goods issue |

Luồng: delivery → LT03 TO picking (in bằng LT31) → pick + xác nhận TO (LT12 hoặc RF) → VL02N goods issue → giảm tồn IM và FI.

## 🇻🇳 Bản địa hóa Việt Nam

### Vận hành DC online hằng ngày
- Lượng ngày: trung tâm fulfillment lớn
- Sáng nhập (MIGO) + chuẩn bị picking (LT03) → chiều picking + xuất (VL02N) → tối đơn vị vận chuyển lấy hàng + chốt

### Vận hành barcode/RF
- In barcode khi nhập (cần cấu hình output) → dán lên hàng; nhãn bin in riêng
- RF terminal: đội kho scan picking/xuất real-time
- Độ tin cậy mạng: giao dịch RF chuẩn chỉ chạy online, cần phủ sóng vùng WiFi yếu

### Xử lý hoàn trả
- Quy trình: khách trả → nhập → kiểm tra chất lượng → xuất lại hoặc loại bỏ
- Bin khu hoàn trả riêng, theo dõi qua LX02
- Tỷ lệ hoàn trả TMĐT cao → xử lý WM hiệu quả là thiết yếu

## ⚠️ WM vs EWM & chuyển đổi

| Mục | WM (ECC) | EWM (S/4HANA) |
|-----|---------|--------------|
| Hỗ trợ | theo ECC 6.0 (EhP 6-8: hết 2027, gia hạn hết 2030) | ✓ (khuyến nghị) |
| Khả năng mở rộng | trung bình | cao (khối lượng lớn, tự động hóa) |
| Barcode/RF | cơ bản | RF framework cấu hình được |
| Ứng dụng Fiori | không có | có |
| Tích hợp | MM/SD/PP | dựa trên delivery (MM/SD/PP/QM, TM) |

Chuyển đổi: ECC+WM → S/4HANA+EWM khuyến nghị (thiết kế lại quy trình, đào tạo lại đội).

## Vấn đề thường gặp

| Triệu chứng | Nguyên nhân | Chẩn đoán | Khắc phục |
|------------|------------|-----------|-----------|
| Nhập trễ | lỗi bin/phân bổ | LB10 (TR còn mở) | kiểm tra tồn/khóa bin, sửa putaway strategy trong Customizing |
| Sót xuất | chưa post goods issue | VL06G | xác nhận TO picking còn mở rồi post hàng loạt |
| Lỗi barcode | pin/mạng RF | log terminal | kiểm tra WiFi, sạc |
| Lệch tồn | TO chưa xác nhận | LX23 (IM vs WM), LX02 vs thực tế | xác nhận TO, cycle count (LX26) |

## 📊 KPI (mục tiêu là ví dụ)
- Throughput nhập (MIGO số ngày)
- Độ chính xác xuất (tỷ lệ lỗi VL02N, mục tiêu < 1%)
- Độ chính xác tồn (LX02 vs thực tế, mục tiêu < 0.5%)

## Chi tiết luồng (Process Flows)

Nhập (MIGO → LT04 → LT12):
```
1. MIGO: ghi nhận nhập (tham chiếu PO)
2. Nhập/scan số lượng nhận → tạo TR
3. LT04: bin tự gợi ý hoặc thủ công
4. LT12: xác nhận TO → cập nhật tồn theo bin
```

Xuất (LT03 → LT12 → VL02N):
```
1. Tạo delivery từ SO
2. LT03: TO picking (in hoặc RF)
3. Kho: pick + scan → xác nhận TO (LT12 hoặc RF)
4. VL02N: goods issue → giảm tồn IM và FI
```

Vận hành hằng ngày:
```
Sáng: nhập (MIGO) + chuẩn bị picking (LT03)
Chiều: thực hiện picking + xuất (VL02N)
Tối: đơn vị VC lấy hàng + chốt
```

Chuyển đổi S/4HANA:
```
Hiện tại: ECC 6.0 + WM
Lựa chọn 1: giữ ECC (EhP 6-8: bảo trì chính đến hết 2027, gia hạn đến hết 2030)
Lựa chọn 2: S/4HANA + EWM (khuyến nghị) — thời gian tùy quy mô kho
```

## Liên quan
- `../../SKILL.md` — hướng dẫn WM đầy đủ
- `../../SKILL.md` mục 10 — chuyển đổi S/4HANA
- `../img/overview.md` — thiết lập IMG
