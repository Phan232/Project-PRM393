# HƯỚNG DẪN TRIỂN KHAI - Shop App

## 📋 Tổng Quan Thay Đổi

### Vấn Đề Đã Sửa
1. ✅ "Đơn thuốc của tôi" hiện có màn hình riêng với mã QR
2. ✅ "Lịch sử đơn" có nút "Mua lại đơn thuốc"
3. ✅ Phân tách rõ ràng 2 chức năng
4. ✅ Hoàn thiện models thiếu
5. ✅ Thống nhất kiểu dữ liệu

---

## 🗂️ Cấu Trúc File Mới

```
lib/
├── models/
│   ├── medicine.dart          [UPDATED] price: double → int
│   ├── prescription.dart      [NEW] Class Prescription đầy đủ
│   └── symptom.dart          [NEW] Class Symptom đầy đủ
│
├── order/                    [NEW FOLDER]
│   ├── my_prescriptions_screen.dart           [NEW]
│   └── prescription_order_detail_screen.dart  [NEW]
│
├── home/
│   └── home_screen.dart      [UPDATED] Fixed navigation
│
└── screens/
    └── history_screen.dart   [UPDATED] Added userId filter
```

---

## 🔧 Chi Tiết Thay Đổi

### 1. Medicine Model (lib/models/medicine.dart)

**Trước:**
```dart
class Medicine {
  double price;  // ❌ Không nhất quán
}
```

**Sau:**
```dart
class Medicine {
  int price;  // ✅ Thống nhất với CartItem và OrderItem
  
  // Xử lý backward compatibility
  factory Medicine.fromMap(String id, Map<String, dynamic> map) {
    return Medicine(
      price: (map['price'] is int)
          ? map['price']
          : (map['price'] is double)
              ? (map['price'] as double).toInt()
              : int.tryParse(map['price'].toString()) ?? 0,
    );
  }
}
```

---

### 2. Prescription Model (lib/models/prescription.dart)

**File mới:**
```dart
class Prescription {
  final String id;
  final String name;
  final String description;
  final List<String> symptoms;      // Danh sách triệu chứng
  final List<String> medicineIds;   // Danh sách ID thuốc

  // Factory constructor để parse từ Firestore
  factory Prescription.fromMap(String id, Map<String, dynamic> map);
  
  // Chuyển thành Map để lưu vào Firestore
  Map<String, dynamic> toMap();
}
```

**Cấu trúc Firestore:**
```
prescriptions/{prescriptionId}
  ├── name: "Đơn thuốc cảm cúm"
  ├── description: "Điều trị cảm cúm thông thường"
  ├── symptoms: ["ho", "sốt", "đau đầu"]
  └── medicineIds: ["med1", "med2", "med3"]
```

---

### 3. Symptom Model (lib/models/symptom.dart)

**File mới:**
```dart
class Symptom {
  final String id;
  final String name;
  final String description;
  final String icon;  // Tên icon hoặc path
}
```

**Cấu trúc Firestore:**
```
symptoms/{symptomId}
  ├── name: "Đau đầu"
  ├── description: "Cảm giác đau vùng đầu"
  └── icon: "headache"
```

---

### 4. My Prescriptions Screen

**File: `lib/order/my_prescriptions_screen.dart`**

**Chức năng:**
- Hiển thị đơn hàng đang xử lý (pending, preparing, ready)
- Filter theo userId (chỉ đơn của user hiện tại)
- Bấm vào → Xem mã QR và chi tiết

**Query Firestore:**
```dart
FirebaseFirestore.instance
  .collection("orders")
  .where("userId", isEqualTo: user.uid)
  .where("status", whereIn: ["pending", "preparing", "ready"])
  .orderBy("createdAt", descending: true)
  .snapshots()
```

**UI Features:**
- Card với border màu theo status
- Icon status động
- Thời gian relative (5 phút trước, 2 giờ trước...)
- Icon QR ở góc phải
- Empty state khi chưa có đơn

---

### 5. Prescription Order Detail Screen

**File: `lib/order/prescription_order_detail_screen.dart`**

**Chức năng:**
- Hiển thị mã QR lớn để nhận thuốc
- Thông tin chi tiết đơn hàng
- Status realtime từ Firestore
- **KHÔNG có nút "Mua lại"**

