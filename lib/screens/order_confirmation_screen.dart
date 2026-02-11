import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/cart_provider.dart';
import '../utils/theme.dart';

class OrderConfirmationScreen extends StatefulWidget {
  const OrderConfirmationScreen({super.key});

  @override
  State<OrderConfirmationScreen> createState() =>
      _OrderConfirmationScreenState();
}

class _OrderConfirmationScreenState extends State<OrderConfirmationScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  String? _error;
  late double _totalAmount;
  late String _orderType;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    final cart = Provider.of<CartProvider>(context, listen: false);
    _totalAmount = cart.totalAmount;
    _orderType = cart.orderType;

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );

    _confirmOrder();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _confirmOrder() async {
    try {
      await Provider.of<CartProvider>(
        context,
        listen: false,
      ).sendOrderToSupabase();
      if (mounted) {
        // Reset navigation to Home (Index 0)
        Provider.of<CartProvider>(context, listen: false).setNavigationIndex(0);

        setState(() => _isLoading = false);
        _animController.forward();

        // Auto-close after success for better workflow
        Future.delayed(const Duration(seconds: 4), () {
          if (mounted && _error == null) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        });
      }
    } catch (e) {
      debugPrint('ConfirmOrder Error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString().contains('Exception:')
              ? e.toString().split('Exception:').last
              : e.toString(); // Show full error instead of generic "Connection Error"
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [AppColors.accentGold.withOpacity(0.05), Colors.black],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading) _buildLoadingState(),
            if (!_isLoading && _error == null) _buildSuccessState(),
            if (!_isLoading && _error != null) _buildErrorState(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        const SizedBox(
          width: 80,
          height: 80,
          child: CircularProgressIndicator(
            color: AppColors.accentGold,
            strokeWidth: 2,
          ),
        ),
        const SizedBox(height: 40),
        Text(
          'SENDING TO KITCHEN...',
          style: GoogleFonts.poppins(
            fontSize: 24,
            color: Colors.white,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Please wait a moment',
          style: TextStyle(color: Colors.white30, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildSuccessState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accentGold.withOpacity(0.1),
                border: Border.all(color: AppColors.accentGold, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentGold.withOpacity(0.2),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 90,
                color: AppColors.accentGold,
              ),
            ),
          ),
          const SizedBox(height: 50),
          Text(
            'SUCCESS!',
            style: GoogleFonts.poppins(
              fontSize: 48,
              color: Colors.white,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _orderType == 'dining'
                      ? Icons.restaurant
                      : Icons.shopping_bag,
                  color: AppColors.accentGold.withOpacity(0.7),
                  size: 16,
                ),
                const SizedBox(width: 10),
                Text(
                  '${_orderType.toUpperCase()} ORDERED',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Text(
            'TOTAL AMOUNT',
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 12,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_totalAmount.toInt()} DH',
            style: GoogleFonts.poppins(
              fontSize: 40,
              color: AppColors.accentGold,
            ),
          ),
          const SizedBox(height: 60),
          _buildActionButton(
            'FINISHED',
            () => Navigator.of(context).popUntil((route) => route.isFirst),
            Colors.white.withOpacity(0.05),
            Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.redAccent.withOpacity(0.1),
              border: Border.all(color: Colors.redAccent, width: 2),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              size: 70,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            'ORDER FAILED',
            style: GoogleFonts.poppins(
              fontSize: 32,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            _error ?? 'An unknown error occurred',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white54, fontSize: 16),
          ),
          const SizedBox(height: 50),
          _buildActionButton(
            'TRY AGAIN',
            () {
              setState(() {
                _isLoading = true;
                _error = null;
              });
              _confirmOrder();
            },
            Colors.white.withOpacity(0.05),
            Colors.white,
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'BACK TO CART',
              style: TextStyle(color: Colors.white24),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    VoidCallback onTap,
    Color bgColor,
    Color textColor,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 65,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 20,
              color: textColor,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
