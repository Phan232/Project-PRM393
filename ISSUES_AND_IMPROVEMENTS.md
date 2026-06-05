# VẤN ĐỀ VÀ CẢI TIẾN - Shop App

## ✅ ĐÃ SỬA (Session này)

1. ✅ **Đơn thuốc của tôi** - Đã có màn hình riêng với QR
2. ✅ **Lịch sử đơn** - Đã có nút "Mua lại"
3. ✅ **Models thiếu** - Prescription và Symptom đã hoàn thiện
4. ✅ **Medicine price** - Đã thống nhất từ double → int
5. ✅ **Navigation** - HomeScreen đã fix đúng flow
6. ✅ **Filter orders** - Chỉ hiển thị đơn của user hiện tại

---

## 🔴 VẤN ĐỀ NGHIÊM TRỌNG (Cần sửa ngay)

### 1. **Bảo mật: Mã hiệu thuốc hardcoded**
**File:** `lib/services/auth_service.dart`

```dart
static const String pharmacyCode = "atphan";  // ❌ Không an toàn
```

**Vấn đề:**
- Mã cố định trong code → Dễ bị lộ
- Tất cả người dùng thấy cùng 1 mã
- Không thể thay đổi mà không build lại app

**Giải pháp:**
1. **Ngắn hạn:** Lưu trong Firebase Remote Config
2. **Dài hạn:** Hệ thống verify email hoặc phone từ pharmacy

```dart
// Đề xuất cải tiến:
Future<bool> verifyPharmacyCode(String code) async {
  final doc = await FirebaseFirestore.instance
      .collection("pharmacy_codes")
      .doc(code)
      .get();
  
  return doc.exists && doc.data()?["isActive"] == true;
}
```

---

### 2. **Firebase Security Rules chưa có**
**Vấn đề:**
- Hiện tại mọi user có thể đọc đơn của người khác
- Admin/pharmacy có thể sửa dữ liệu tuỳ ý
- Không có validation