**Layout:**
```
┌─────────────────────────┐
│   ╔═══════════════╗     │  ← QR Code với gradient
│   ║  QR CODE      ║     │
│   ║  [█████████]  ║     │
│   ╚═══════════════╝     │
│   Mã: #123456789        │
└─────────────────────────┘

┌─────────────────────────┐
│  ⚠️ Đang chuẩn bị       │  ← Status Card
│  Hiệu thuốc đang...     │
└─────────────────────────┘

┌─────────────────────────┐
│  Thông tin đơn hàng     │  ← Info Card
│  - Khách hàng           │
│  - SĐT                  │
│  - Địa chỉ              │
└─────────────────────────┘

┌─────────────────────────┐
│  Danh sách thuốc        │  ← Medicine List
│  💊 Paracetamol         │
│  💊 Vitamin C           │
└─────────────────────────┘

┌─────────────────────────┐
│  Tổng: 150,000 đ        │  ← Total
└─────────────────────────┘
```

**Status Mapping:**
```dart
Color getStatusColor(String status) {
  switch (status) {
    case "pending":    return Colors.orange;
    case "preparing":
    case "ready":      return primaryBlue;
    case "completed":  return primaryGreen;
    case "cancelled":  return Colors.red;
  }
}
```

---

### 6. History Screen Update

**File: `lib/screens/history_screen.dart`**

**Thay đổi:**

**Query cũ:**
```dart
// ❌ Hiển thị đơn của TẤT CẢ users
FirebaseFirestore.instance
  .collection("orders")
  .orderBy("createdAt", descending: true)
```

**Query mới:**
```dart
// ✅ Chỉ đơn của user hiện tại
FirebaseFirestore.instance
  .collection("orders")
  .where("userId", isEqualTo: user.uid)
  .orderBy("createdAt", descending: true)
```

**OrderDetailScreen vẫn giữ nguyên:**
- Có nút "Mua lại đơn này"
- Hàm `buyAgain()` thêm thuốc vào giỏ

---

### 7. Home Screen Navigation

**File: `lib/home/home_screen.dart`**

**Import mới:**
```dart
import '../order/my_prescriptions_screen.dart';
```

**Navigation cũ:**
```dart
_QuickAction(
  label: "Đơn thuốc\ncủa tôi",
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const HistoryScreen(),  // ❌ SAI
    ),
  ),
),
```

**Navigation mới:**
```dart
_QuickAction(
  label: "Đơn thuốc\ncủa tôi",
  onTap: () => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MyPrescriptionsScreen(),  // ✅ ĐÚNG
    ),
  ),
),
```

---

## 🔥 Firestore Index Requirements

Sau khi chạy app, Firebase sẽ báo lỗi thiếu index. Làm theo hướng dẫn:

### Index 1: My Prescriptions Query
```
Collection: orders
Fields:
  - userId (Ascending)
  - status (Ascending)
  - createdAt (Descending)
```

### Index 2: History Query
```
Collection: orders
Fields:
  - userId (Ascending)
  - createdAt (Descending)
```

**Cách tạo:**
1. Copy link từ error message trong console
2. Mở link → Firebase tự động tạo index
3. Đợi vài phút cho index được build

---

## 🎯 User Flow Hoàn Chỉnh

### Flow 1: Đặt đơn mới
```
1. User chọn thuốc → Giỏ hàng
2. Checkout → Điền thông tin
3. Xác nhận → QRScreen (mã QR ngay lập tức)
4. Về trang chủ
5. "Đơn thuốc của tôi" → Thấy đơn vừa đặt
6. Bấm vào → Xem lại mã QR bất cứ lúc nào
```

### Flow 2: Xem đơn đang xử lý
```
1. Home → "Đơn thuốc của tôi"
2. Thấy các đơn: pending, preparing, ready
3. Bấm vào đơn
4. Xem mã QR + Thông tin chi tiết
5. ❌ KHÔNG có nút "Mua lại"
```

### Flow 3: Xem lịch sử và mua lại
```
1. Home → "Lịch sử đơn"
2. Thấy TẤT CẢ đơn (kể cả completed, cancelled)
3. Bấm vào đơn
4. Xem chi tiết
5. ✅ Bấm "Mua lại đơn này"
6. Thuốc được thêm vào giỏ hàng
7. Checkout như đơn mới
```

---

## 🧪 Testing Guide

