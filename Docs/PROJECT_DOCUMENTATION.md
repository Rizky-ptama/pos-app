# POS App - Project Documentation

## Overview

Aplikasi Point of Sale (POS) mobile yang dibangun dengan Flutter, menggunakan arsitektur Clean Architecture + Feature-based untuk memastikan scalability dan maintainability.

---

## Tech Stack

| Technology | Version | Purpose |
|------------|---------|---------|
| Flutter | Latest Stable | Mobile Framework |
| Riverpod | ^2.4.9 | State Management |
| go_router | ^13.0.1 | Navigation |
| sqflite | ^2.3.0 | Local Database |
| shared_preferences | ^2.2.2 | Key-Value Storage |
| google_sign_in | ^6.2.1 | Authentication |
| intl | ^0.19.0 | Internationalization |
| uuid | ^4.2.2 | Unique ID Generator |
| image_picker | ^1.0.7 | Image Selection |

---

## Architecture

### Clean Architecture + Feature-based

```
┌─────────────────────────────────────────────────────────────┐
│                      PRESENTATION                           │
│  (Pages, Widgets, Controllers, Providers)                   │
├─────────────────────────────────────────────────────────────┤
│                        DOMAIN                               │
│  (Entities, Use Cases, Repository Interfaces)               │
├─────────────────────────────────────────────────────────────┤
│                         DATA                                │
│  (Models, Repositories Implementation, Data Sources)        │
└─────────────────────────────────────────────────────────────┘
```

### Folder Structure

```
lib/
├── app/                              # Application layer
│   ├── app.dart                      # Main MaterialApp widget
│   └── router/
│       └── app_router.dart           # Navigation with auth guards
│
├── core/                             # Shared/Core functionality
│   ├── constants/
│   │   └── app_constants.dart        # App-wide constants
│   ├── database/
│   │   └── database_service.dart     # SQLite service (v3)
│   ├── providers/
│   │   ├── database_provider.dart    # Database providers
│   │   └── theme_provider.dart       # Theme state management
│   ├── theme/
│   │   ├── app_theme.dart            # Light/Dark themes
│   │   ├── color_system.dart         # Color palette
│   │   └── typography.dart           # Text styles
│   ├── utils/
│   │   └── extensions.dart           # Dart extensions
│   └── widgets/
│       └── app_widgets.dart          # Reusable widgets
│
├── data/                             # Data layer
│   ├── datasources/
│   │   ├── user_local_datasource.dart
│   │   ├── product_local_datasource.dart
│   │   └── transaction_local_datasource.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── product_model.dart
│   │   ├── transaction_model.dart
│   │   └── transaction_item_model.dart
│   └── repositories/
│       ├── user_repository_impl.dart
│       ├── product_repository_impl.dart
│       └── transaction_repository_impl.dart
│
├── domain/                           # Domain layer
│   ├── entities/
│   │   ├── user_entity.dart
│   │   ├── product_entity.dart
│   │   ├── transaction_entity.dart
│   │   └── transaction_item_entity.dart
│   ├── repositories/
│   │   ├── user_repository.dart
│   │   ├── product_repository.dart
│   │   └── transaction_repository.dart
│   └── usecases/
│       ├── product/                  # Product use cases
│       │   ├── add_product.dart
│       │   ├── update_product.dart
│       │   ├── delete_product.dart
│       │   ├── get_products.dart
│       │   └── search_products.dart
│       └── transaction/              # Transaction use cases
│           ├── create_transaction.dart
│           ├── get_transactions.dart
│           └── get_transaction_detail.dart
│
├── features/                         # Feature modules
│   ├── auth/
│   │   ├── data/
│   │   │   └── google_signin_service.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── login_page.dart
│   │       └── providers/
│   │           ├── auth_controller.dart
│   │           └── auth_state.dart
│   ├── home/
│   │   └── presentation/pages/
│   │       └── home_page.dart
│   ├── onboarding/
│   │   └── presentation/pages/
│   │       └── onboarding_page.dart
│   ├── products/
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── products_page.dart
│   │       │   ├── add_product_page.dart
│   │       │   └── edit_product_page.dart
│   │       ├── providers/
│   │       │   ├── product_provider.dart
│   │       │   └── product_state.dart
│   │       └── widgets/
│   │           ├── product_card.dart
│   │           ├── product_empty_state.dart
│   │           └── product_search_bar.dart
│   ├── profile/
│   │   └── presentation/pages/
│   │       └── profile_page.dart
│   ├── reports/
│   │   └── presentation/pages/
│   │       └── reports_page.dart
│   └── transactions/
│       └── presentation/
│           ├── pages/
│           │   ├── transactions_page.dart
│           │   ├── product_selection_page.dart
│           │   ├── cart_page.dart
│           │   ├── checkout_page.dart
│           │   └── receipt_page.dart
│           ├── providers/
│           │   ├── cart_state.dart
│           │   ├── cart_provider.dart
│           │   └── transaction_provider.dart
│           └── widgets/
│               ├── cart_item_card.dart
│               └── product_selection_card.dart
│
└── main.dart                         # Entry point
```

