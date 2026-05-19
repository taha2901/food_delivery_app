# 🍔 Food Delivery App — Flutter Portfolio

## Folder Structure

```
lib/
├── core/
│   ├── theme/
│   │   └── app_theme.dart          # Colors, TextStyles, Radius, Shadows
│   ├── constants/                  # API endpoints, keys, strings
│   └── utils/                      # Formatters, extensions, helpers
│
├── data/
│   ├── models/
│   │   └── home_models.dart        # CategoryModel, RestaurantModel, BannerModel
│   ├── datasources/
│   │   └── mock_home_datasource.dart  # ← هنا Mock Data (استبدلها بـ RemoteDataSource)
│   └── repositories/
│       └── home_repository.dart    # Interface + Implementation
│
├── presentation/
│   ├── home/
│   │   ├── viewmodel/
│   │   │   └── home_viewmodel.dart # ChangeNotifier ViewModel
│   │   ├── widgets/
│   │   │   └── home_widgets.dart   # Banner, CategoryTab, RestaurantCards, Shimmer
│   │   └── home_screen.dart        # Main Screen
│   │
│   ├── restaurant/                 # 🔜 Next screen
│   ├── cart/                       # 🔜 
│   ├── checkout/                   # 🔜 Payment
│   ├── tracking/                   # 🔜 Live Map
│   ├── chat/                       # 🔜 Real-time Chat
│   └── profile/                    # 🔜
│
├── shared/
│   └── widgets/
│       └── shared_widgets.dart     # AppShimmer, RatingBadge, FavoriteButton, etc.
│
└── main.dart                       # App entry + MultiProvider + BottomNav
```

---

## MVVM Architecture

```
Screen (View)
    │  reads/calls
    ▼
ViewModel (ChangeNotifier)
    │  calls
    ▼
Repository (Abstract Interface)
    │  calls
    ▼
DataSource (Mock → Remote API)
    │  returns
    ▼
Model (pure Dart)
```

**المبدأ:** كل layer بتتكلم مع اللي تحتها بس. الـ Screen مش بتعرف عن الـ DataSource.

---

## 🔄 Migration to Cubit (لما تجهز Backend)

### Step 1 — أضف flutter_bloc
```yaml
# pubspec.yaml
flutter_bloc: ^8.1.5
```

### Step 2 — اعمل HomeState
```dart
abstract class HomeState {}
class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class HomeLoaded extends HomeState {
  final List<RestaurantModel> featured;
  final List<RestaurantModel> nearby;
  // ...
}
class HomeError extends HomeState { final String message; }
```

### Step 3 — اعمل HomeCubit
```dart
class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _repository;
  HomeCubit(this._repository) : super(HomeInitial());

  Future<void> init() async {
    emit(HomeLoading());
    try {
      final featured = await _repository.getFeaturedRestaurants();
      final nearby = await _repository.getNearbyRestaurants();
      emit(HomeLoaded(featured: featured, nearby: nearby));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
```

### Step 4 — في الـ Screen استبدل Consumer بـ BlocBuilder
```dart
// قبل (ViewModel)
Consumer<HomeViewModel>(builder: (_, vm, __) { ... })

// بعد (Cubit)
BlocBuilder<HomeCubit, HomeState>(builder: (_, state) {
  if (state is HomeLoading) return LoadingWidget();
  if (state is HomeLoaded) return ContentWidget(state);
  if (state is HomeError) return ErrorWidget(state.message);
  return const SizedBox();
})
```

### Step 5 — في main.dart استبدل ChangeNotifierProvider
```dart
// قبل
ChangeNotifierProvider(create: (_) => HomeViewModel())

// بعد
BlocProvider(create: (_) => HomeCubit(HomeRepositoryImpl())..init())
```

> ✅ الـ Models والـ Repository والـ DataSource مش بتتغير خالص!

---

## 🔌 API Integration

لما يبقا عندك Backend:
1. اعمل `RemoteHomeDataSource` جنب `MockHomeDataSource`
2. في `HomeRepositoryImpl`، غير الـ constructor يقبل `HomeDataSource`
3. `MockHomeDataSource` تفضل موجودة للـ testing

```dart
// بدل
HomeRepositoryImpl() : _dataSource = MockHomeDataSource();

// استخدم
HomeRepositoryImpl({HomeDataSource? dataSource})
    : _dataSource = dataSource ?? RemoteHomeDataSource();
```

---

## Screens Roadmap

| Screen | Status | Features |
|--------|--------|---------|
| Home | ✅ Done | Banner, Categories, Featured, Nearby, Search |
| Restaurant | 🔜 | Menu, Items, Add to Cart |
| Cart | 🔜 | Items, Quantities, Summary |
| Checkout | 🔜 | Address, Payment (Stripe/Paymob) |
| Live Tracking | 🔜 | Google Maps, Driver location real-time |
| Chat | 🔜 | Firebase Firestore real-time |
| Orders | 🔜 | History, Status |
| Profile | 🔜 | Settings, Addresses, Favorites |
