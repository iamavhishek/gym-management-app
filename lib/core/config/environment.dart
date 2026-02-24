enum AppEnvironment {
  dev,
  staging,
  prod
  ;

  static AppEnvironment fromString(String? value) {
    return AppEnvironment.values.firstWhere(
      (e) => e.name == value?.toLowerCase(),
      orElse: () => AppEnvironment.dev,
    );
  }

  String get baseUrl {
    switch (this) {
      case AppEnvironment.dev:
        return 'https://gym-api.asraf-ansari.com.np';
      case AppEnvironment.staging:
        return 'https://gym-api.asraf-ansari.com.np';
      case AppEnvironment.prod:
        return 'https://gym-api.asraf-ansari.com.np';
    }
  }
}
