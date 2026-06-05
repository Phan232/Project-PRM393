# 📲 HƯỚNG DẪN SỬ DỤNG TÍNH NĂNG TẢI QR CODE

## 🎯 Tính Năng Mới

### 1️⃣ **Format Giá Tiền Đầy Đủ**
Tất cả giá tiền trong app giờ hiển thị chuẩn:
- ❌ Trước: `150000 đ`
- ✅ Sau: `150,000 VNĐ`

**Áp dụng cho:**
- ✅ Danh sách thuốc
- ✅ Tìm thuốc theo bệnh
- ✅ Giỏ hàng
- ✅ Đơn thuốc
- ✅ Lịch sử
- ✅ Màn hình pharmacy

---

### 2️⃣ **Tải Mã QR về Điện Thoại**

#### Cách Sử Dụng:

**Bước 1:** Vào "Đơn thuốc của tôi"
```
Trang chủ → Đơn thuốc của tôi
```

**Bước 2:** Chọn 1 đơn thuốc để xem chi tiết
```
Bấm vào đơn thuốc → Hiển thị mã QR
```

**Bước 3:** Bấm nút "Tải mã QR về máy"
```
┌────────────────────────┐
│   [Mã QR hiển thị]    │
└────────────────────────┘
┌────────────────────────┐
│ ⬇️ Tải mã QR về máy   │ ← BẤM VÀO ĐÂY
└────────────────────────┘
```

**Bước 4:** Cấp quyền (lần đầu tiên)
```
App cần quyền truy cập thư viện ảnh
[Cho phép] [Từ chối]
         ↑
    BẤM VÀO ĐÂY
```

**Bước 5:** Xem ảnh QR đã tải
```
Mở Thư viện ảnh → Tìm ảnh "QR_Order_..."
```

---

## 📱 Màn Hình Minh Họa

### Màn Hình Chi Tiết Đơn Thuốc:
```
╔══════════════════════════════════╗
║        Mã Nhận Thuốc            ║
║                                  ║
║    ┌────────────────┐           ║
║    │                │           ║
║    │   [QR CODE]    │           ║
║    │                │           ║
║    └────────────────┘           ║
║                                  ║
║      #Order123456789            ║
║                                  ║
║  "Đưa mã này cho hiệu thuốc"   ║
╚══════════════════════════════════╝

┌──────────────────────────────────┐
│                                  │
│  ⬇️  Tải mã QR về máy          │
│                                  │
└──────────────────────────────────┘
         ↑
   NÚT TẢI MỚI
```

---

## ✨ Lợi Ích

### 🔥 Sử Dụng Offline
- Không cần mở app
- Không cần internet
- Mở ảnh trực tiếp từ thư viện

### 📤 Chia Sẻ Dễ Dàng
- Gửi QR cho người nhà qua Zalo
- Gửi qua Messenger
- Gửi qua Email
- Người nhà có thể nhận thuốc thay

### 🖨️ In Ấn
- Có thể in QR ra giấy
- Tiện cho người lớn tuổi
- Bảo quản lâu dài

### 🔋 Tiết Kiệm Pin
- Không cần mở app
- Chỉ cần mở ảnh
- Nhanh chóng hơn

---

## 🎬 Các Tình Huống Sử Dụng

### Tình Huống 1: Đi Nhận Thuốc
```
1. Đặt đơn online ✅
2. Tải QR về máy 📥
3. Đến hiệu thuốc 🏪
4. Mở ảnh QR 📱
5. Nhân viên quét ✅
6. Nhận thuốc 💊
```

### Tình Huống 2: Gửi Người Nhà Nhận
```
1. Đặt đơn online ✅
2. Tải QR về máy 📥
3. Gửi ảnh QR cho mẹ qua Zalo 💬
4. Mẹ đến hiệu thuốc 👵
5. Đưa ảnh QR cho nhân viên 📱
6. Mẹ nhận thuốc về 💊
```

