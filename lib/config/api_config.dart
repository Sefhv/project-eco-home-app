class ApiConfig {
  // Para Windows/Web/Desktop usa localhost
  static const String baseUrl = 'http://localhost:3000';
  static const String chatUrl = 'http://localhost:3001';

  // Para emulador Android descomentar estas y comentar las de arriba:
  // static const String baseUrl = 'http://10.0.2.2:3000';
  // static const String chatUrl = 'http://10.0.2.2:3001';

  static const String loginEndpoint = '/api/v1/auth/login';
  static const String signupEndpoint = '/api/v1/auth/signup';
  static const String productsEndpoint = '/api/v1/products';
  static const String statsEndpoint = '/api/v1/auth/me/stats';
}
