import 'package:cloud_firestore/cloud_firestore.dart';

class SeedData {
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static Future<void> seedAll() async {
    await seedCategories();
    await seedSymptoms();
    await seedPharmacies();
    await seedMedicines();
    await seedPrescriptions();
    await seedOrders();

    print("Seed completed");
  }

  // ==========================
  // CATEGORIES
  // ==========================
  static Future<void> seedCategories() async {
    final data = [
      {
        "name": "Thuốc cảm cúm",
        "icon": "cold.png",
      },
      {
        "name": "Thuốc đau đầu",
        "icon": "headache.png",
      },
      {
        "name": "Tiêu hóa",
        "icon": "digestive.png",
      },
      {
        "name": "Vitamin",
        "icon": "vitamin.png",
      },
      {
        "name": "Dị ứng",
        "icon": "allergy.png",
      }
    ];

    for (int i = 0; i < data.length; i++) {
      await db.collection("categories").doc("cat_${i + 1}").set(data[i]);
    }
  }
  // ==========================
// ORDERS
// ==========================
  static Future<void> seedOrders() async {
    final orders = [
      {
        "userId": "demo_user",
        "customerName": "Nguyễn Văn A",
        "phone": "0901234567",
        "address": "123 Nguyễn Huệ",
        "receiveType": "delivery",
        "status": "pending",
        "createdAt": Timestamp.now(),
        "totalPrice": 65000,
        "medicines": [
          {
            "medicineId": "med_1",
            "name": "Paracetamol 500mg",
            "price": 20000,
            "quantity": 2,
            "supplyPharmacyId": "pharmacy_1",
            "supplyPharmacyName": "Long Châu Quận 1",
            "supplyStatus": "available"
          },
          {
            "medicineId": "med_6",
            "name": "Vitamin C 500mg",
            "price": 25000,
            "quantity": 1,
            "supplyPharmacyId": "pharmacy_1",
            "supplyPharmacyName": "Long Châu Quận 1",
            "supplyStatus": "available"
          }
        ]
      },
      {
        "userId": "demo_user",
        "customerName": "Trần Thị B",
        "phone": "0912345678",
        "address": "456 CMT8, Q3",
        "receiveType": "pickup",
        "pickupPharmacyId": "pharmacy_1",
        "pickupPharmacyName": "Long Châu Quận 1",
        "status": "pending",
        "createdAt": Timestamp.now(),
        "totalPrice": 90000,
        "medicines": [
          {
            "medicineId": "med_7",
            "name": "Smecta",
            "price": 45000,
            "quantity": 2,
            "supplyPharmacyId": "pharmacy_4",
            "supplyPharmacyName": "Long Châu Bình Thạnh",
            "supplyStatus": "pending_transfer"
          }
        ]
      },
      {
        "userId": "demo_user",
        "customerName": "Phạm Văn C",
        "phone": "0987654321",
        "address": "Long Châu Quận 1",
        "receiveType": "pickup",
        "pickupPharmacyId": "pharmacy_1",
        "pickupPharmacyName": "Long Châu Quận 1",
        "status": "pending",
        "createdAt": Timestamp.now(),
        "totalPrice": 40000,
        "medicines": [
          {
            "medicineId": "med_1",
            "name": "Paracetamol 500mg",
            "price": 20000,
            "quantity": 2,
            "supplyPharmacyId": "pharmacy_1",
            "supplyPharmacyName": "Long Châu Quận 1",
            "supplyStatus": "available"
          }
        ]
      }
    ];

    for (int i = 0; i < orders.length; i++) {
      await db
          .collection("orders")
          .doc("order_${i + 1}")
          .set(orders[i]);
    }
  }