### Tình Huống 3: Mất Mạng/Hết Pin
```
1. Đặt đơn (còn pin, còn mạng) ✅
2. Tải QR về máy ngay 📥
3. Sau đó: Hết pin/Mất mạng ❌
4. Mượn điện thoại người khác 📱
5. Đăng nhập Google Photos/Cloud ☁️
6. Mở ảnh QR đã lưu 📸
7. Vẫn nhận được thuốc ✅
```

---

## ⚙️ Cài Đặt & Cấu Hình

### Quyền Cần Thiết:
- ✅ **Truy cập thư viện ảnh** (Photos)
- ℹ️ App sẽ tự động xin quyền lần đầu

### Hệ Điều Hành:
- ✅ Android 5.0 trở lên
- ✅ iOS 11.0 trở lên

### Dung Lượng:
- Mỗi QR code: ~15-25 KB
- 100 QR codes: ~2-3 MB
- Không lo về dung lượng! 🎉

---

## ❓ FAQ - Câu Hỏi Thường Gặp

### Q1: Tải QR về máy ở đâu?
**A:** Vào thư viện ảnh mặc định của điện thoại. Tên ảnh: `QR_Order_{mã đơn}.png`

### Q2: Không thấy nút "Tải mã QR"?
**A:** Kiểm tra:
- Đã cập nhật app lên version mới nhất chưa?
- Đang ở màn "Đơn thuốc của tôi" → Chi tiết đơn thuốc chưa?

### Q3: Bấm tải nhưng không thấy ảnh?
**A:** 
1. Kiểm tra đã cấp quyền truy cập thư viện chưa
2. Vào **Cài đặt → Apps → Shop App → Quyền → Photos** → Bật lên
3. Thử tải lại

### Q4: QR code bị mờ?
**A:** Không lo! QR được lưu ở chất lượng cao (3x resolution). Zoom in sẽ thấy rõ nét.

### Q5: Có thể tải nhiều QR code cùng lúc không?
**A:** Mỗi lần tải 1 QR. Nhưng quá trình rất nhanh (<1 giây).

### Q6: Xóa QR code trong app, ảnh đã tải có mất không?
**A:** **KHÔNG.** Ảnh đã lưu trong thư viện độc lập với app.

### Q7: Gỡ app, ảnh QR có mất không?
**A:** **KHÔNG.** Ảnh vẫn ở trong thư viện điện thoại.

---

## 🔧 Khắc Phục Sự Cố

### Lỗi: "Không thể lưu ảnh"
**Giải pháp:**
1. Kiểm tra quyền truy cập thư viện
2. Kiểm tra bộ nhớ điện thoại còn trống
3. Khởi động lại app
4. Thử lại

### Lỗi: "Cần cấp quyền để lưu ảnh"
**Giải pháp:**
```
Cài đặt điện thoại
  → Apps
    → Shop App
      → Quyền (Permissions)
        → Photos/Thư viện ảnh
          → BẬT LÊN ✅
```

### QR Code không quét được
**Giải pháp:**
1. Tăng độ sáng màn hình
2. Zoom to (phóng to) ảnh QR
3. Đảm bảo không bị che khuất
4. Làm sạch camera

---

## 🎉 Kết Luận

Tính năng **Tải QR code về máy** giúp bạn:
- 🚀 Nhanh hơn
- 💪 Tiện hơn
- 🔄 Linh hoạt hơn
- 🎯 Không lo mất mạng
- 🔋 Tiết kiệm pin
- 👨‍👩‍👧 Chia sẻ được

**Hãy thử ngay! 📥**

---

## 📞 Hỗ Trợ

Nếu gặp vấn đề, liên hệ:
- 📧 Email: support@shop_app.com
- 📱 Hotline: 1900-xxxx
- 💬 Chat trong app

---

**Version:** 1.0.0  
**Cập nhật:** 2026-06-04  
**Tính năng:** Tải QR Code + Format Giá Tiền
