import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/theme.dart';

import 'pos_order_screen.dart';
import 'menu_management_screen.dart';
import 'settings_screen.dart';
import 'report_screen.dart';
// import 'orders_screen.dart'; // Removed as requested
import 'package:provider/provider.dart';
import '../providers/order_notification_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _activeSubPage = 0; // 0: Home, 1: New Order
  String _orderFilter = 'all'; // all, active, completed

  @override
  Widget build(BuildContext context) {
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
        child: Row(
          children: [
            // 1. Sidebar Navigation
            _buildSidebar(),

            // 2. Main Content Area
            Expanded(
              child: _activeSubPage == 0
                  ? _buildDashboardMain()
                  : _activeSubPage == 1
                  ? const PosOrderScreen()
                  : _activeSubPage == 2
                  ? const MenuManagementScreen()
                  : _activeSubPage == 5
                  ? const ReportScreen()
                  : const SettingsScreen(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardMain() {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Row(
            children: [
              // Center Column: Live Orders
              Expanded(flex: 2, child: _buildLiveOrdersSection()),
              // Right Column: Stats & Quick Overview
              Expanded(flex: 1, child: _buildStatsSection()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 100,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A1A1A), Colors.black],
        ),
        borderRadius: BorderRadius.circular(30),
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
      ),
      child: Column(
        children: [
          const SizedBox(height: 30),
          _buildSidebarIcon(
            Icons.dashboard_rounded,
            _activeSubPage == 0,
            () => setState(() => _activeSubPage = 0),
          ),
          _buildSidebarIcon(
            Icons.add_shopping_cart_rounded,
            _activeSubPage == 1,
            () => setState(() => _activeSubPage = 1),
          ),
          _buildSidebarIcon(
            Icons.restaurant_menu_rounded,
            _activeSubPage == 2,
            () => setState(() => _activeSubPage = 2),
          ),
          _buildSidebarIcon(Icons.people_alt_rounded, false, () {}),
          _buildSidebarIcon(
            Icons.bar_chart_rounded,
            _activeSubPage == 5,
            () => setState(() => _activeSubPage = 5),
          ),
          const Spacer(),
          _buildSidebarIcon(
            Icons.settings_rounded,
            _activeSubPage == 3,
            () => setState(() => _activeSubPage = 3),
          ),
          const SizedBox(height: 15),
          Consumer<OrderNotificationProvider>(
            builder: (context, notifier, child) {
              return _buildSidebarIcon(
                notifier.isInteractionAllowed
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                notifier.isInteractionAllowed,
                () => notifier.allowAudio(),
              );
            },
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildSidebarIcon(IconData icon, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1A1A1A) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? const Color(0xFF8B7355) : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Icon(
          icon,
          color: isActive
              ? AppColors.accentGold
              : Colors.white.withOpacity(0.3),
          size: 28,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final supabase = Supabase.instance.client;
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PARIS FOOD POS',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'Manage your restaurant in real-time',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.4),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const Spacer(),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: supabase.from('orders').stream(primaryKey: ['id']),
            builder: (context, snapshot) {
              double revenue = 0;
              int active = 0;
              if (snapshot.hasData) {
                final orders = snapshot.data!;
                revenue = orders.fold(
                  0,
                  (sum, o) => sum + (o['order_total'] as num).toDouble(),
                );
                active = orders
                    .where(
                      (o) =>
                          o['status'] != 'completed' &&
                          o['status'] != 'cancelled',
                    )
                    .length;
              }
              return Row(
                children: [
                  _buildHeaderInfoCard(
                    'TODAY\'S REVENUE',
                    '${revenue.toInt()} DH',
                    Icons.payments_rounded,
                  ),
                  const SizedBox(width: 20),
                  _buildHeaderInfoCard(
                    'ACTIVE ORDERS',
                    active.toString().padLeft(2, '0'),
                    Icons.timer_rounded,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: AppTheme.glassDecoration,
      child: Row(
        children: [
          Icon(icon, color: AppColors.accentGold, size: 24),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.3),
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.poppins(fontSize: 20, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveOrdersSection() {
    final supabase = Supabase.instance.client;
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 30),
      decoration: AppTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'LIVE ORDER FEED',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accentGold,
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz, color: Colors.white30),
                  offset: const Offset(0, 40),
                  color: const Color(0xFF2A2A2A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  onSelected: (value) {
                    if (value == 'print') {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Preparing print summary...'),
                        ),
                      );
                    } else {
                      setState(() => _orderFilter = value);
                    }
                  },
                  itemBuilder: (context) => [
                    _buildPopupItem(
                      'Processing (Kitchen)',
                      Icons.soup_kitchen_rounded,
                      'processing',
                    ),
                    _buildPopupItem(
                      'Ready to Serve',
                      Icons.notifications_active_rounded,
                      'ready',
                    ),
                    _buildPopupItem(
                      'Completed History',
                      Icons.history_rounded,
                      'completed',
                    ),
                    const PopupMenuDivider(height: 1),
                    _buildPopupItem(
                      'Show All Orders',
                      Icons.list_alt_rounded,
                      'all',
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('orders')
                  .stream(primaryKey: ['id'])
                  .order('created_at', ascending: false),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());

                var orders = snapshot.data!;

                // Real-time Filtering
                if (_orderFilter == 'processing') {
                  orders = orders
                      .where(
                        (o) =>
                            o['status'] == 'pending' ||
                            o['status'] == 'preparing',
                      )
                      .toList();
                } else if (_orderFilter == 'ready') {
                  orders = orders.where((o) => o['status'] == 'ready').toList();
                } else if (_orderFilter == 'completed') {
                  orders = orders
                      .where((o) => o['status'] == 'completed')
                      .toList();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return _buildDesktopOrderRow(order);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopOrderRow(Map<String, dynamic> order) {
    final status = order['status'].toString().toLowerCase();
    final type = (order['order_type'] ?? 'dining').toString().toLowerCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accentGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              type == 'dining' ? Icons.restaurant : Icons.shopping_bag,
              color: AppColors.accentGold,
              size: 18,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type == 'dining'
                      ? 'TABLE ${order['table_number']}'
                      : type.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '#${order['id'].toString().substring(0, 8)}',
                  style: const TextStyle(color: Colors.white24, fontSize: 11),
                ),
              ],
            ),
          ),
          _buildStatusTag(status),
          const SizedBox(width: 30),
          Text(
            '${(order['order_total'] as num).toInt()} DH',
            style: GoogleFonts.poppins(fontSize: 18),
          ),
          const SizedBox(width: 20),
          IconButton(
            onPressed: () => _showOrderDetails(context, order),
            icon: const Icon(Icons.edit_note_rounded, color: Colors.white70),
            tooltip: 'Edit / Details',
          ),
          IconButton(
            onPressed: () => _confirmDeleteOrder(context, order),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
            ),
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(BuildContext context, Map<String, dynamic> order) {
    // final supabase = Supabase.instance.client; unused

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ORDER #${order['id'].toString().substring(0, 8)}',
                  style: GoogleFonts.poppins(
                    color: AppColors.accentGold,
                    fontSize: 22,
                  ),
                ),
                Text(
                  'Table ${order['table_number']} • ${order['order_type'].toString().toUpperCase()}',
                  style: TextStyle(color: Colors.white24, fontSize: 12),
                ),
              ],
            ),
            const Spacer(),
            _buildStatusTag(order['status']),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(color: Colors.white10),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'ORDERED ITEMS:',
                  style: TextStyle(
                    color: Colors.white30,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _fetchOrderItems(order['id']),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text(
                      'No items found for this order.',
                      style: TextStyle(color: Colors.white24),
                    );
                  }
                  final items = snapshot.data!;
                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.05),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accentGold,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${item['quantity']}x',
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (item['category'] != null)
                                      Text(
                                        item['category']
                                            .toString()
                                            .toUpperCase(),
                                        style: TextStyle(
                                          color: AppColors.accentGold
                                              .withOpacity(0.5),
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    Text(
                                      item['item_name'].toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (item['notes'] != null &&
                                        item['notes'].toString().isNotEmpty)
                                      Text(
                                        'Note: ${item['notes']}',
                                        style: const TextStyle(
                                          color: Colors.orangeAccent,
                                          fontSize: 11,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const Divider(color: Colors.white10),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL AMOUNT:',
                      style: TextStyle(color: Colors.white30, fontSize: 12),
                    ),
                    Text(
                      '${(order['order_total'] as num).toInt()} DH',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        color: AppColors.accentGold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              IconButton(
                onPressed: () => _confirmDeleteOrder(context, order),
                icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                tooltip: 'Delete Order',
              ),
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Printing invoice for Order #${order['id'].toString().substring(0, 8)}...',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.print, color: Colors.blueAccent),
                tooltip: 'Print Invoice',
              ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'CLOSE',
                  style: TextStyle(color: Colors.white24),
                ),
              ),
              const SizedBox(width: 10),
              if (order['status'] != 'ready' && order['status'] != 'completed')
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentGold,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await Supabase.instance.client
                        .from('orders')
                        .update({'status': 'ready'})
                        .eq('id', order['id']);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text(
                    'MARK READY',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              if (order['status'] == 'ready')
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    await Supabase.instance.client
                        .from('orders')
                        .update({'status': 'completed'})
                        .eq('id', order['id']);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text(
                    'COMPLETE ORDER',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTag(String status) {
    Color color;
    switch (status) {
      case 'ready':
        color = Colors.greenAccent;
        break;
      case 'preparing':
        color = Colors.blueAccent;
        break;
      default:
        color = Colors.orangeAccent;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Column(
      children: [
        // Real Top Products
        _buildSectionContainer(
          'TOP SELLING (TODAY)',
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchTopSellingItems(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return const Text(
                  'No sales yet today.',
                  style: TextStyle(color: Colors.white24, fontSize: 12),
                );
              }
              return Column(
                children: items.map((item) {
                  return _buildTopItemRow(
                    item['name'],
                    '${item['count']} Sold',
                    '${(item['percentage'] * 100).toInt()}%',
                  );
                }).toList(),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        // Quick Actions
        _buildSectionContainer(
          'QUICK ACTIONS',
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildActionButton(
                Icons.add_circle_outline,
                'NEW ORDER',
                () => setState(() => _activeSubPage = 1),
              ),
              _buildActionButton(
                Icons.inventory_2_outlined,
                'MENU MGMT', // More practical label
                () => setState(() => _activeSubPage = 2),
              ),
              _buildActionButton(
                Icons.summarize_outlined, // Better icon for report
                'END SHIFT',
                () => _showZReport(context),
              ),
              _buildActionButton(
                Icons.analytics_outlined, // Analytics icon
                'SALES REPORT',
                () => setState(() => _activeSubPage = 5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionContainer(String title, Widget child) {
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 0, 30, 20),
      padding: const EdgeInsets.all(25),
      decoration: AppTheme.glassDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildTopItemRow(String name, String orders, String growth) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                orders,
                style: const TextStyle(fontSize: 11, color: Colors.white24),
              ),
            ],
          ),
          Text(
            growth,
            style: const TextStyle(
              color: Colors.greenAccent,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.accentGold, size: 24),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(
    String label,
    IconData icon,
    String value,
  ) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: AppColors.accentGold, size: 18),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchOrderItems(dynamic orderId) async {
    final supabase = Supabase.instance.client;

    // 1. Fetch Items
    final itemsResponse = await supabase
        .from('order_items')
        .select()
        .eq('order_id', orderId);

    final items = List<Map<String, dynamic>>.from(itemsResponse as List);

    if (items.isEmpty) return [];

    // 2. Fetch ALL Categories to be safe
    final menuItemsResponse = await supabase
        .from('menu_items')
        .select('name, category_name');

    final menuItems = List<Map<String, dynamic>>.from(
      menuItemsResponse as List,
    );
    final categoryMap = {
      for (var m in menuItems) m['name']: m['category_name'],
    };

    // 3. Merge
    return items.map((item) {
      final newItem = Map<String, dynamic>.from(item);
      newItem['category'] = categoryMap[item['item_name']];
      return newItem;
    }).toList();
  }

  Future<void> _confirmDeleteOrder(
    BuildContext context,
    Map<String, dynamic> order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Delete Order?',
          style: TextStyle(color: Colors.redAccent),
        ),
        content: Text(
          'Are you sure you want to delete Order #${order['id'].toString().substring(0, 8)}? This cannot be undone.',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final supabase = Supabase.instance.client;
      // Depending on FK constraints, we might need to delete items first if not CASCADE
      // Usually CASCADE is set, but to be safe we can try deleting the order directly.
      try {
        await supabase.from('orders').delete().eq('id', order['id']);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Order deleted')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error deleting order: $e')));
        }
      }
    }
  }

  Future<List<Map<String, dynamic>>> _fetchTopSellingItems() async {
    final supabase = Supabase.instance.client;
    // Simple logic: Fetch today's order_items, count occurrences
    try {
      final now = DateTime.now();
      final todayStart = DateTime(
        now.year,
        now.month,
        now.day,
      ).toIso8601String();

      // 1. Get orders from today
      final ordersResponse = await supabase
          .from('orders')
          .select('id')
          .gte('created_at', todayStart);
      final orderIds = (ordersResponse as List).map((o) => o['id']).toList();

      if (orderIds.isEmpty) return [];

      // 2. Get items for these orders
      final itemsResponse = await supabase
          .from('order_items')
          .select('item_name')
          .filter('order_id', 'in', orderIds);

      final items = List<Map<String, dynamic>>.from(itemsResponse as List);

      // 3. Aggregate
      final Map<String, int> counts = {};
      for (var item in items) {
        final name = item['item_name'] as String;
        counts[name] = (counts[name] ?? 0) + 1;
      }

      // 4. Sort and Format
      var sortedEntries = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)); // Descending

      final totalItems = items.length;
      return sortedEntries.take(3).map((e) {
        return {
          'name': e.key,
          'count': e.value,
          'percentage': totalItems > 0 ? (e.value / totalItems) : 0.0,
        };
      }).toList();
    } catch (e) {
      debugPrint('Error fetching stats: $e');
      return [];
    }
  }

  void _showZReport(BuildContext context) async {
    final supabase = Supabase.instance.client;

    // Show Loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final now = DateTime.now();
      final todayStart = DateTime(
        now.year,
        now.month,
        now.day,
      ).toIso8601String();

      final ordersResponse = await supabase
          .from('orders')
          .select()
          .gte('created_at', todayStart);

      final orders = List<Map<String, dynamic>>.from(ordersResponse as List);

      double totalRevenue = 0;
      int completedOrders = 0;
      int cancelledOrders = 0;

      for (var o in orders) {
        if (o['status'] != 'cancelled') {
          totalRevenue += (o['order_total'] as num).toDouble();
        }
        if (o['status'] == 'completed') completedOrders++;
        if (o['status'] == 'cancelled') cancelledOrders++;
      }

      if (context.mounted) Navigator.pop(context); // Close loading

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E1E),
            title: Text(
              'Z-REPORT (END OF SHIFT)',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildReportRow('Date', '${now.day}/${now.month}/${now.year}'),
                const Divider(color: Colors.white24),
                _buildReportRow('Total Orders', '${orders.length}'),
                _buildReportRow('Completed', '$completedOrders'),
                _buildReportRow('Cancelled', '$cancelledOrders'),
                const Divider(color: Colors.white24),
                _buildReportRow(
                  'TOTAL REVENUE',
                  '${totalRevenue.toInt()} DH',
                  isBold: true,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('CLOSE'),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.print, color: Colors.black),
                label: const Text(
                  'PRINT REPORT',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentGold,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Printing Z-Report...')),
                  );
                },
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.pop(context); // Close loading
      debugPrint('Z-Report Error: $e');
    }
  }

  Widget _buildReportRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isBold ? AppColors.accentGold : Colors.white,
              fontSize: isBold ? 20 : 16,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
