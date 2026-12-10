class AppConstants {
  AppConstants._();

  static const String baseUrl = '';
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);

  static const String tokenKey = 'auth_token';
  static const String userIdKey = '';

  static const String loginRoute = '/login';
  static const String logoutRoute = '/logout';
  static const String productsRoute = '/products';
  static const String profileRoute = '/profile';
}

class ApiConstants {
  ApiConstants._();

  static const String baseUrl =
      'https://10.0.2.2:7121'; //'https://api.yecontinuity.com';;
  static const String products = '/api/products';
  static const String createProduct = '/api/Products';
  static const String categories = '/api/Categories';
  static const String locations = '/api/Locations';
  static const String chats = '/api/chats';
  static const String chatHub = '/chathub';
  static const String usersMe = '/api/users/me';

  static String chatMessages(String chatId) => '/api/chats/$chatId/messages';
  static String chatRead(String chatId) => '/api/chats/$chatId/read';
  static String chatMessageRead(String messageId, String chatId) =>
      '/api/chats/$messageId/messageread/$chatId';

  static const String login = '/auth/login';

  static const Map<String, dynamic> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
