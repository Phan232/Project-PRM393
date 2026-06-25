class AppConstants {
  // App Info
  static const String appName = "Shop App";
  static const String appVersion = "1.0.0";
  
  // Pharmacy Code
  static const String pharmacyCode = "atphan";
  
  // Firebase Collections
  static const String usersCollection = "users";
  static const String medicinesCollection = "medicines";
  static const String ordersCollection = "orders";
  static const String prescriptionsCollection = "prescriptions";
  static const String symptomsCollection = "symptoms";
  static const String pharmaciesCollection = "pharmacies";
  static const String supplyRequestsCollection = "supplyRequests";
  
  // User Roles
  static const String roleUser = "user";
  static const String rolePharmacy = "pharmacy";
  static const String roleShipper = "shipper";
  static const String roleAdmin = "admin";
  
  // Order Status
  static const String orderStatusPending = "pending";
  static const String orderStatusConfirmed = "confirmed";
  static const String orderStatusPreparing = "preparing";
  static const String orderStatusReady = "ready";
  static const String orderStatusCompleted = "completed";
  static const String orderStatusCancelled = "cancelled";
  
  // Supply Status
  static const String supplyStatusAvailable = "available";
  static const String supplyStatusPending = "pending_transfer";
  static const String supplyStatusTransferred = "transferred";
  
  // Pagination
  static const int pageSize = 20;
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration readTimeout = Duration(seconds: 30);
  
  // Cache Duration
  static const Duration cacheDuration = Duration(minutes: 30);
  
  // URLs
  static const String appStoreUrl = "";
  static const String playStoreUrl = "";
  static const String privacyPolicyUrl = "";
  static const String termsAndConditionsUrl = "";
}

class RoutePaths {
  static const String splash = "/splash";
  static const String login = "/login";
  static const String register = "/register";
  static const String forgotPassword = "/forgot-password";
  
  static const String home = "/home";
  static const String medicineList = "/medicines";
  static const String medicineDetail = "/medicine/:id";
  static const String cart = "/cart";
  static const String checkout = "/checkout";
  static const String orderHistory = "/orders";
  static const String qrCode = "/qr";
  static const String profile = "/profile";
  
  static const String pharmacyMain = "/pharmacy";
  static const String adminMain = "/admin";
}
