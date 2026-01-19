class ServerConfig {
  // Base URL
  static const String baseUrl = "http://192.168.2.4:8001";

  // API Base
  static const String apiUrl = "$baseUrl/api";

  // Storage Base
  static const String storageUrl = "$baseUrl/storage";

  // Endpoints
  static const String getOccasions = "$apiUrl/seed/get/occasions";
  static const String getProductsByOccasion =
      "$apiUrl/get/products-by-occasion";

  // Create Order & User
  static const String createUser = "$apiUrl/create/user";
  static const String createOrder = "$apiUrl/create/order";
  static const String createGiftCard = "$apiUrl/create/gift-card";
  static const String getOrderStatus =
      "$apiUrl/order/status"; // Will append /id
}
