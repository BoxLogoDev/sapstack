<!-- Claude-authored draft (community review welcome) -->

# sap-btp Hướng dẫn nhanh (Tiếng Việt)

> Tham khảo nhanh cho SAP Business Technology Platform. Chi tiết đầy đủ ở `SKILL.md` và `references/ko/SKILL-ko.md`.

## 🔑 Thu thập thông tin môi trường

1. BTP runtime (Cloud Foundry / Kyma / ABAP Environment)
2. Khu vực (cân nhắc độ trễ)
3. Loại subscription (Free / Trial / Standard / Enterprise)

## 📚 Khối xây dựng cốt lõi

### CAP (Cloud Application Programming)
- **cds init** — khởi tạo project
- **db/schema.cds** — model dữ liệu
- **srv/*.cds** — định nghĩa service
- **srv/*.js** — logic tùy chỉnh
- Tự động sinh Fiori Elements

### Fiori / UI5
- Cấu hình **Launchpad**
- Service binding **OData V2 / V4**
- Hỗ trợ i18n qua resource bundle

### Integration Suite
- **Thiết kế iFlow** — Cloud Integration (Open Connectors không còn trong gia hạn; kiểm tra tính khả dụng)
- Adapter chính: HTTP/REST, SFTP, SOAP, OData, IDoc
- **API Management** — giới hạn tốc độ, áp dụng policy

### Security
- **XSUAA** — xác thực/phân quyền OAuth2
- **Destination Service** — kết nối hệ thống backend
- **Cloud Connector** — kết nối hệ thống on-premise

## 🇻🇳 Bản địa hóa Việt Nam

- **Khu vực Singapore (ap11, ap21)** — gần nhất với user VN; đo độ trễ thực tế
- **Bảo vệ dữ liệu cá nhân (Luật 91/2025/QH15, hiệu lực 01/01/2026)** — phân loại dữ liệu nhạy cảm trong BTP
- **Tích hợp Zalo / VNeID** — qua Identity Authentication (IAS)
- **Cổng thanh toán VN (VNPay, MoMo, ZaloPay)** — iFlow tùy chỉnh trong Integration Suite

## 🤖 Quy trình phát triển
1. `cds init` + modeling cục bộ
2. Git push → triển khai Cloud Foundry / Kyma
3. Đăng ký Fiori Launchpad
4. Ánh xạ role-collection XSUAA

## ⚠️ Lưu ý
- Phân tách **Cloud Foundry Space** — Dev/Test/Prod
- Không ghi credential của **Destination** vào source code; ưu tiên chứng chỉ hoặc OAuth
- Thay đổi **XSUAA xs-security.json** yêu cầu redeploy

## 📖 Tham khảo
- `../../SKILL.md`
- `../ko/SKILL-ko.md`
