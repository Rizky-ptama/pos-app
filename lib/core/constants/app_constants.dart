/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'POS App';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String appTagline = 'POS sederhana untuk warung & UMKM';

  // Database
  static const String databaseName = 'pos_database.db';
  static const int databaseVersion = 3;

  // SharedPreferences Keys
  static const String keyIsFirstLaunch = 'is_first_launch';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyThemeMode = 'theme_mode';
  static const String keyUserId = 'user_id';
  static const String keyUserGoogleId = 'user_google_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserName = 'user_name';
  static const String keyUserPhoto = 'user_photo';
  static const String keyHasCompletedOnboarding = 'has_completed_onboarding';

  // Theme Mode Values
  static const String themeModeLight = 'light';
  static const String themeModeDark = 'dark';
  static const String themeModeSystem = 'system';

  // Animation Durations
  static const Duration animationDurationFast = Duration(milliseconds: 200);
  static const Duration animationDurationNormal = Duration(milliseconds: 300);
  static const Duration animationDurationSlow = Duration(milliseconds: 500);

  // Padding & Margins
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  // Border Radius
  static const double radiusXS = 4.0;
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusFull = 999.0;

  // Icon Sizes
  static const double iconSizeS = 16.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;

  // Currency
  static const String defaultCurrency = 'IDR';
  static const String currencySymbol = 'Rp';
  static const String currencyLocale = 'id_ID';

  // Date Formats
  static const String dateFormatShort = 'dd/MM/yyyy';
  static const String dateFormatLong = 'dd MMMM yyyy';
  static const String dateFormatWithTime = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // File Sizes
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB

  // Validation
  static const int minPasswordLength = 6;
  static const int maxProductNameLength = 100;
  static const int maxDescriptionLength = 500;
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;

  // Business Types
  static const List<String> businessTypes = [
    'Warung Kelontong',
    'Toko Sembako',
    'Warung Makan',
    'Kedai Kopi',
    'Toko Pakaian',
    'Toko Elektronik',
    'Apotek',
    'Toko Bangunan',
    'Salon & Barbershop',
    'Bengkel',
    'Laundry',
    'Lainnya',
  ];

  // Product Categories
  static const List<String> productCategories = [
    'Makanan',
    'Minuman',
    'Snack',
    'Rokok',
    'Sembako',
    'Bumbu Dapur',
    'Peralatan Rumah',
    'Toiletries',
    'Obat-obatan',
    'ATK',
    'Pulsa & Voucher',
    'Lainnya',
  ];
}

/// Route paths for navigation
class RoutePaths {
  RoutePaths._();

  static const String splash = '/';
  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String products = '/products';
  static const String productDetail = '/products/:id';
  static const String addProduct = '/products/add';
  static const String editProduct = '/products/edit/:id';
  static const String transactions = '/transactions';
  static const String transactionDetail = '/transactions/:id';
  static const String newTransaction = '/transactions/new';
  static const String pos = '/pos';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String receipt = '/receipt/:id';
  static const String reports = '/reports';
  static const String profile = '/profile';
  static const String settings = '/settings';
}

/// Route names for navigation
class RouteNames {
  RouteNames._();

  static const String splash = 'splash';
  static const String login = 'login';
  static const String onboarding = 'onboarding';
  static const String home = 'home';
  static const String products = 'products';
  static const String productDetail = 'product-detail';
  static const String addProduct = 'add-product';
  static const String editProduct = 'edit-product';
  static const String transactions = 'transactions';
  static const String transactionDetail = 'transaction-detail';
  static const String newTransaction = 'new-transaction';
  static const String pos = 'pos';
  static const String cart = 'cart';
  static const String checkout = 'checkout';
  static const String receipt = 'receipt';
  static const String reports = 'reports';
  static const String profile = 'profile';
  static const String settings = 'settings';
}
