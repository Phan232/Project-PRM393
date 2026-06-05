# 🔧 Fix Lỗi Gradle: "Address already in use"

## ❌ Lỗi Gặp Phải

```
FAILURE: Build failed with an exception.

* What went wrong:
Gradle could not start your build.
> Could not create service of type FileLockContentionHandler
> java.net.BindException: Address already in use: bind
```

---

## 🎯 Nguyên Nhân

Lỗi này xảy ra khi:
- ✅ Có một tiến trình Gradle daemon khác đang chạy
- ✅ Cổng mặc định của Gradle đã bị chiếm
- ✅ Build trước đó bị gián đoạn giữa chừng
- ✅ Android Studio/VS Code chạy nhiều instance

---

## ✅ Giải Pháp

### Cách 1: Dừng Gradle Daemon (Khuyên Dùng)

**Windows (PowerShell/CMD):**
```bash
cd android
.\gradlew --stop
```

**Mac/Linux:**
```bash
cd android
./gradlew --stop
```

**Kết quả mong đợi:**
```
Stopping Daemon(s)
1 Daemon stopped
```

---

### Cách 2: Flutter Clean + Pub Get

Nếu cách 1 không hiệu quả:

```bash
# Bước 1: Clean build cache
flutter clean

# Bước 2: Re-install dependencies
flutter pub get

# Bước 3: Thử build lại
flutter run
```

---

### Cách 3: Kill Process Gradle Thủ Công

**Windows:**
```powershell
# Tìm process
tasklist | findstr java

# Kill process (thay <PID> bằng Process ID)
taskkill /F /PID <PID>
```

**Mac/Linux:**
```bash
# Tìm process
ps aux | grep gradle

# Kill process
kill -9 <PID>
```

---

### Cách 4: Xóa Gradle Cache

Nếu tất cả cách trên không work:

**Windows:**
```
C:\Users\{YourUsername}\.gradle\caches
→ Xóa thư mục này
```

**Mac/Linux:**
```bash
rm -rf ~/.gradle/caches
```

Sau đó:
```bash
flutter clean
flutter pub get
```

---

## 🚀 Quy Trình Fix Nhanh (Recommended)

### Bước 1: Stop Gradle
```bash
cd android
.\gradlew --stop
```

### Bước 2: Clean Project
```bash
flutter clean
```

### Bước 3: Get Dependencies
```bash
flutter pub get
```

### Bước 4: Run App
```bash
flutter run
```

---

## 🔄 Đã Fix Thành Công!

Sau khi chạy các lệnh trên, bạn sẽ thấy:

```
✅ Stopping Daemon(s) - 1 Daemon stopped
✅ Deleting build... - 691ms
✅ Got dependencies!
✅ Launching lib\main.dart on SM X910N in debug mode...
✅ Built build\app\outputs\flutter-apk\app-debug.apk
```

---

## 📝 Lưu Ý

### Khi Nào Xảy Ra Lỗi:
- Khi build bị gián đoạn (Ctrl+C)
- Khi đóng IDE đột ngột
- Khi chạy nhiều Flutter project cùng lúc
- Sau khi update Gradle/Android SDK

### Phòng Tránh:
- ✅ Luôn dùng `Ctrl+C` hoặc Stop button để dừng app đúng cách
- ✅ Đóng IDE bình thường (không force close)
- ✅ Chỉ chạy 1 Flutter project tại 1 thời điểm
- ✅ Chạy `flutter clean` định kỳ

---

## 🛠️ Troubleshooting Nâng Cao

### Lỗi: "Permission Denied"
**Giải pháp:**
```bash
# Windows: Chạy CMD/PowerShell với quyền Administrator
# Mac/Linux:
chmod +x android/gradlew
```

### Lỗi: "Gradle version incompatible"
**Giải pháp:**
```bash
# Update Gradle wrapper
cd android
.\gradlew wrapper --gradle-version 8.14
```

### Lỗi: "Could not find Gradle"
**Giải pháp:**
```bash
# Reinstall Flutter
flutter doctor -v
flutter upgrade
```

---

## 📊 Tóm Tắt Nhanh

| Lỗi | Giải Pháp | Thời Gian |
|-----|-----------|-----------|
| Address already in use | `gradlew --stop` | ~5 giây |
| Build cache issues | `flutter clean` | ~30 giây |
| Dependency issues | `flutter pub get` | ~1 phút |
| All above | Cả 3 lệnh | ~2 phút |

---

## ✅ Checklist

Sau khi fix, kiểm tra:
- [ ] Gradle daemon đã stopped
- [ ] Build folder đã được xóa
- [ ] Dependencies đã được cài lại
- [ ] App build thành công
- [ ] App chạy được trên thiết bị

---

## 🎉 Kết Quả

Sau khi làm theo hướng dẫn:
- ✅ Lỗi "Address already in use" đã fix
- ✅ App build và chạy bình thường
- ✅ Có thể test tính năng tải QR code

**Giờ bạn có thể test app với:**
1. ✅ Format giá tiền với dấu phẩy và VNĐ
2. ✅ Tính năng tải QR code về máy

---

## 📞 Cần Thêm Hỗ Trợ?

Nếu vẫn gặp lỗi:
1. Chụp màn hình full error message
2. Chạy `flutter doctor -v` và gửi kết quả
3. Kiểm tra Java version: `java -version`
4. Kiểm tra Gradle version: `.\gradlew --version`

---

**Cập nhật:** 2026-06-04  
**Status:** ✅ Đã fix thành công