---

## Completed Tasks

### Phase 1: Foundation

#### 1. Project Setup
- [x] pubspec.yaml dengan semua dependencies
- [x] analysis_options.yaml untuk linting
- [x] Struktur folder Clean Architecture

#### 2. Theme System
- [x] Light & Dark theme support
- [x] Color system dengan palette lengkap
- [x] Typography dengan Material Design 3
- [x] Theme dapat mengikuti system preference

#### 3. Navigation
- [x] go_router configuration
- [x] Route paths: `/login`, `/onboarding`, `/home`, `/products`, `/transactions`, `/reports`, `/profile`
- [x] POS routes: `/pos`, `/cart`, `/checkout`, `/receipt/:id`
- [x] Shell route dengan bottom navigation
- [x] Auth redirect logic

#### 4. Database (SQLite)
- [x] Database service dengan singleton pattern
- [x] Version management untuk migrations
- [x] Tabel: products, categories, transactions, transaction_items, users, settings
- [x] Indexes untuk optimasi query

#### 5. State Management (Riverpod)
- [x] Theme provider dengan persistence
- [x] Auth provider dengan dummy sign-in
- [x] Database provider

#### 6. Placeholder Screens
- [x] LoginPage - dengan Google Sign-In button
- [x] OnboardingPage - dengan page view
- [x] HomePage - dengan dashboard overview
- [x] ProductsPage - empty state
- [x] TransactionsPage - empty state
- [x] ReportsPage - summary cards
- [x] ProfilePage - settings & sign out

#### 7. Utilities
- [x] Extensions (String, Number, DateTime, Context, List)
- [x] Reusable widgets (Loading, Empty State, Error State)

---

### Phase 2: Authentication & Onboarding

#### 1. User Entity & Model
- [x] `UserEntity` dengan field onboarding (domain layer)
- [x] `UserModel` dengan serialization methods (data layer)
- [x] `hasCompletedOnboarding` getter untuk validasi

#### 2. Database Schema Update
- [x] Users table dengan extended fields
- [x] Migration dari v1 ke v2
- [x] Fields: store_name, business_type, phone, address, logo_path

#### 3. User Repository
- [x] `UserRepository` interface (domain)
- [x] `UserRepositoryImpl` implementation (data)
- [x] `UserLocalDatasource` untuk SQLite operations

#### 4. Google Sign-In Service
- [x] `GoogleSignInService` wrapper
- [x] `GoogleSignInResult` dengan success/failure states
- [x] Proper error handling

#### 5. Auth Controller & State
- [x] `AuthState` dengan 3 status utama:
  - `unauthenticated` - belum login
  - `authenticatedNoProfile` - login tapi belum onboarding
  - `authenticatedCompleted` - login dan sudah onboarding
- [x] `AuthController` StateNotifier
- [x] Providers: `authControllerProvider`, `currentUserProvider`, `isAuthenticatedProvider`, `needsOnboardingProvider`

