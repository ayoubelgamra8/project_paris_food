import 'package:flutter/material.dart';

class AppColors {
  static const Color backgroundBlack = Color(0xFF0A0A0A);
  static const Color deepCharcoal = Color(0xFF161616);
  static const Color cardBackground = Color(0xFF1C1C1E);
  static const Color accentGold = Color(0xFFD4AF37); // Metallic Gold
  static const Color richGold = Color(0xFFFFD700); // Rich Gold
  static const Color darkGold = Color(0xFFB8860B); // Dark Goldenrod
  static const Color lightGold = Color(0xFFFFDF00);
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color subtleGold = Color(0x33D4AF37);
  static const Color textWhite = Color(0xFFF5F5F5);
  static const Color textGrey = Color(0xFF9E9E9E);
  static const Color borderGold = Color(0xFF8B7355); // Elegant border gold
}

class AppTheme {
  static BoxDecoration get backgroundGradient => const BoxDecoration(
    gradient: RadialGradient(
      center: Alignment(0.13, -0.47), // 56.34% 26.49%
      radius: 1.3, // Approximating the spread
      colors: [
        Color(0xFFFFAB00), // #FFAB00
        Color(0xFF000000), // #000000
      ],
      stops: [0.0, 1.0],
      transform: GradientRotation(-0.00576), // -0.33 degrees
    ),
  );

  // Ultra-premium card with layered borders
  static BoxDecoration get premiumCard => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [const Color(0xFF1C1C1E), const Color(0xFF161616)],
    ),
    borderRadius: BorderRadius.circular(24),
    border: Border.all(
      color: AppColors.borderGold.withOpacity(0.4),
      width: 1.5,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.accentGold.withOpacity(0.08),
        blurRadius: 16,
        spreadRadius: 0,
        offset: const Offset(0, 4),
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.6),
        blurRadius: 24,
        offset: const Offset(0, 8),
      ),
    ],
  );

  // Professional glass card
  static BoxDecoration get glassDecoration => BoxDecoration(
    color: AppColors.cardBackground,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: AppColors.borderGold.withOpacity(0.3),
      width: 1.2,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.accentGold.withOpacity(0.06),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.4),
        blurRadius: 20,
        offset: const Offset(0, 6),
      ),
    ],
  );

  // Luxury gold card with shimmer effect
  static BoxDecoration get goldCardDecoration => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.cardBackground, const Color(0xFF1A1A1C)],
    ),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: AppColors.accentGold.withOpacity(0.5),
      width: 1.8,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.accentGold.withOpacity(0.15),
        blurRadius: 16,
        spreadRadius: 1,
        offset: const Offset(0, 4),
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.5),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );

  // Executive frame for important sections
  static BoxDecoration get premiumFrame => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [const Color(0xFF1A1A1A), Colors.black],
    ),
    borderRadius: BorderRadius.circular(28),
    border: Border.all(
      color: AppColors.borderGold.withOpacity(0.4),
      width: 1.5,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.accentGold.withOpacity(0.1),
        blurRadius: 20,
        spreadRadius: 2,
        offset: const Offset(0, 6),
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.7),
        blurRadius: 30,
        offset: const Offset(0, 10),
      ),
    ],
  );

  // Elegant inner frame
  static BoxDecoration get innerFrame => BoxDecoration(
    color: const Color(0xFF141414),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.borderGold.withOpacity(0.2), width: 1),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.3),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  // Active state with glow
  static BoxDecoration get activeDecoration => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        AppColors.accentGold.withOpacity(0.2),
        AppColors.accentGold.withOpacity(0.08),
      ],
    ),
    borderRadius: BorderRadius.circular(18),
    border: Border.all(
      color: AppColors.accentGold.withOpacity(0.6),
      width: 1.5,
    ),
    boxShadow: [
      BoxShadow(
        color: AppColors.accentGold.withOpacity(0.25),
        blurRadius: 16,
        spreadRadius: 2,
      ),
      BoxShadow(
        color: AppColors.accentGold.withOpacity(0.1),
        blurRadius: 8,
        offset: const Offset(0, 0),
      ),
    ],
  );

  // Floating button style
  static BoxDecoration get floatingButton => BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.accentGold, AppColors.darkGold],
    ),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: AppColors.richGold.withOpacity(0.3), width: 1),
    boxShadow: [
      BoxShadow(
        color: AppColors.accentGold.withOpacity(0.4),
        blurRadius: 20,
        spreadRadius: 2,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: AppColors.accentGold.withOpacity(0.2),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // Subtle card for secondary content
  static BoxDecoration get subtleCard => BoxDecoration(
    color: const Color(0xFF1A1A1A),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: AppColors.borderGold.withOpacity(0.15), width: 1),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.3),
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ],
  );

  static IconData getIconForItem(String name, String category) {
    final n = name.toLowerCase();
    final c = category.toLowerCase();

    if (n.contains('burger')) return Icons.lunch_dining;
    if (n.contains('pizza')) return Icons.local_pizza;
    if (n.contains('taco')) return Icons.layers_outlined;
    if (n.contains('drink') ||
        c.contains('boisson') ||
        n.contains('pepsi') ||
        n.contains('cola'))
      return Icons.local_drink;
    if (n.contains('coffee') || n.contains('café')) return Icons.coffee;
    if (n.contains('cake') || n.contains('dessert') || n.contains('crepe'))
      return Icons.icecream_outlined;
    if (n.contains('fries') || n.contains('frite'))
      return Icons.fastfood_outlined;
    if (n.contains('salad')) return Icons.eco_outlined;
    if (n.contains('pasta')) return Icons.ramen_dining;

    // Default icons based on category
    if (c.contains('food') || c.contains('plat')) return Icons.restaurant;
    if (c.contains('drink')) return Icons.local_bar;

    return Icons.fastfood; // Generic fallback
  }
}