  // ==========================
  // SYMPTOMS
  // ==========================
  static Future<void> seedSymptoms() async {
    final symptoms = [
      "Cảm cúm",
      "Ho",
      "Sốt",
      "Đau đầu",
      "Đau họng",
      "Đau bụng",
      "Viêm họng",
      "Dị ứng",
      "Mệt mỏi",
      "Sổ mũi",
      "Viêm da",
      "Tiêu chảy",
      "Đau mắt",
      "Mất ngủ",
      "Đau lưng",
      "Đau khớp",
      "Viêm xoang",
      "Khó tiêu",
      "Táo bón",
      "Buồn nôn",
      "Say xe",
      "Cao huyết áp",
      "Tiểu đường",
      "Nhiệt miệng",
      "Viêm lợi",
      "Đau răng",
      "Viêm tai",
      "Chóng mặt",
      "Căng thẳng",
      "Thiếu vitamin"
    ];

    for (int i = 0; i < symptoms.length; i++) {
      await db.collection("symptoms").doc("sym_${i + 1}").set({
        "name": symptoms[i],
      });
    }
  }

  // ==========================
  // PHARMACIES
  // ==========================
  static Future<void> seedPharmacies() async {
    final pharmacies = [
      {
        "name": "Long Châu Quận 1",
        "address": "123 Nguyễn Huệ, Q1",
        "phone": "18006928",
        "openTime": "07:00",
        "closeTime": "22:00",
        "lat": 10.7769,
        "lng": 106.7009,
      },
      {
        "name": "Long Châu Quận 3",
        "address": "456 CMT8, Q3",
        "phone": "18006928",
        "openTime": "07:00",
        "closeTime": "22:00",
        "lat": 10.7828,
        "lng": 106.6878,
      },
      {
        "name": "Long Châu Phú Nhuận",
        "address": "789 Phan Đăng Lưu",
        "phone": "18006928",
        "openTime": "07:00",
        "closeTime": "22:00",
        "lat": 10.8010,
        "lng": 106.6801,
      },
      {
        "name": "Long Châu Bình Thạnh",
        "address": "12 Điện Biên Phủ",
        "phone": "18006928",
        "openTime": "07:00",
        "closeTime": "22:00",
        "lat": 10.7980,
        "lng": 106.7100,
      },
      {
        "name": "Long Châu Gò Vấp",
        "address": "33 Quang Trung",
        "phone": "18006928",
        "openTime": "07:00",
        "closeTime": "22:00",
        "lat": 10.8382,
        "lng": 106.6655,
      },
      {
        "name": "Long Châu Thủ Đức",
        "address": "55 Võ Văn Ngân",
        "phone": "18006928",
        "openTime": "07:00",
        "closeTime": "22:00",
        "lat": 10.8490,
        "lng": 106.7710,
      },
      {
        "name": "Long Châu Tân Bình",
        "address": "88 Trường Chinh",
        "phone": "18006928",
        "openTime": "07:00",
        "closeTime": "22:00",
        "lat": 10.8035,
        "lng": 106.6528,
      },
      {
        "name": "Long Châu Quận 7",
        "address": "100 Nguyễn Thị Thập",
        "phone": "18006928",
        "openTime": "07:00",
        "closeTime": "22:00",
        "lat": 10.7315,
        "lng": 106.7078,
      }
    ];

    for (int i = 0; i < pharmacies.length; i++) {
      await db
          .collection("pharmacies")
          .doc("pharmacy_${i + 1}")
          .set(pharmacies[i]);
    }
  }