### Test Case 1: Đơn mới xuất hiện đúng chỗ
```
1. Đặt đơn mới
2. Kiểm tra "Đơn thuốc của tôi" → Phải có đơn mới
3. Kiểm tra "Lịch sử đơn" → Cũng phải có
4. Bấm vào từ "Đơn thuốc của tôi" → Thấy QR, KHÔNG có "Mua lại"
5. Bấm vào từ "Lịch sử" → Thấy chi tiết, CÓ "Mua lại"
```

### Test Case 2: Status transition
```
1. Đặt đơn (status: pending)
2. Vào "Đơn thuốc của tôi" → Thấy đơn với status màu cam
3. Admin đổi status → preparing
4. Màn hình tự động cập nhật (do StreamBuilder)
5. Admin đổi → completed
6. Đơn biến mất khỏi "Đơn thuốc của tôi"
7. Vẫn thấy trong "Lịch sử đơn"
```

### Test Case 3: Mua lại đơn cũ
```
1. Vào "Lịch sử đơn"
2. Chọn 1 đơn cũ
3. Bấm "Mua lại"
4. Kiểm tra giỏ hàng → Phải có đủ thuốc với số lượng đúng
5. Checkout → Tạo đơn MỚI
6. Đơn cũ vẫn giữ nguyên
```

### Test Case 4: Filter theo user
```
1. Đăng nhập user A → Đặt đơn
2. Đăng xuất
3. Đăng nhập user B
4. Vào "Đơn thuốc của tôi" → KHÔNG thấy đơn của user A
5. Vào "Lịch sử đơn" → KHÔNG thấy đơn của user A
```

---

## ⚠️ Lưu Ý Quan Trọng

### 1. Backward Compatibility
- Medicine.price đã xử lý chuyển đổi từ double → int
- Dữ liệu cũ vẫn hoạt động bình thường

### 2. Firestore Security Rules
Cần update rules để đảm bảo user chỉ thấy đơn của mình:

```javascript
match /orders/{orderId} {
  allow read: if request.auth != null && 
                 resource.data.userId == request.auth.uid;
  allow write: if request.auth != null;
}
```

### 3. Empty States
Cả 2 màn hình đều có empty state thân thiện:
- Icon lớn
- Message rõ ràng
- Không gây bối rối cho user

### 4. Realtime Updates
- Sử dụng `snapshots()` thay vì `get()`
- Status thay đổi → UI tự động cập nhật
- Không cần refresh

---

## 📱 Screenshots Layout

### My Prescriptions Screen
```
┌───────────────────────────────┐
│  ←  Đơn thuốc của tôi         │
├───────────────────────────────┤
│                               │
│  ┌─────────────────────────┐  │
│  │ 🔄 #123456              │  │
│  │ [Đang chuẩn bị]         QR│
│  │ 2 giờ trước   150,000đ  │  │
│  └─────────────────────────┘  │
│                               │
│  ┌─────────────────────────┐  │
│  │ ✓ #123455               │  │
│  │ [Sẵn sàng nhận]         QR│
│  │ 1 ngày trước  200,000đ  │  │
│  └─────────────────────────┘  │
│                               │
└───────────────────────────────┘
```

### Prescription Detail Screen
```
┌───────────────────────────────┐
│  ←  Chi tiết đơn thuốc        │
├───────────────────────────────┤
│                               │
│  ╔═══════════════════════╗    │
│  ║     QR CODE HERE      ║    │
│  ║   [████████████]      ║    │
│  ║                       ║    │
│  ║   Mã nhận thuốc       ║    │
│  ║   #123456789          ║    │
│  ╚═══════════════════════╝    │
│                               │
│  📋 Đang chuẩn bị             │
│     Hiệu thuốc đang...        │
│                               │
│  👤 Thông tin                 │
│     Nguyễn Văn A              │
│     0123456789                │
│                               │
│  💊 Danh sách thuốc           │
│     • Paracetamol             │
│     • Vitamin C               │
│                               │
│  💰 Tổng: 150,000 đ           │
│                               │
└───────────────────────────────┘
```

---

## 🚀 Deploy Checklist

- [x] Code đã được update
- [ ] Test trên emulator/simulator
- [ ] Test trên thiết bị thật
- [ ] Tạo Firestore indexes
- [ ] Update security rules
- [ ] Test với nhiều users
- [ ] Test các edge cases
- [ ] Update version trong pubspec.yaml
- [ ] Commit code với message rõ ràng
- [ ] Build APK/IPA
- [ ] Deploy lên store (nếu cần)

