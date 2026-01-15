/// 🌍 Environment Configuration
///
/// Cấu hình môi trường cho ứng dụng (dev, staging, production)

enum Environment { development, staging, production }

class EnvConfig {
  // Current environment
  static Environment currentEnv = Environment.development;

  // API URLs theo môi trường
  static const Map<Environment, String> _apiUrls = {
    Environment.development: 'http://localhost:8080',
    Environment.staging: 'https://staging-api.greenconnect.com',
    Environment.production: 'https://api.greenconnect.com',
  };

  // Feature flags
  static const Map<Environment, Map<String, bool>> _featureFlags = {
    Environment.development: {
      'enableDebugLog': true,
      'enableCrashReporting': false,
      'enableAnalytics': false,
    },
    Environment.staging: {
      'enableDebugLog': true,
      'enableCrashReporting': true,
      'enableAnalytics': false,
    },
    Environment.production: {
      'enableDebugLog': false,
      'enableCrashReporting': true,
      'enableAnalytics': true,
    },
  };

  /// Get API URL for current environment
  static String get apiUrl => _apiUrls[currentEnv]!;

  /// Get feature flag value
  static bool getFeatureFlag(String flag) {
    return _featureFlags[currentEnv]?[flag] ?? false;
  }

  /// Check if is development
  static bool get isDevelopment => currentEnv == Environment.development;

  /// Check if is production
  static bool get isProduction => currentEnv == Environment.production;

  /// Set environment
  static void setEnvironment(Environment env) {
    currentEnv = env;
    print('🌍 Environment set to: $env');
  }
}
