class AppConfig {
  const AppConfig._();

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://your-api.example.com',
  );

  static const useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: true,
  );

  static const connectTimeoutSeconds = 15;
  static const receiveTimeoutSeconds = 15;
  static const sendTimeoutSeconds = 15;
}