#### 6. Routing dengan Auth Guard
- [x] Redirect logic berdasarkan auth state
- [x] Auto-redirect ke login jika unauthenticated
- [x] Auto-redirect ke onboarding jika belum lengkap
- [x] Auto-redirect ke home jika sudah complete

#### 7. Login Page UI
- [x] Modern UI dengan logo dan tagline
- [x] Google Sign-In button yang functional
- [x] Loading state dan error handling

#### 8. Onboarding Page
- [x] Complete seller form dengan validasi
- [x] Fields: Nama Toko, Jenis Usaha (dropdown), No. HP, Alamat
- [x] Form validation
- [x] Save ke SQLite dan update auth state

#### 9. Profile Page Update
- [x] Tampilkan informasi toko jika sudah onboarding
- [x] Logout functionality dengan konfirmasi
- [x] Theme switcher

#### 10. Home Page Update
- [x] Welcome message dengan nama toko
- [x] Quick stats cards
- [x] Quick action buttons

---

### Phase 3: Product Management

#### 1. Product Entity & Model
- [x] `ProductEntity` dengan field lengkap (domain layer)
- [x] `ProductModel` dengan serialization methods (data layer)
- [x] Helper methods: `formattedPrice`, `isLowStock`, `isOutOfStock`

#### 2. Product Repository
- [x] `ProductRepository` interface (domain)
- [x] `ProductRepositoryImpl` implementation (data)
- [x] `ProductLocalDatasource` untuk SQLite operations

#### 3. Product UseCases
- [x] `AddProduct` - tambah produk baru
- [x] `UpdateProduct` - update produk existing
- [x] `DeleteProduct` - hapus produk
- [x] `GetProducts` - ambil semua produk
- [x] `SearchProducts` - cari produk by name

#### 4. Product State Management
- [x] `ProductListState` - state untuk list produk
- [x] `ProductOperationState` - state untuk operasi CRUD
- [x] `ProductListController` - controller list dengan search
- [x] `ProductOperationController` - controller CRUD operations

#### 5. Product Providers (Riverpod)
- [x] `productListProvider` - reactive product list
- [x] `productOperationProvider` - CRUD operations
- [x] `productByIdProvider` - get single product
- [x] `productCountProvider` - total product count
- [x] `lowStockProductsProvider` - low stock alerts

#### 6. Product UI Pages
- [x] `ProductsPage` - list produk dengan search & empty state
- [x] `AddProductPage` - form tambah produk dengan validasi
- [x] `EditProductPage` - form edit & delete produk

#### 7. Product Widgets
- [x] `ProductCard` - compact card untuk list
- [x] `ProductEmptyState` - tampilan kosong
- [x] `ProductSearchBar` - search input realtime

#### 8. Router Update
- [x] Route `/products/add` - halaman tambah produk
- [x] Route `/products/edit/:id` - halaman edit produk
- [x] Slide transition animation

#### 9. Home Page Integration
- [x] Product count dari database
- [x] Low stock count dari database
- [x] Quick action ke tambah produk

---

### Phase 4: Transaction/POS

#### 1. Transaction Entity & Model
- [x] `TransactionEntity` dengan field lengkap (domain layer)
- [x] `TransactionModel` dengan serialization methods (data layer)
- [x] `TransactionItemEntity` untuk item dalam transaksi
- [x] `TransactionItemModel` untuk serialization item
- [x] `PaymentMethod` enum (cash, transfer, qris, other)
- [x] `PaymentStatus` enum (completed, pending, cancelled)

#### 2. Transaction Repository
- [x] `TransactionRepository` interface (domain)
- [x] `TransactionRepositoryImpl` implementation (data)
- [x] `TransactionLocalDatasource` untuk SQLite operations
- [x] Atomic transaction dengan stock update

#### 3. Transaction UseCases
- [x] `CreateTransaction` - buat transaksi baru
- [x] `GetTransactions` - ambil semua transaksi
- [x] `GetTransactionDetail` - detail transaksi

