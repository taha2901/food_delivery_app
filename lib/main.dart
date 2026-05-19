import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:food_delivery/firebase_options.dart';
import 'package:food_delivery/features/auth/screens/login_screen.dart';
import 'package:food_delivery/features/auth/viewmodel/auth_viewmodel.dart';
import 'package:food_delivery/features/home/orders/orders_screen.dart';
import 'package:food_delivery/features/home/profile/profile_screen.dart';
import 'package:food_delivery/features/home/search/search_screen.dart';
import 'package:food_delivery/features/home/orders/viewmodel/orders_viewmodel.dart';
import 'package:food_delivery/features/home/profile/viewmodel/profile_viewmodel.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'package:food_delivery/features/home/viewmodel/home_viewmodel.dart';
import 'package:food_delivery/features/home/cart/viewmodel/cart_viewmodel.dart';
import 'package:food_delivery/features/home/home/home_screen.dart';
import 'package:food_delivery/features/common/splash_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables (do not commit .env to source control)
  try {
    await dotenv.load(fileName: '.env');
  } catch (error) {
    debugPrint('Warning: Failed to load .env file: $error');
  }

  // Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Warning: Firebase initialization failed: $e');
  }

  // Initialize Stripe SDK if publishable key provided
  try {
    Stripe.publishableKey = dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';
    if (Stripe.publishableKey.isNotEmpty) {
      await Stripe.instance.applySettings();
    } else {
      debugPrint('Stripe publishable key not set; Stripe disabled at runtime.');
    }
  } catch (e) {
    debugPrint('Warning: Stripe initialization failed: $e');
  }

  runApp(const FoodDeliveryApp());
}

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(create: (_) => CartViewModel()),
        ChangeNotifierProvider(create: (_) => OrdersViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
      ],
      child: MaterialApp(
        title: 'سفرتي',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const SplashView(),
        routes: {
          '/root': (ctx) => const AppRoot(),
        },
      ),
    );
  }
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    if (!auth.isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        auth.init();
      });
    }

    // فقط معالجة الحالة الأولية - لا نعرض صفحة loading أثناء signIn
    if (auth.status == AuthStatus.unknown) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return auth.isAuthenticated ? const MainNavigation() : const LoginScreen();
  }
}

// ─────────────────────────────────────────────
// MainNavigation — Bottom Nav Shell
// ─────────────────────────────────────────────
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    SearchScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.divider, width: 0.5),
          ),
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (i) => setState(() => _currentIndex = i),
            backgroundColor: AppColors.surface,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.textHint,
            selectedLabelStyle:
                AppTextStyles.caption.copyWith(color: AppColors.primary),
            unselectedLabelStyle: AppTextStyles.caption,
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.search_outlined),
                activeIcon: Icon(Icons.search_rounded),
                label: 'Search',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_outlined),
                activeIcon: Icon(Icons.receipt_long_rounded),
                label: 'Orders',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                activeIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}