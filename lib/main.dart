import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/cart_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/orders_screen.dart';
import 'providers/order_notification_provider.dart';
import 'utils/theme.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'utils/constants.dart';
import 'screens/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => OrderNotificationProvider()),
      ],
      child: const ParisFoodApp(),
    ),
  );
}

class ParisFoodApp extends StatelessWidget {
  const ParisFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paris Food Waiter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: AppColors.accentGold,
        scaffoldBackgroundColor: Colors.transparent,
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final List<Widget> _screens = [
    const HomeScreen(),
    const CartScreen(),
    const OrdersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Container(
      decoration: AppTheme.backgroundGradient,
      child: isDesktop ? const DashboardScreen() : _buildMobileLayout(cart),
    );
  }

  Widget _buildMobileLayout(CartProvider cart) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: _screens[cart.navigationIndex],
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(left: 25, right: 25, bottom: 30),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1C1C1E), Color(0xFF161616)],
            ),
            borderRadius: BorderRadius.circular(35),
            border: Border.all(
              color: AppColors.borderGold.withOpacity(0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.accentGold.withOpacity(0.1),
                blurRadius: 20,
                spreadRadius: 1,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.7),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: BottomNavigationBar(
              currentIndex: cart.navigationIndex,
              onTap: (index) => cart.setNavigationIndex(index),
              backgroundColor: Colors.transparent,
              elevation: 0,
              showSelectedLabels: false,
              showUnselectedLabels: false,
              selectedItemColor: AppColors.accentGold,
              unselectedItemColor: Colors.white.withOpacity(0.4),
              type: BottomNavigationBarType.fixed,
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_outlined, size: 28),
                  activeIcon: Icon(Icons.grid_view_rounded, size: 28),
                  label: '',
                ),
                BottomNavigationBarItem(
                  icon: Consumer<CartProvider>(
                    builder: (context, cart, child) {
                      return Badge(
                        label: Text('${cart.totalQuantity}'),
                        isLabelVisible: cart.totalQuantity > 0,
                        backgroundColor: Colors.redAccent,
                        textColor: Colors.white,
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          size: 28,
                        ),
                      );
                    },
                  ),
                  activeIcon: Consumer<CartProvider>(
                    builder: (context, cart, child) {
                      return Badge(
                        label: Text('${cart.totalQuantity}'),
                        isLabelVisible: cart.totalQuantity > 0,
                        backgroundColor: Colors.redAccent,
                        textColor: Colors.white,
                        child: const Icon(Icons.shopping_bag_rounded, size: 28),
                      );
                    },
                  ),
                  label: '',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined, size: 28),
                  activeIcon: Icon(Icons.receipt_long_rounded, size: 28),
                  label: '',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