#### 4. Cart State Management
- [x] `CartItem` - item dalam keranjang
- [x] `CartState` - state keranjang
- [x] `CartController` - StateNotifier untuk cart
- [x] Stock validation saat add item
- [x] Quantity increase/decrease/set

#### 5. Transaction Providers
- [x] `cartProvider` - reactive cart state
- [x] `checkoutProvider` - checkout operations
- [x] `transactionListProvider` - transaction list
- [x] `todaySalesTotalProvider` - total penjualan hari ini
- [x] `todayTransactionCountProvider` - jumlah transaksi hari ini
- [x] `transactionByIdProvider` - get single transaction

#### 6. Transaction UI Pages
- [x] `ProductSelectionPage` - pilih produk untuk POS
- [x] `CartPage` - keranjang dengan qty stepper
- [x] `CheckoutPage` - pilih metode pembayaran
- [x] `ReceiptPage` - struk digital

#### 7. Transaction Widgets
- [x] `ProductSelectionCard` - card produk dengan add to cart
- [x] `CartItemCard` - item keranjang dengan qty stepper

#### 8. Router Update
- [x] Route `/pos` - halaman pilih produk
- [x] Route `/cart` - halaman keranjang
- [x] Route `/checkout` - halaman checkout
- [x] Route `/receipt/:id` - halaman struk

#### 9. Home Page Integration
- [x] Transaction count dari database
- [x] Today's sales total dari database
- [x] Quick action ke transaksi baru (POS)

---

### Phase 5: Reports

#### 1. Report Entity
- [x] `SalesSummaryEntity` - ringkasan penjualan
- [x] `BestSellingProductEntity` - produk terlaris
- [x] `DateRange` - rentang tanggal filter
- [x] `DateRangeFilter` enum (today, thisWeek, thisMonth, custom)

#### 2. Report Repository
- [x] `ReportRepository` interface (domain)
- [x] `ReportRepositoryImpl` implementation (data)
- [x] `ReportLocalDatasource` untuk SQLite queries

#### 3. Report UseCases
- [x] `GetSalesSummary` - ambil ringkasan penjualan
- [x] `GetBestSellingProducts` - ambil produk terlaris
- [x] `GetTransactionHistory` - ambil riwayat transaksi

#### 4. Report Providers
- [x] `reportControllerProvider` - state management
- [x] `salesSummaryProvider` - ringkasan penjualan
- [x] `transactionHistoryProvider` - riwayat transaksi
- [x] `bestSellingProductsProvider` - produk terlaris
- [x] `dateRangeFilterProvider` - filter tanggal
- [x] `transactionDetailProvider` - detail transaksi

#### 5. Report UI Pages
- [x] `ReportsPage` - dashboard laporan lengkap
- [x] `TransactionDetailPage` - detail transaksi

#### 6. Report Widgets
- [x] `SummaryCard` - card ringkasan
- [x] `SummaryCardCompact` - card ringkasan compact
- [x] `TransactionHistoryCard` - card riwayat transaksi
- [x] `BestSellingCard` - card produk terlaris
- [x] `DateFilterChips` - filter tanggal chips

#### 7. Report Features
- [x] Total penjualan by date range
- [x] Jumlah transaksi by date range
- [x] Rata-rata transaksi
- [x] Produk terlaris (top 5)
- [x] Riwayat transaksi dengan detail
- [x] Filter: Hari ini, Minggu ini, Bulan ini, Custom
- [x] Custom date range picker

#### 8. Router Update
- [x] Route `/transactions/:id` - halaman detail transaksi

---

## MVP COMPLETE

Aplikasi POS sederhana sudah lengkap dengan fitur:
- **Auth**: Google Sign-In dengan onboarding toko
- **Product Management**: CRUD produk dengan gambar
- **Transaction/POS**: Keranjang, checkout, struk digital
- **Reports**: Ringkasan penjualan, produk terlaris, riwayat transaksi

---

## Future Enhancements (Optional)

### Phase 6: Additional Features
- [ ] Thermal printer integration
- [ ] Backup & restore
- [ ] Multi-currency support
- [ ] Tax configuration
- [ ] Staff management
- [ ] Offline-first sync

