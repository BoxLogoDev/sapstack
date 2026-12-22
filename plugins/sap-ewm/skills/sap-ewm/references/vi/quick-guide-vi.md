<!-- Claude-authored draft (community review welcome) -->

# sap-ewm Hướng dẫn nhanh (Tiếng Việt)

## 🔑 Thu thập thông tin môi trường

Trước khi làm SAP EWM (Extended Warehouse Management) xác nhận:

### 1. Nền tảng SAP & triển khai
- **S/4HANA On-Premise**: embedded EWM từ 1610, decentralized EWM trên S/4HANA từ 1809 FPS
- **RISE (Private Cloud)**: có EWM, lịch nâng cấp do khách hàng quyết định
- **Cloud Public Edition**: phạm vi quản lý kho khác (kiểm tra scope item)

### 2. Kiến trúc triển khai EWM
- **Embedded**: cùng instance S/4HANA 
- **Decentralized**: instance độc lập + RFC/ALE (vận hành độc lập hoặc khối lượng lớn)

### 3. Quy mô & độ phức tạp DC
- Lượng ngày (dòng nhập/xuất)
- Đa storage strategy (FIFO/LIFO), cross-dock, trung tâm hoàn trả
- Độ tích hợp MM/SD/TM

### 4. Yêu cầu bản địa
- **TMĐT**: giao trong ngày/hôm sau → picking/phân loại tự động
- **Quy định**: bảo vệ địa chỉ giao, chứng từ giao điện tử (kết nối đơn vị VC)
- **Vận hành**: đêm/24h → ổn định hệ thống critical

## 📚 T-code chính & vai trò

### Giám sát
| T-code | Chức năng |
|--------|------|
| **/SCWM/MON** | Dashboard giám sát tích hợp |
| **/SCWM/LS03** | Xem storage bin |

### Inbound
| T-code | Chức năng |
|--------|------|
| **/SCWM/PRDI** | Xử lý inbound delivery, post goods receipt |
| **/SCWM/TODLV_I** | Tạo warehouse task cất hàng |
| **/SCWM/TO_CONF** | Xác nhận warehouse task (desktop) |

Luồng: MM PO → inbound delivery → EWM (/SCWM/PRDI) → scan + QC → /SCWM/TODLV_I auto-bin → RF xác nhận.

### Outbound
| T-code | Chức năng |
|--------|------|
| **/SCWM/WAVE** | Lập & chạy wave |
| **/SCWM/TODLV_O** | Tạo warehouse task picking (không qua wave) |
| **/SCWM/PACK** | Đóng gói & nhãn |
| **/SCWM/PRDO** | Outbound delivery order, post goods issue |

Luồng: SD SO → outbound delivery → EWM → /SCWM/WAVE nhóm → /SCWM/RFUI (barcode) → /SCWM/PACK đóng gói → /SCWM/PRDO goods issue → chứng từ giao của đơn vị VC.

### RF / Mobile
| T-code | Chức năng |
|--------|------|
| **/SCWM/RFUI** | RF terminal cơ bản |
| **/SCWM/RSRC** | Quản lý resource (người dùng, xe nâng) cho RF |

### Quyết toán / Interface
| T-code | Chức năng |
|--------|------|
| **/SCWM/PI_CREATE, /SCWM/PI_PROCESS** | Kiểm kê (tạo / xử lý) |
| **/SCWM/TU** | Transportation unit (xếp hàng, kết nối TM) |
| **VLPOD** | Chứng từ giao (delivery trên ERP) |

## 🇻🇳 Bản địa hóa Việt Nam

### Vận hành trung tâm fulfillment online hằng ngày (số liệu ví dụ)
- Sáng(06-12): tập trung nhập — /SCWM/PRDI + /SCWM/TODLV_I (mục tiêu: nhận→bin < 2h)
- Trưa(12-17): tập trung picking — /SCWM/WAVE chia 3-4 wave, song song /SCWM/RFUI + /SCWM/PACK (300-500 dòng/h)
- Tối(17-22): đơn vị VC lấy hàng — /SCWM/PRDO + VLPOD (API chứng từ giao → khách theo dõi)

### Tích hợp tự động hóa
- Sorter, băng tải, AS/RS: Material Flow System (kết nối PLC) hoặc giao diện WCS