**Giải pháp cần implement:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Orders collection
    match /orders/{orderId} {
      allow read: if request.auth != null && (
        resource.data.userId == request.auth.uid ||
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'pharmacy']
      );
      
      allow create: if request.auth != null;
      
      allow update: if request.auth != null && (
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'pharmacy']
      );
    }
    
    // Medicines - Read only for users, write for admin
    match /medicines/{medicineId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Pharmacies - Read only for users, write for admin/pharmacy
    match /pharmacies/{pharmacyId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'pharmacy'];
    }
    
    // Prescriptions and Symptoms - Read only
    match /prescriptions/{prescriptionId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    match /symptoms/{symptomId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

---

### 3. **Không có xử lý lỗi mạng**
**Vấn đề:**
- App crash khi mất mạng
- Không có retry mechanism
- User không biết lỗi gì

**Nên thêm:**
```dart
class NetworkAwareWidget extends StatelessWidget {
  Widget build(BuildContext context) {
    return StreamBuilder<ConnectivityResult>(
      stream: Connectivity().onConnectivityChanged,
      builder: (context, snapshot) {
        if (snapshot.data == ConnectivityResult.none) {
          return OfflineScreen();
        }
        return child;
      },
    );
  }
}
```

---

## ⚠️ VẤN ĐỀ TRUNG BÌNH (Nên sửa)

### 4. **Google Sign In chưa implement**
**File:** `lib/screens/login_screen.dart`

```dart
OutlinedButton(
  onPressed: () {},  // ❌ Chưa làm gì
  child: Row(
    children: [
      Icon(Icons.g_mobiledata),
      Text("Đăng nhập với Google"),
    ],
  ),
),
```

**Giải pháp:**
1. Thêm dependency:
```yaml
dependencies:
  google_sign_in: ^6.1.5
  firebase_auth: ^6.5.1
```

2. Implement:
```dart
Future<UserCredential?> signInWithGoogle() async {
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  
  if (googleUser == null) return null;
  
  final GoogleSignInAuthentication googleAuth = 
      await googleUser.authentication;
  
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth.accessToken,
    idToken: googleAuth.idToken,
  );
  
  return await FirebaseAuth.instance.signInWithCredential(credential);
}
```

---

### 5. **Thông báo (Notifications) chưa có**
**File:** `lib/home/home_screen.dart`

```dart
IconButton(
  onPressed: () {},  // ❌ Không làm gì
  icon: const Icon(Icons.notifications_none_rounded),
),
```

**Nên implement:**
1. Firebase Cloud Messaging
2. Thông báo khi:
   - Đơn hàng thay đổi status
   - Có khuyến mãi
   - Thuốc sắp hết hạn (nếu lưu lịch sử mua)

```dart
// Cơ bản:
class NotificationService {
  static Future<void> initialize() async {
    await FirebaseMessaging.instance.requestPermission();
    
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Show local notification
    });
  }
}
```

---

### 6. **Cart Service không persistent**
**File:** `lib/services/cart_service.dart`

**Vấn đề:**
- Giỏ hàng mất khi tắt app
- Không đồng bộ giữa các thiết bị

**Giải pháp:**
```dart
class CartService {
  Future<void> saveToLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = jsonEncode(
      items.map((e) => e.toMap()).toList()
    );
    await prefs.setString('cart', cartJson);
  }
  
  Future<void> loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString('cart');
    // Parse and load
  }
  
  // Hoặc sync với Firestore:
  Future<void> syncWithFirestore(String userId) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc('current')
        .set({'items': items.map((e) => e.toMap()).toList()});
  }
}
```

---

### 7. **Không có tìm kiếm trong Medicine List**
**Vấn đề:**
- User phải scroll để tìm thuốc
- Không filter theo category

**Đề xuất:**
```dart
class MedicineListScreen extends StatefulWidget {
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar
        TextField(
          onChanged: (query) => setState(() => searchQuery = query),
          decoration: InputDecoration(
            hintText: "Tìm thuốc...",
            prefixIcon: Icon(Icons.search),
          ),
        ),
        
        // Filter chips
        Wrap(
          children: [
            FilterChip(label: Text("Cảm cúm"), onSelected: ...),
            FilterChip(label: Text("Đau đầu"), onSelected: ...),
            FilterChip(label: Text("Tiêu hóa"), onSelected: ...),
          ],
        ),
        
        // Filtered list
        Expanded(
          child: ListView.builder(
            itemBuilder: (context, index) {
              if (!medicine.name.contains(searchQuery)) return SizedBox();
              // ...
            },
          ),
        ),
      ],
    );
  }
}
```

---

## 💡 CẢI TIẾN TRẢI NGHIỆM NGƯỜI DÙNG

### 8. **Thêm Loading States**
Nhiều nơi chưa có loading indicator:
- Checkout screen khi submit
- Medicine list khi load
- Profile update

```dart
// Pattern chung:
class _MyWidgetState extends State<MyWidget> {
  bool loading = false;
  
  Future<void> doSomething() async {
    setState(() => loading = true);
    try {
      // Do work
    } finally {
      setState(() => loading = false);
    }
  }
  
  Widget build(BuildContext context) {
    if (loading) return Center(child: CircularProgressIndicator());
    return ActualContent();
  }
}
```

---

### 9. **Thêm Image cho Medicine**
Hiện tại chỉ có text, nên thêm ảnh thuốc:

```dart
class Medicine {
  String imageUrl;  // Thêm field này
}

// Trong UI:
ListTile(
  leading: CachedNetworkImage(
    imageUrl: medicine.imageUrl,
    placeholder: (context, url) => CircularProgressIndicator(),
    errorWidget: (context, url, error) => Icon(Icons.medication),
  ),
  title: Text(medicine.name),
)
```

**Dependencies:**
```yaml
dependencies:
  cached_network_image: ^3.3.0
```

---

### 10. **Thêm Rating & Review**
User nên có thể đánh giá thuốc/hiệu thuốc:

```dart
class Review {
  String id;
  String userId;
  String userName;
  String itemId;  // medicine or pharmacy
  String itemType;  // 'medicine' or 'pharmacy'
  int rating;  // 1-5
  String comment;
  Timestamp createdAt;
}

// Firestore structure:
reviews/{reviewId}
  ├── userId: "user123"
  ├── itemId: "medicine1"
  ├── itemType: "medicine"
  ├── rating: 5
  ├── comment: "Thuốc hiệu quả"
  └── createdAt: Timestamp
```

---

### 11. **Thêm Favorites/Wishlist**
User nên lưu thuốc yêu thích:

```dart
class FavoriteService {
  Future<void> addFavorite(String userId, String medicineId) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(medicineId)
        .set({'addedAt': Timestamp.now()});
  }
  
  Stream<List<Medicine>> getFavorites(String userId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .asyncMap((snapshot) async {
          // Load medicine details
        });
  }
}
```

---

## 🚀 TÍNH NĂNG NÂNG CAO

### 12. **Prescription Scanner (OCR)**
Quét đơn thuốc bằng camera:

```yaml
dependencies:
  google_ml_kit: ^0.16.0
  image_picker: ^1.1.2
```

```dart
class PrescriptionScanner {
  Future<List<String>> scanPrescription(File image) async {
    final inputImage = InputImage.fromFile(image);
    final textRecognizer = TextRecognizer();
    final RecognizedText recognizedText = 
        await textRecognizer.processImage(inputImage);
    
    // Parse medicine names from text
    List<String> medicines = [];
    for (TextBlock block in recognizedText.blocks) {
      // Smart parsing logic
    }
    
    return medicines;
  }
}
```

---

### 13. **Giao hàng realtime tracking**
Track shipper location:

```yaml
dependencies:
  geolocator: ^10.0.0
  google_maps_flutter: ^2.5.0
```

```dart
class DeliveryTracking extends StatelessWidget {
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('deliveries')
          .doc(orderId)
          .snapshots(),
      builder: (context, snapshot) {
        final location = snapshot.data?.get('currentLocation');
        
        return GoogleMap(
          markers: {
            Marker(
              markerId: MarkerId('shipper'),
              position: LatLng(location.latitude, location.longitude),
            ),
          },
        );
      },
    );
  }
}
```

---

### 14. **Chat với Dược sĩ**
Tư vấn trực tuyến:

```dart
class ChatScreen extends StatelessWidget {
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy('timestamp')
          .snapshots(),
      builder: (context, snapshot) {
        return ListView.builder(
          itemCount: snapshot.data?.docs.length ?? 0,
          itemBuilder: (context, index) {
            final message = snapshot.data!.docs[index];
            return ChatBubble(message: message);
          },
        );
      },
    );
  }
}
```

---

### 15. **Nhắc nhở uống thuốc**
Medicine reminder:

```yaml
dependencies:
  flutter_local_notifications: ^16.0.0
  timezone: ^0.9.0
```

```dart
class MedicineReminder {
  Future<void> scheduleReminder({
    required String medicineName,
    required DateTime time,
    required int frequency,  // times per day
  }) async {
    final flutterLocalNotificationsPlugin = 
        FlutterLocalNotificationsPlugin();
    
    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Nhắc nhở uống thuốc',
      'Đã đến giờ uống $medicineName',
      time.toTimezoneDateTime(),
      const NotificationDetails(...),
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation: ...,
    );
  }
}
```

---

## 📊 ANALYTICS & MONITORING

### 16. **Thêm Firebase Analytics**
```yaml
dependencies:
  firebase_analytics: ^11.0.0
```

```dart
class AnalyticsService {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  
  Future<void> logAddToCart(Medicine medicine) async {
    await analytics.logAddToCart(
      currency: 'VND',
      value: medicine.price.toDouble(),
      items: [
        AnalyticsEventItem(
          itemId: medicine.id,
          itemName: medicine.name,
        ),
      ],
    );
  }
  
  Future<void> logPurchase(Order order) async {
    await analytics.logPurchase(
      currency: 'VND',
      value: order.totalPrice.toDouble(),
      transactionId: order.id,
    );
  }
}
```

---

### 17. **Crashlytics cho crash reporting**
```yaml
dependencies:
  firebase_crashlytics: ^4.0.0
```

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  FlutterError.onError = (errorDetails) {
    FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
  };
  
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };
  
  runApp(MyApp());
}
```

---

## 🔧 CODE QUALITY

### 18. **Thêm Unit Tests**
```dart
// test/services/cart_service_test.dart
void main() {
  group('CartService', () {
    test('should add item to cart', () {
      final cart = CartService.instance;
      final item = CartItem(
        id: '1',
        name: 'Test Medicine',
        price: 10000,
      );
      
      cart.addItem(item);
      
      expect(cart.items.length, 1);
      expect(cart.totalPrice, 10000);
    });
    
    test('should increase quantity if item exists', () {
      final cart = CartService.instance;
      cart.clear();
      
      final item = CartItem(id: '1', name: 'Test', price: 10000);
      cart.addItem(item);
      cart.addItem(item);
      
      expect(cart.items.length, 1);
      expect(cart.items[0].quantity, 2);
    });
  });
}
```

---

### 19. **Refactor với Clean Architecture**
Hiện tại code trộn lẫn UI và Business Logic. Nên tách:

```
lib/
├── core/
│   ├── error/
│   ├── usecase/
│   └── utils/
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── bloc/
│   │       ├── pages/
│   │       └── widgets/
│   ├── medicine/
│   └── order/
```

---

### 20. **State Management với Bloc/Riverpod**
Thay vì dùng setState, nên dùng state management:

```yaml
dependencies:
  flutter_bloc: ^8.1.3
  # hoặc
  riverpod: ^2.4.0
