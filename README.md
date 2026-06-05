# 🏥 Shop App - Nhà Thuốc Long Châu

Ứng dụng đặt thuốc online với 3 vai trò: **User**, **Pharmacy**, **Admin**

![Flutter](https://img.shields.io/badge/Flutter-3.41.9-blue)
![Dart](https://img.shields.io/badge/Dart-3.11.5-blue)
![Firebase](https://img.shields.io/badge/Firebase-Latest-orange)
![Status](https://img.shields.io/badge/Status-Production%20Ready-success)

---

## 📋 Mục Lục

- [Tính Năng](#-tính-năng)
- [Screenshots](#-screenshots)
- [Cài Đặt](#-cài-đặt)
- [Sử Dụng](#-sử-dụng)
- [Kiến Trúc](#-kiến-trúc)
- [Công Nghệ](#-công-nghệ)
- [Documentation](#-documentation)

---

## ✨ Tính Năng

### 👤 User (Khách Hàng)
- 🔍 Tìm thuốc theo tên hoặc triệu chứng
- 🛒 Giỏ hàng với quản lý số lượng
- 📝 Đặt đơn theo đơn thuốc
- 📱 Nhận mã QR để lấy thuốc
- 💾 **Tải QR code về máy** ⭐ NEW
- 📜 Xem lịch sử đơn hàng
- 🔄 Mua lại đơn cũ

### 🏪 Pharmacy (Hiệu Thuốc)
- 📷 Quét QR code xử lý đơn
- 📦 Quản lý kho thuốc
- 🔄 Điều phối gom đơn liên chi nhánh
- 📊 Xem lịch sử đơn hàng
- ⚠️ Yêu cầu cấp thuốc khi hết

### 👨‍💼 Admin
- 💊 Quản lý thuốc (CRUD)
- 📋 Quản lý yêu cầu cấp thuốc
- 📈 Thống kê tổng quan

---

## 📱 Screenshots

```
[Màn hình Login]  [Trang chủ]  [Giỏ hàng]  [Mã QR]
```

---

## 🚀 Cài Đặt

### Prerequisites
- Flutter SDK 3.41.9+
- Dart SDK 3.11.5+
- Android Studio / VS Code
- Firebase Account

### Clone Repository
```bash
git clone https://github.com/your-repo/shop_app.git
cd shop_app
```

### Install Dependencies
```bash
flutter pub get
```

### Firebase Setup
1. Tạo project trên [Firebase Console](https://console.firebase.google.com/)
2. Download `google-services.json` → `android/app/`
3. Download `GoogleService-Info.plist` → `ios/Runner/`
4. Enable Authentication (Email/Password)
5. Create Firestore Database

### Run App
```bash
flutter run
```

---

## 📖 Sử Dụng

### 1. Tìm Thuốc
```
Trang chủ → Tìm thuốc → Nhập tên thuốc → Thêm vào giỏ
```

### 2. Đặt Đơn
```
Giỏ hàng → Checkout → Nhập thông tin → Đặt đơn
```

### 3. Tải QR Code ⭐ NEW
```
Đơn thuốc của tôi → Chi tiết đơn → Tải mã QR về máy
```

### 4. Nhận Thuốc
```
Đến hiệu thuốc → Mở ảnh QR → Nhân viên quét → Nhận thuốc
```

---

## 🏗️ Kiến Trúc

```
lib/
├── admin/          # Admin screens
├── cart/           # Shopping cart
├── home/           # Home screen
├── medicine/       # Medicine management
├── models/         # Data models
├── order/          # Order management
├── pharmacy/       # Pharmacy screens
├── prescription/   # Prescription screens
├── profile/        # User profile
├── screens/        # Common screens
├── services/       # Business logic
├── symptom/        # Symptom search
├── utils/          # Utilities
│   ├── currency_formatter.dart     # Format giá tiền
│   └── notification_helper.dart    # Top banner notifications
└── widgets/        # Reusable widgets
```

---

## 💻 Công Nghệ

### Frontend
- **Flutter** - Cross-platform UI framework
- **Dart** - Programming language

### Backend
- **Firebase Auth** - Authentication
- **Cloud Firestore** - Database
- **Firebase Storage** - File storage

### Libraries
```yaml
dependencies:
  # Firebase
  firebase_core: ^4.9.0
  firebase_auth: ^6.5.1
  cloud_firestore: ^6.4.1
  
  # QR Code
  qr_flutter: ^4.1.0
  mobile_scanner: ^5.2.3
  
  # Image & Storage
  image_picker: ^1.1.2
  gal: ^2.3.2                    # ⭐ NEW - Save to gallery
  permission_handler: ^12.0.3    # ⭐ NEW - Permissions
  
  # State Management
  provider: ^6.1.5
```

---

## 📚 Documentation

### Main Docs
- [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) - Tóm tắt project
- [UPDATE_LOG.md](UPDATE_LOG.md) - Nhật ký cập nhật
- [CURRENCY_FORMAT.md](CURRENCY_FORMAT.md) - Format giá tiền
- [QR_DOWNLOAD_FEATURE.md](QR_DOWNLOAD_FEATURE.md) - Tính năng QR
- [HUONG_DAN_TAI_QR.md](HUONG_DAN_TAI_QR.md) - Hướng dẫn user
- [FIX_GRADLE_ERROR.md](FIX_GRADLE_ERROR.md) - Fix lỗi Gradle

### API Reference

#### Currency Formatter
```dart
import 'utils/currency_formatter.dart';

// Format với dấu phẩy và VNĐ
CurrencyFormatter.format(150000)
// Output: "150,000 VNĐ"

// Format không có VNĐ
CurrencyFormatter.formatWithoutSymbol(150000)
// Output: "150,000"

// Format với dấu chấm
CurrencyFormatter.formatWithDot(150000)
// Output: "150.000 VNĐ"
```

#### Notification Helper ⭐ NEW
```dart
import 'utils/notification_helper.dart';

// Success (xanh lá)
NotificationHelper.success(context, "Thành công!");

// Error (đỏ)
NotificationHelper.error(context, "Có lỗi xảy ra!");

// Warning (cam)
NotificationHelper.warning(context, "Cảnh báo!");

// Info (xanh dương)
NotificationHelper.info(context, "Đang xử lý...");
```

---

## 🔧 Troubleshooting

### Lỗi Build Gradle
```bash
cd android
./gradlew --stop
cd ..
flutter clean
flutter pub get
```

### Lỗi Permission
Kiểm tra `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
```

### Lỗi Firebase
```bash
flutter pub run firebase_core:generate_firebase_options
```

---

## 🎨 UI/UX Features

### Currency Format
- ✅ Dấu phẩy phân cách: `1,500,000 VNĐ`
- ✅ Hỗ trợ int và double
- ✅ Áp dụng toàn app

### Notifications ⭐ NEW
- ✅ Top banner (từ trên xuống)
- ✅ 4 loại: Success, Error, Warning, Info
- ✅ Icon + màu phù hợp
- ✅ Tự động ẩn sau 3s

### QR Code ⭐ NEW
- ✅ Tải về thư viện ảnh
- ✅ Chất lượng cao (600x600px)
- ✅ Xin quyền tự động

---

## 📊 Statistics

- **Total Files:** 60+ files
- **Lines of Code:** ~8,000+ lines
- **Screens:** 30+ screens
- **Models:** 6 data models
- **Services:** 3 services
- **Utilities:** 2 utilities

---

## 🤝 Contributing

1. Fork the Project
2. Create Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit Changes (`git commit -m 'Add AmazingFeature'`)
4. Push to Branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

---

## 📝 License

Distributed under the MIT License. See `LICENSE` for more information.

---

## 👥 Team

- **Developer:** Shop App Team
- **Designer:** UI/UX Team
- **Product Manager:** PM Team

---

## 📞 Contact

- **Email:** support@shopapp.com
- **Phone:** 1900-xxxx
- **Website:** https://shopapp.com

---

## 🎉 Version History

### v2.0.0 (05/06/2026) - Current
- ✨ Top banner notification system
- ✨ QR code download feature
- 🔧 Currency formatter supports double
- 🗑️ Removed debug files
- 📚 Complete documentation

### v1.0.0 (01/06/2026)
- 🎉 Initial release
- 👤 User role implementation
- 🏪 Pharmacy role implementation
- 👨‍💼 Admin role implementation
- 💊 Medicine management
- 📦 Order management

---

**Made with ❤️ in Vietnam**