---

## How to Run

### Prerequisites
- Flutter SDK (latest stable)
- Android Studio / VS Code
- Android Emulator or Physical Device

### Setup
```bash
# Clone repository
git clone <repository-url>
cd POS

# Install dependencies
flutter pub get

# Run app
flutter run
```

### Build
```bash
# Build APK
flutter build apk

# Build App Bundle
flutter build appbundle
```

---

## Database Schema

### Users Table (v3)
| Column | Type | Description |
|--------|------|-------------|
| id | TEXT | Primary Key (UUID) |
| google_id | TEXT | Google Account ID (UNIQUE) |
| name | TEXT | User name from Google |
| email | TEXT | Email (UNIQUE) |
| photo_url | TEXT | Profile photo URL |
| store_name | TEXT | Nama toko (onboarding) |
| business_type | TEXT | Jenis usaha (onboarding) |
| phone | TEXT | Nomor HP (onboarding) |
| address | TEXT | Alamat toko (onboarding) |
| logo_path | TEXT | Path logo toko |
| created_at | TEXT | ISO date string |
| updated_at | TEXT | ISO date string |

### Products Table
| Column | Type | Description |
|--------|------|-------------|
| id | TEXT | Primary Key (UUID) |
| name | TEXT | Product name |
| description | TEXT | Product description |
| sku | TEXT | Stock Keeping Unit |
| barcode | TEXT | Barcode number |
| price | REAL | Selling price |
| cost_price | REAL | Cost/purchase price |
| stock | INTEGER | Current stock |
| min_stock | INTEGER | Minimum stock alert |
| category_id | TEXT | Foreign key to categories |
| image_path | TEXT | Local image path |
| is_active | INTEGER | Active status (1/0) |
| created_at | TEXT | ISO date string |
| updated_at | TEXT | ISO date string |

### Transactions Table
| Column | Type | Description |
|--------|------|-------------|
| id | TEXT | Primary Key (UUID) |
| transaction_number | TEXT | Unique transaction code |
| transaction_date | TEXT | ISO date string |
| subtotal | REAL | Before discount/tax |
| discount_amount | REAL | Total discount |
| tax_amount | REAL | Total tax |
| total_amount | REAL | Final amount |
| payment_method | TEXT | cash/card/etc |
| payment_status | TEXT | completed/pending |
| customer_name | TEXT | Optional customer info |
| notes | TEXT | Additional notes |
| created_at | TEXT | ISO date string |

---