```

```dart
// Example với Bloc:
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartInitial()) {
    on<AddToCart>((event, emit) async {
      emit(CartLoading());
      try {
        // Add item
        emit(CartLoaded(items: items));
      } catch (e) {
        emit(CartError(message: e.toString()));
      }
    });
  }
}
```

---

## 📝 DOCUMENTATION

### 21. **API Documentation**
Tạo file `API.md` mô tả Firestore structure:
```
collections/
  users/
    {userId}/
      - name: string
      - email: string
      - role: 'user' | 'pharmacy' | 'admin'
      ...
```

### 22. **Component Documentation**
Thêm comments cho các widget phức tạp:
```dart
/// Medicine card widget that displays medicine information
/// and handles add-to-cart action.
/// 
/// Parameters:
///   - medicine: The medicine object to display
///   - onAddToCart: Callback when user taps add to cart
class MedicineCard extends StatelessWidget {
  // ...
}
```

---

## 🎯 PRIORITY MATRIX

### 🔴 Khẩn cấp (Fix ngay):
1. Firebase Security Rules
2. Mã hiệu thuốc hardcoded
3. Xử lý lỗi mạng

### 🟡 Quan trọng (Fix sớm):
4. Google Sign In
5. Notifications
6. Cart persistence
7. Loading states

### 🟢 Nâng cao (Có thể làm sau):
8. Rating & Review
9. Favorites
10. Search & Filter
11. Analytics
12. Prescription Scanner
13. Delivery tracking
14. Chat với dược sĩ
15. Medicine reminder

### 🔵 Code Quality (Làm dần):
16. Unit tests
17. Clean Architecture
18. State Management
19. Documentation

---

## 📞 Support

Nếu cần hỗ trợ implement bất kỳ tính năng nào ở trên, hãy yêu cầu cụ thể!

