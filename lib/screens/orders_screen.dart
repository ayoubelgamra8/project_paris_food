import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import 'package:intl/intl.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [Color(0xFF1A1A1A), Color(0xFF0A0A0A)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 1. Premium Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'LIVE ORDERS',
                      style: GoogleFonts.poppins(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.refresh,
                        color: AppColors.accentGold,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Orders Stream
              Expanded(
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: supabase
                      .from('orders')
                      .stream(primaryKey: ['id'])
                      .order('created_at', ascending: false),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accentGold,
                        ),
                      );
                    }

                    // Client-side filter for Today's Orders
                    final now = DateTime.now();
                    final todayStart = DateTime(now.year, now.month, now.day);

                    final allOrders = snapshot.data ?? [];
                    final orders = allOrders.where((order) {
                      final orderDate = DateTime.parse(
                        order['created_at'],
                      ).toLocal();
                      return orderDate.isAfter(todayStart);
                    }).toList();

                    if (orders.isEmpty) {
                      return _buildEmptyState();
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return _buildOrderCard(order);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final date = DateTime.parse(order['created_at']).toLocal();
    final timeStr = DateFormat('HH:mm').format(date);
    final status = (order['status'] ?? 'pending').toString().toLowerCase();
    final type = (order['order_type'] ?? 'dining').toString().toLowerCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1C1C1E), Color(0xFF161616)],
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: AppColors.borderGold.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentGold.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.6),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: Column(
          children: [
            // Top Section (Header)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.black.withOpacity(0.2),
              child: Row(
                children: [
                  _getTypeIcon(type),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type == 'dining'
                            ? 'TABLE ${order['table_number']}'
                            : type.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          color: AppColors.accentGold,
                        ),
                      ),
                      Text(
                        'Time: $timeStr',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  _buildStatusBadge(status),
                ],
              ),
            ),
            // Bottom Section (Price & Action)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.restaurant_menu,
                        size: 14,
                        color: Colors.white30,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'PARIS FOOD',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${(order['order_total'] as num).toInt()} DH',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getTypeIcon(String type) {
    IconData icon;
    switch (type) {
      case 'delivery':
        icon = Icons.delivery_dining;
        break;
      case 'takeaway':
        icon = Icons.shopping_bag;
        break;
      default:
        icon = Icons.restaurant;
    }
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.accentGold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.accentGold, size: 20),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'ready':
        color = Colors.greenAccent;
        break;
      case 'preparing':
        color = Colors.blueAccent;
        break;
      case 'completed':
        color = Colors.white54;
        break;
      default:
        color = Colors.orangeAccent;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: 80,
            color: Colors.white.withOpacity(0.05),
          ),
          const SizedBox(height: 20),
          Text(
            'NO RECENT ORDERS',
            style: GoogleFonts.poppins(fontSize: 24, color: Colors.white12),
          ),
        ],
      ),
    );
  }
}