  // ==========================
  // MEDICINES
  // ==========================
  static Future<void> seedMedicines() async {
    final medicines = [
      {
        "name": "Paracetamol 500mg",
        "categoryId": "cat_1",
        "price": 20000,
        "stock": 200,
        "description": "Giảm đau, hạ sốt",
        "symptoms": ["Cảm cúm", "Sốt", "Đau đầu"],
        "pharmacies": ["pharmacy_1", "pharmacy_2", "pharmacy_3"]
      },
      {
        "name": "Decolgen",
        "categoryId": "cat_1",
        "price": 30000,
        "stock": 150,
        "description": "Điều trị cảm cúm",
        "symptoms": ["Cảm cúm", "Sổ mũi"],
        "pharmacies": ["pharmacy_2", "pharmacy_6"]
      },
      {
        "name": "Efferalgan",
        "categoryId": "cat_1",
        "price": 25000,
        "stock": 100,
        "description": "Giảm sốt",
        "symptoms": ["Sốt", "Đau đầu"],
        "pharmacies": ["pharmacy_1", "pharmacy_4"]
      },
      {
        "name": "Strepsils",
        "categoryId": "cat_1",
        "price": 35000,
        "stock": 120,
        "description": "Giảm đau họng",
        "symptoms": ["Đau họng", "Viêm họng"],
        "pharmacies": ["pharmacy_1", "pharmacy_7"]
      },
      {
        "name": "Loratadin 10mg",
        "categoryId": "cat_5",
        "price": 25000,
        "stock": 150,
        "description": "Thuốc dị ứng",
        "symptoms": ["Dị ứng"],
        "pharmacies": ["pharmacy_1", "pharmacy_5"]
      },
      {
        "name": "Vitamin C 500mg",
        "categoryId": "cat_4",
        "price": 20000,
        "stock": 300,
        "description": "Tăng sức đề kháng",
        "symptoms": ["Mệt mỏi", "Thiếu vitamin"],
        "pharmacies": [
          "pharmacy_1",
          "pharmacy_2",
          "pharmacy_3",
          "pharmacy_4"
        ]
      },
      {
        "name": "Smecta",
        "categoryId": "cat_3",
        "price": 45000,
        "stock": 100,
        "description": "Điều trị tiêu chảy",
        "symptoms": ["Tiêu chảy", "Đau bụng"],
        "pharmacies": ["pharmacy_4", "pharmacy_8"]
      },
      {
        "name": "Enterogermina",
        "categoryId": "cat_3",
        "price": 65000,
        "stock": 120,
        "description": "Men vi sinh",
        "symptoms": ["Tiêu chảy", "Khó tiêu"],
        "pharmacies": ["pharmacy_2", "pharmacy_5"]
      },
      {
        "name": "Salonpas",
        "categoryId": "cat_2",
        "price": 30000,
        "stock": 80,
        "description": "Giảm đau cơ",
        "symptoms": ["Đau lưng", "Đau khớp"],
        "pharmacies": ["pharmacy_3", "pharmacy_6"]
      },
      {
        "name": "Voltaren",
        "categoryId": "cat_2",
        "price": 95000,
        "stock": 60,
        "description": "Giảm đau khớp",
        "symptoms": ["Đau khớp", "Đau lưng"],
        "pharmacies": ["pharmacy_5", "pharmacy_7"]
      },
      {
        "name": "Telfast",
        "categoryId": "cat_5",
        "price": 75000,
        "stock": 100,
        "description": "Thuốc chống dị ứng",
        "symptoms": ["Dị ứng", "Viêm da"],
        "pharmacies": ["pharmacy_2", "pharmacy_8"]
      },
      {
        "name": "Clorpheniramin",
        "categoryId": "cat_5",
        "price": 18000,
        "stock": 250,
        "description": "Điều trị dị ứng",
        "symptoms": ["Dị ứng", "Sổ mũi"],
        "pharmacies": ["pharmacy_1", "pharmacy_4"]
      },
      {
        "name": "Bepanthen",
        "categoryId": "cat_5",
        "price": 85000,
        "stock": 70,
        "description": "Kem điều trị viêm da",
        "symptoms": ["Viêm da"],
        "pharmacies": ["pharmacy_6", "pharmacy_8"]
      },
      {
        "name": "Refresh Tears",
        "categoryId": "cat_4",
        "price": 55000,
        "stock": 90,
        "description": "Thuốc nhỏ mắt",
        "symptoms": ["Đau mắt"],
        "pharmacies": ["pharmacy_1", "pharmacy_3"]
      },
      {
        "name": "Rohto Vita",
        "categoryId": "cat_4",
        "price": 45000,
        "stock": 110,
        "description": "Nhỏ mắt giảm mỏi",
        "symptoms": ["Đau mắt"],
        "pharmacies": ["pharmacy_2", "pharmacy_5"]
      },
      {
        "name": "Melatonin",
        "categoryId": "cat_4",
        "price": 180000,
        "stock": 40,
        "description": "Hỗ trợ ngủ ngon",
        "symptoms": ["Mất ngủ"],
        "pharmacies": ["pharmacy_4", "pharmacy_8"]
      },
      {
        "name": "Panadol Extra",
        "categoryId": "cat_2",
        "price": 35000,
        "stock": 200,
        "description": "Giảm đau đầu",
        "symptoms": ["Đau đầu"],
        "pharmacies": ["pharmacy_1", "pharmacy_6"]
      },
      {
        "name": "Berocca",
        "categoryId": "cat_4",
        "price": 160000,
        "stock": 70,
        "description": "Vitamin tổng hợp",
        "symptoms": ["Mệt mỏi", "Thiếu vitamin"],
        "pharmacies": ["pharmacy_3", "pharmacy_7"]
      },
      {
        "name": "Motilium",
        "categoryId": "cat_3",
        "price": 85000,
        "stock": 60,
        "description": "Điều trị buồn nôn",
        "symptoms": ["Buồn nôn", "Say xe"],
        "pharmacies": ["pharmacy_5", "pharmacy_8"]
      },
      {
        "name": "Dramina",
        "categoryId": "cat_3",
        "price": 45000,
        "stock": 80,
        "description": "Chống say xe",
        "symptoms": ["Say xe", "Chóng mặt"],
        "pharmacies": ["pharmacy_2", "pharmacy_7"]
      }
    ];

    for (int i = 0; i < medicines.length; i++) {
      await db.collection("medicines").doc("med_${i + 1}").set(medicines[i]);
    }
  }