## Authentication Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│                        App Start                                     │
│                            │                                         │
│                            ▼                                         │
│              ┌─────────────────────────┐                            │
│              │ Check SharedPreferences │                            │
│              │   (saved Google ID)     │                            │
│              └─────────────────────────┘                            │
│                     │           │                                    │
│              Has ID │           │ No ID                             │
│                     ▼           ▼                                    │
│    ┌─────────────────────┐   ┌─────────────────────┐               │
│    │ Load user from DB   │   │ AuthStatus:         │               │
│    └─────────────────────┘   │ unauthenticated     │               │
│              │               └─────────────────────┘               │
│              ▼                          │                           │
│    ┌─────────────────────┐              ▼                           │
│    │ Check onboarding    │   ┌─────────────────────┐               │
│    │ completed?          │   │ Redirect to         │               │
│    └─────────────────────┘   │ /login              │               │
│         │          │         └─────────────────────┘               │
│    Yes  │          │ No                                             │
│         ▼          ▼                                                │
│ ┌──────────────┐ ┌──────────────────┐                              │
│ │authenticatedC│ │authenticatedNo   │                              │
│ │ompleted     │ │Profile           │                              │
│ └──────────────┘ └──────────────────┘                              │
│         │                  │                                        │
│         ▼                  ▼                                        │
│ ┌──────────────┐ ┌──────────────────┐                              │
│ │ /home        │ │ /onboarding      │                              │
│ └──────────────┘ └──────────────────┘                              │
└─────────────────────────────────────────────────────────────────────┘
```

---

## State Management Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                        ProviderScope                                 │
│  ┌───────────────────────────────────────────────────────────────┐ │
│  │               sharedPreferencesProvider                        │ │
│  │         (overridden dengan instance di main.dart)              │ │
│  └───────────────────────────────────────────────────────────────┘ │
│                              │                                       │
│           ┌──────────────────┼──────────────────┐                   │
│           │                  │                  │                   │
│           ▼                  ▼                  ▼                   │
│  ┌─────────────────┐ ┌─────────────────┐ ┌─────────────────┐       │
│  │themeModeProvider│ │databaseService  │ │authController   │       │
│  │ (StateNotifier) │ │  Provider       │ │   Provider      │       │
│  └─────────────────┘ └─────────────────┘ └─────────────────┘       │
│           │                  │                  │                   │
│           ▼                  │                  ▼                   │
│  ┌─────────────────┐         │         ┌─────────────────┐         │
│  │  themeProvider  │         │         │ currentUser     │         │
│  │   (ThemeMode)   │         │         │   Provider      │         │
│  └─────────────────┘         │         └─────────────────┘         │
│                              │                  │                   │
│                              │                  ▼                   │
│                              │         ┌─────────────────┐         │
│                              │         │isAuthenticated  │         │
│                              │         │   Provider      │         │
│                              │         └─────────────────┘         │
│                              │                  │                   │
│                              │                  ▼                   │
│                              │         ┌─────────────────┐         │
│                              │         │needsOnboarding  │         │
│                              │         │   Provider      │         │
│                              │         └─────────────────┘         │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Onboarding Form Fields

| Field | Type | Validation | Required |
|-------|------|------------|----------|
| Nama Toko | TextField | Min 2 chars | Yes |
| Jenis Usaha | Dropdown | Must select | Yes |
| No. HP | TextField | 10-15 digits | Yes |
| Alamat | TextField (multiline) | Min 10 chars | Yes |

### Business Types (Jenis Usaha)
- Toko Kelontong
- Warung Makan
- Kafe/Coffee Shop
- Toko Pakaian
- Toko Elektronik
- Apotek
- Toko Bangunan
- Minimarket
- Lainnya

---

## Product Form Fields

| Field | Type | Validation | Required |
|-------|------|------------|----------|
| Nama Produk | TextField | Min 2 chars | Yes |
| Harga | TextField (number) | > 0 | Yes |
| Stok | TextField (number) | >= 0 | Yes |
| Kategori | Dropdown | - | No |
| Foto | Image Picker | - | No |

### Product Categories
- Makanan
- Minuman
- Snack
- Rokok
- Sembako
- Bumbu Dapur
- Peralatan Rumah
- Toiletries
- Obat-obatan
- ATK
- Pulsa & Voucher
- Lainnya

---

## File Summary

| Category | Count | Files |
|----------|-------|-------|
| Core | 7 | constants, theme (3), database, providers (2) |
| App | 2 | app.dart, router |
| Domain - User | 2 | entities/user, repositories/user |
| Domain - Product | 2 | entities/product, repositories/product |
| Domain - Transaction | 3 | entities/transaction, entities/transaction_item, repositories/transaction |
| Domain - Report | 2 | entities/report, repositories/report |
| Domain - UseCases | 11 | product (5), transaction (3), report (3) |
| Data - User | 3 | models/user, datasources/user, repositories/user_impl |
| Data - Product | 3 | models/product, datasources/product, repositories/product_impl |
| Data - Transaction | 4 | models/transaction, models/transaction_item, datasources/transaction, repositories/transaction_impl |
| Data - Report | 2 | datasources/report, repositories/report_impl |
| Auth Feature | 4 | pages/login, providers/auth_state, providers/auth_controller, data/google_signin_service |
| Product Feature | 7 | pages (3), providers (2), widgets (3) |
| Transaction Feature | 10 | pages (5), providers (3), widgets (2) |
| Report Feature | 8 | pages (2), providers (1), widgets (4) |
| Other Features | 3 | home, onboarding, profile |
| Utils | 2 | extensions, widgets |
| Config | 2 | pubspec.yaml, analysis_options.yaml |
| Docs | 1 | PROJECT_DOCUMENTATION.md |
| **Total** | **77** | |

---

## Key Providers Reference

```dart
// Auth
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>
final currentUserProvider = Provider<UserEntity?>
final isAuthenticatedProvider = Provider<bool>
final needsOnboardingProvider = Provider<bool>

