<!-- Claude-authored draft (community review welcome) -->

# sap-cloud Hướng dẫn nhanh (Tiếng Việt)

> SAP S/4HANA Cloud Public Edition (Cloud PE) — bắt buộc Clean Core, mở rộng Key User, hai bản phát hành chính mỗi năm.

## 🔑 Thu thập thông tin môi trường
1. **Phiên bản Cloud PE** — 2502/2508/2602/2608 (YYMM, bản chính vào tháng 2 và tháng 8)
2. **Extension Tier** — Tier 1 (Key User) / Tier 2 (Side-by-Side BTP) / Tier 3 (On-Stack ABAP Cloud)
3. **Triển khai** — chỉ Cloud PE (cấm on-prem SE38/SE80/SMOD/CMOD)
4. **Change Control** — giai đoạn Fit-to-Standard vs Operations

## 📚 Điểm cốt lõi

### Nguyên tắc Clean Core (không thương lượng)
- Không sửa code/bảng chuẩn SAP
- Khách hàng không có STMS → software collection và ứng dụng transport, Test → Production
- Mở rộng chỉ qua mô hình 3-Tier

### Key User Extensibility (Tier 1)
- **Custom Fields**: ứng dụng Custom Fields → bật nơi sử dụng → publish
- **Custom Logic**: triển khai BAdI đã release trong ứng dụng Custom Logic (ABAP giới hạn)
- **Custom CDS Views**: phân tích chỉ đọc
- **Custom Business Objects**: định nghĩa node và field trong ứng dụng, sinh UI/service

### Fit-to-Standard
- Thích ứng quy trình chuẩn — chỉ gap mới thành Tier 1/2/3
- Workshop → quyết định scope → cấu hình CBC

### Cloud ALM
- Lifecycle triển khai/vận hành (cho khách hàng cloud, hướng đi sau Solution Manager)
- Quản lý task/test và giám sát vận hành; extension được chuyển bằng software collection

## 🇻🇳 Bản địa hóa Việt Nam
- **Nâng cấp release bắt buộc** (2 lần/năm) — không né được; review What's New và FSD trước
- **Bản địa hóa** — kiểm tra hóa đơn điện tử / country version có trong scope chuẩn Cloud PE
- **Đào tạo Clean Core** — chuyển từ phát triển Z tùy chỉnh sang Key User extensibility

## 🚨 Vấn đề thường gặp

### "Không có T-code chuẩn"
- Nguyên nhân: Cloud PE cấm SE38/SE80/SMOD/CMOD
- Khắc phục: thay bằng Key User Extensibility (Custom Logic/Fields)

### "Custom hỏng sau nâng cấp release"
- Nguyên nhân: dùng API deprecated
- Khắc phục: review What's New trước + test hồi quy trên hệ thống Test

## ⚠️ Cấm tuyệt đối
- ❌ Giả định T-code on-prem (SE38/SE80/SMOD/CMOD/SE16N)
- ❌ Sửa đối tượng chuẩn (vi phạm Clean Core)
- ❌ Cố né nâng cấp release

## 📖 Liên quan
- `../../SKILL.md` — nội dung chi tiết
- `../img/fit-to-standard.md` / `../img/key-user-extensibility.md`
- `sap-btp` — Tier 2 Side-by-Side
- `sap-s4-migration` — chuyển On-Prem → Cloud PE