  // ==========================
  // PRESCRIPTIONS
  // ==========================
  static Future<void> seedPrescriptions() async {
    final prescriptions = [
      {
        "name": "Điều trị cảm cúm",
        "symptoms": ["Cảm cúm"],
        "medicineIds": ["med_1", "med_2", "med_6"]
      },
      {
        "name": "Điều trị sốt",
        "symptoms": ["Sốt"],
        "medicineIds": ["med_1", "med_3"]
      },
      {
        "name": "Điều trị đau họng",
        "symptoms": ["Đau họng", "Viêm họng"],
        "medicineIds": ["med_4", "med_6"]
      },
      {
        "name": "Điều trị dị ứng",
        "symptoms": ["Dị ứng"],
        "medicineIds": ["med_5", "med_11"]
      },
      {
        "name": "Điều trị tiêu chảy",
        "symptoms": ["Tiêu chảy"],
        "medicineIds": ["med_7", "med_8"]
      },
      {
        "name": "Điều trị đau mắt",
        "symptoms": ["Đau mắt"],
        "medicineIds": ["med_14", "med_15"]
      },
      {
        "name": "Điều trị mất ngủ",
        "symptoms": ["Mất ngủ"],
        "medicineIds": ["med_16"]
      },
      {
        "name": "Điều trị đau lưng",
        "symptoms": ["Đau lưng"],
        "medicineIds": ["med_9", "med_10"]
      },
      {
        "name": "Điều trị say xe",
        "symptoms": ["Say xe"],
        "medicineIds": ["med_19", "med_20"]
      }
    ];

    for (int i = 0; i < prescriptions.length; i++) {
      await db
          .collection("prescriptions")
          .doc("pre_${i + 1}")
          .set(prescriptions[i]);
    }
  }

}