### Trung tâm hoàn trả
- /SCWM/PRDI (bin khu hoàn trả riêng) → QC → xuất lại or loại bỏ
- Tỷ lệ hoàn trả TMĐT cao (sau sale) → theo dõi riêng là thiết yếu

### Quyền riêng tư địa chỉ
- Bảo vệ địa chỉ giao; vai trò picking không có quyền xem địa chỉ
- Xóa địa chỉ sau thời gian lưu trữ

## ⚠️ Embedded vs Decentralized

| | Embedded | Decentralized |
|---|---|---|
| Ưu | đơn giản, không cần sao chép master data | throughput cao, độc lập, dễ mở rộng |
| Nhược | dùng chung tài nguyên và downtime với ERP | cấu hình phức tạp, giám sát giao diện |
| Khuyến nghị | kho có thể chạy cùng ERP | vận hành 24h, nhiều ERP, khối lượng lớn (quyết định theo sizing) |

Kiến trúc tham chiếu: S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data) → EWM (Decentralized) → API/EDI → TM → Sorter/RF/hệ thống VC.

## Vấn đề thường gặp

| Triệu chứng | Nguyên nhân | Chẩn đoán | Khắc phục |
|------------|------------|-----------|-----------|
| Picking trễ (wave ùn) | thiếu bin/bố trí item | /SCWM/MON | kiểm tra replenishment (/SCWM/REPL) và storage type search |
| Chứng từ giao chưa liên kết | chưa post goods issue/API VC | /SCWM/PRDO, VLPOD | kiểm tra API VC |
| Lỗi RF (không thấy hàng) | dữ liệu scan lệch | log RF | kiểm tra lại barcode |
| Lệch tồn | chưa xác nhận nhập/xuất | /SCWM/ERP_STOCKCHECK (EWM vs ERP) | post nhập/xuất còn mở, cycle count |
| Giảm hiệu năng | lượng > năng lực | /SCWM/MON, ST03N | chỉnh wave/scale |

## 📊 KPI (mục tiêu là ví dụ)
- Throughput nhập (100-200/h)
- Độ chính xác picking (lỗi /SCWM/MON < 0.5%)
- Thời gian giao (tạo đơn → in vận đơn < 30 phút)
- Độ chính xác tồn (> 99.5%)
- Khả dụng hệ thống (99.9% SLA)

## Chi tiết luồng (Process Flows)

Inbound:
```
MM PO → inbound delivery → phân phối sang EWM
/SCWM/PRDI: kiểm tra inbound delivery, post goods receipt
scan + QC → bất thường thì chỉ thị trả hàng
/SCWM/TODLV_I: tự phân bổ bin → RF xác nhận
```

Outbound:
```
SD SO → outbound delivery → phân phối sang EWM
/SCWM/WAVE: nhóm thành 3-4 wave
/SCWM/RFUI: picking (barcode) → RF scan xác nhận
/SCWM/PACK đóng gói → /SCWM/PRDO goods issue → chứng từ giao
```

Công việc RF:
```
1. Đăng nhập → chọn loại việc (nhập / picking / đóng gói)
2. Scan barcode sản phẩm hoặc nhập vị trí
3. Hệ thống so số lượng dự kiến → xác nhận hoặc cảnh báo
4. Xác nhận: nút RF → server cập nhật tức thì
```

Vận hành hằng ngày:
```
06-12 Nhập: /SCWM/PRDI + /SCWM/TODLV_I
12-17 Picking: /SCWM/WAVE + /SCWM/RFUI + /SCWM/PACK
17-22 Giao: /SCWM/PRDO + VLPOD đơn vị VC lấy hàng
```

Kiến trúc tham chiếu:
```
S/4HANA (Core) → qRFC (deliveries) / ALE, DRF (master data)
  → EWM (Decentralized) → API/EDI
  → TM → Sorter / RF / hệ thống VC
```

Hoàn trả:
```
Khách trả → /SCWM/PRDI (bin khu hoàn trả)
QC → tốt: xuất lại / lỗi: loại bỏ hoặc trả NSX
Theo dõi /SCWM/MON; xóa địa chỉ sau thời hạn lưu
```

## Liên quan
- `../../SKILL.md` — hướng dẫn EWM đầy đủ
- `../img/overview.md` — thiết lập IMG
- `../best-practices/operational.md` — hướng dẫn vận hành
