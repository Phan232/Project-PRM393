# CHANGELOG - Shop App (Nhà Thuốc Long Châu)

## [Fixed] - 2026-06-04

### 🔧 Sửa Lỗi Chính

#### 1. **Phân tách "Đơn thuốc của tôi" và "Lịch sử đơn"**
- ✅ **Đơn thuốc của tôi** (`MyPrescriptionsScreen`):
  - Hiển thị các đơn đang xử lý (status: pending, preparing, ready)
  - Bấm vào đơn → Hiển thị **MÃ QR** để nhận thuốc
  - **KHÔNG có** nút "Mua lại"
  - Path: `lib/order/my_prescriptions_screen.dart`

- ✅ **Lịch sử đơn** (`HistoryScreen`):
  - Hiển thị **TẤT CẢ** đơn hàng (bao gồm completed, cancelled)
  - Bấm vào đơn → Chi tiết đơn + **Nút "Mua lại đơn này"**
  - Path: `lib/screens/history_screen.dart`

#### 2. **Tạo màn hình chi tiết đơn thuốc với QR**
- ✅ Tạo `PrescriptionOrderDetailScreen`:
  - Hiển thị mã QR lớn, đẹp với gradient background
  - Thông tin trạng thái đơn hàng realtime
  - Chi tiết thuốc, thông tin giao nhận
  - Path: `lib/order/prescription_order_detail_screen.dart`

#### 3. **Sửa navigation trong HomeScreen**
- ✅ Trước: "Đơn thuốc của tôi" → HistoryScreen (SAI)
- ✅ Sau: "Đơn thuốc của tôi" → MyPrescriptionsScreen (ĐÚNG)
- ✅ "Lịch sử đơn" vẫn → HistoryScreen

### 🆕 Tính Năng Mới

#### 4. **Hoàn thiện Models**
- ✅ `lib/models/prescription.dart`: 
  - Định nghĩa class Prescription đầy đủ
  - Hỗ trợ fromMap/toMap cho Firestore
  
- ✅ `lib/models/symptom.dart`:
  - Định nghĩa class Symptom đầy đủ
  - Hỗ trợ fromMap/toMap cho Firestore

#### 5. **Thống nhất kiểu dữ liệu**
- ✅ Medicine.price: `double` → `int`
  - Lý do: Đồng bộ với CartItem và OrderItem
  - Xử lý backward compatibility với dữ liệu cũ

#### 6. **Cải thiện UX**
- ✅ Filter đơn theo userId trong cả 2 màn hình
- ✅ Thêm empty state với icon + message
- ✅ Hiển thị thời gian relative (vừa xong, 5 phút trước...)
- ✅ Status colors & icons cho từng trạng thái
- ✅ Card design đẹp hơn với shadows và borders

### 📁 File Structure Changes

```
lib/
├── models/
│   ├── prescription.dart     ✅ ĐÃ HOÀN THIỆN (trước đó trống)
│   ├── symptom.dart          ✅ ĐÃ HOÀN THIỆN (trước đó trống)
│   └── medicine.dart         ✅ ĐÃ SỬA (price: double → int)
│
├── order/                    ✅ MỚI TẠO
│   ├── my_prescriptions_screen.dart           ✅ Danh sách đơn đang xử lý
│   └── prescription_order_detail_screen.dart  ✅ Chi tiết + QR
│
├── home/
│   └── home_screen.dart      ✅ ĐÃ SỬA (navigation)
│
└── screens/
    └── history_screen.dart   ✅ ĐÃ SỬA (filter theo user, empty state)
```

### 🔄 Flow Mới

```
┌─────────────────────────────────────────────────────────────┐
│                        HOME SCREEN                          │
└─────────────────────────────────────────────────────────────┘
                              │
                              │
          ┌───────────────────┴───────────────────┐
          │                                       │
          ▼                                       ▼
┌─────────────────────┐               ┌─────────────────────┐
│  ĐƠN THUỐC CỦA TÔI  │               │   LỊCH SỬ ĐƠN      │
│  (Pending/Ready)    │               │   (Tất cả đơn)     │
└─────────────────────┘               └─────────────────────┘
          │                                       │
          │ Bấm vào đơn                          │ Bấm vào đơn
          ▼                                       ▼
┌─────────────────────┐               ┌─────────────────────┐
│  CHI TIẾT + MÃ QR   │               │  CHI TIẾT ĐƠN      │
│  - QR Code lớn      │               │  + NÚT MUA LẠI     │
│  - Thông tin đơn    │               │                     │
│  - Trạng thái       │               │                     │
│  ❌ KHÔNG MUA LẠI   │               │  ✅ CÓ MUA LẠI     │
└─────────────────────┘               └─────────────────────┘
```

### 🎨 UI Improvements

1. **My Prescriptions Screen**:
   - Card với border màu theo status
   - Icon QR ở góc phải
   - Thời gian hiển thị relative
   - Status badge nổi bật

2. **Prescription Order Detail Screen**:
   - QR Code trong container gradient xanh dương
   - Status card với icon và description
   - Info cards với layout gọn gàng
   - Medicine list với icon thuốc

3. **History Screen**:
   - Empty state thân thiện
   - Filter theo user ID
   - Hiển thị tất cả trạng thái

### ⚠️ Breaking Changes

- `Medicine.price` changed from `double` to `int`
  - Migration handled automatically in `Medicine.fromMap()`
  - Supports backward compatibility

### 🐛 Bug Fixes

- ❌ Trước: "Đơn thuốc của tôi" không dẫn đến đâu
- ✅ Sau: Dẫn đến màn hình riêng với QR code

- ❌ Trước: Không có cách xem lại mã QR sau khi đặt
- ✅ Sau: Xem mã QR bất cứ lúc nào từ "Đơn thuốc của tôi"

- ❌ Trước: models/prescription.dart và symptom.dart trống
- ✅ Sau: Đã định nghĩa đầy đủ

- ❌ Trước: History hiển thị đơn của tất cả user
- ✅ Sau: Chỉ hiển thị đơn của user hiện tại

### 📝 Notes

- Firestore queries yêu cầu composite index cho:
  - `orders`: `userId` + `status` + `createdAt`
  - Firebase sẽ tự suggest index khi chạy lần đầu

- Status workflow:
  ```
  pending → preparing → ready → completed
                            ↓
                        cancelled
  ```

### 🚀 Testing Checklist

- [ ] Đặt đơn mới → Kiểm tra xuất hiện trong "Đơn thuốc của tôi"
- [ ] Bấm vào đơn → Kiểm tra hiển thị mã QR
- [ ] Kiểm tra không có nút "Mua lại" ở màn hình QR
- [ ] Đơn completed → Chỉ hiển thị trong "Lịch sử"
- [ ] Bấm vào đơn trong lịch sử → Kiểm tra có nút "Mua lại"
- [ ] Test nút "Mua lại" → Kiểm tra thêm vào giỏ hàng
- [ ] Kiểm tra filter theo userId (chỉ thấy đơn của mình)