// Theme
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, AppThemeMode>
final themeProvider = Provider<ThemeMode>

// Database
final databaseServiceProvider = Provider<DatabaseService>

// SharedPreferences (overridden di main.dart)
final sharedPreferencesProvider = Provider<SharedPreferences>

// Products
final productListProvider = StateNotifierProvider<ProductListController, ProductListState>
final productOperationProvider = StateNotifierProvider<ProductOperationController, ProductOperationState>
final productByIdProvider = FutureProvider.family<ProductEntity?, String>
final productCountProvider = FutureProvider<int>
final lowStockProductsProvider = FutureProvider<List<ProductEntity>>

// Cart
final cartProvider = StateNotifierProvider<CartController, CartState>
final cartItemCountProvider = Provider<int>
final cartTotalProvider = Provider<double>
final cartIsEmptyProvider = Provider<bool>

// Transactions
final transactionRepositoryProvider = Provider<TransactionRepository>
final checkoutProvider = StateNotifierProvider<CheckoutController, CheckoutState>
final transactionListProvider = StateNotifierProvider<TransactionListController, TransactionListState>
final todaySalesTotalProvider = FutureProvider<double>
final todayTransactionCountProvider = FutureProvider<int>
final transactionByIdProvider = FutureProvider.family<TransactionEntity?, String>

// Reports
final reportRepositoryProvider = Provider<ReportRepository>
final reportControllerProvider = StateNotifierProvider<ReportController, ReportState>
final dateRangeFilterProvider = StateProvider<DateRangeFilter>
final customDateRangeProvider = StateProvider<DateRange?>
final activeDateRangeProvider = Provider<DateRange>
final salesSummaryProvider = FutureProvider.family<SalesSummaryEntity, DateRange>
final transactionHistoryProvider = FutureProvider.family<List<TransactionEntity>, DateRange>
final bestSellingProductsProvider = FutureProvider.family<List<BestSellingProductEntity>, DateRange>
final transactionDetailProvider = FutureProvider.family<TransactionEntity?, String>
```

---

## Contributors

- Development: AI Assistant (Claude)
- Phase 1 Completed: February 14, 2026
- Phase 2 Completed: February 15, 2026
- Phase 3 Completed: February 15, 2026
- Phase 4 Completed: February 15, 2026
- Phase 5 Completed: February 15, 2026
- **MVP Status: COMPLETE**

---

## Notes

- **MVP COMPLETE** - Semua fitur inti sudah diimplementasi
- Google Sign-In memerlukan konfigurasi di Google Cloud Console
- Database menggunakan SQLite dengan migration support (v3)
- Image picker memerlukan `flutter pub get` untuk install dependency
- Theme mendukung light/dark/system mode
- Product management sudah fully functional dengan CRUD dan search
- Transaction/POS sudah fully functional dengan:
  - Cart system (add/remove/qty adjustment)
  - Checkout dengan pilihan metode pembayaran (Cash, Transfer, QRIS)
  - Stock auto-update setelah transaksi
  - Receipt/struk digital
  - Transaction code: TRX-YYYYMMDD-XXXX
- Reports sudah fully functional dengan:
  - Dashboard ringkasan penjualan
  - Filter tanggal (Hari ini, Minggu ini, Bulan ini, Custom)
  - Produk terlaris (Top 5)
  - Riwayat transaksi dengan detail
  - Rata-rata transaksi
- Navigation sudah dikonfigurasi dengan auth guard yang proper
- Aplikasi siap digunakan untuk operasional warung/UMKM
