import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/settings_provider.dart';
import '../models/menu_item.dart';
import '../utils/theme.dart';
import '../widgets/item_detail_sheet.dart';
import 'order_confirmation_screen.dart';

class PosOrderScreen extends StatefulWidget {
  const PosOrderScreen({super.key});

  @override
  State<PosOrderScreen> createState() => _PosOrderScreenState();
}

class _PosOrderScreenState extends State<PosOrderScreen> {
  String? _selectedCategory;
  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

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
            // 1. Menu Selection Area
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  _buildCategoryTabs(),
                  Expanded(child: _buildMenuItemsGrid(cart)),
                ],
              ),
            ),

            // 2. Vertical Divider
            Container(width: 1, color: Colors.white10),

            // 3. Checkout / Cart Sidebar
            Expanded(flex: 1, child: _buildCartSidebar(context, cart)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Row(
        children: [
          Text(
            'NEW ORDER',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: AppTheme.glassDecoration,
            child: const Icon(Icons.search, color: Colors.white30),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('categories')
          .stream(primaryKey: ['id'])
          .order('name'),
      builder: (context, snapshot) {
        final categoriesData = snapshot.data ?? [];
        final categories = [
          'ALL',
          ...categoriesData.map((e) => e['name'].toString()),
        ];

        if (_selectedCategory == null && categories.isNotEmpty) {
          _selectedCategory = 'ALL';
        }

        return Container(
          height: 60,
          margin: const EdgeInsets.only(bottom: 20),
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
            ),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 25),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final name = categories[index];
                final isSelected = _selectedCategory == name;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = name),
                  child: Container(
                    margin: const EdgeInsets.only(right: 15, bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.accentGold : Colors.black,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : const Color(0xFF8B7355),
                        width: 1.2,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.accentGold.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      name.toUpperCase(),
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItemsGrid(CartProvider cart) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('menu_items')
          .stream(primaryKey: ['id'])
          .order('name'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        var itemsData = snapshot.data ?? [];

        // Filter by category if not 'ALL'
        if (_selectedCategory != null && _selectedCategory != 'ALL') {
          itemsData = itemsData
              .where((i) => i['category_name'] == _selectedCategory)
              .toList();
        }

        if (itemsData.isEmpty) {
          return const Center(
            child: Text(
              'No products found in this category.',
              style: TextStyle(color: Colors.white24),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(25),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.85,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: itemsData.length,
          itemBuilder: (context, index) {
            final data = itemsData[index];
            final item = MenuItem(
              id: data['id'].toString(),
              name: data['name'],
              price: (data['price'] as num).toDouble(),
              category: data['category_name'] ?? 'Main',
              imageUrl: data['image_url'] ?? '',
              station: data['station'] ?? 'Kitchen',
            );

            return _buildItemCard(item, cart);
          },
        );
      },
    );
  }

  Widget _buildItemCard(MenuItem item, CartProvider cart) {
    return GestureDetector(
      onTap: () => _showQuickCustomizeSheet(context, item, cart),
      child: Container(
        decoration: AppTheme.glassDecoration,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              AppTheme.getIconForItem(item.name, item.category),
              size: 40,
              color: AppColors.accentGold.withOpacity(0.4),
            ),
            const SizedBox(height: 15),
            Text(
              item.name.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              '${item.price.toInt()} DH',
              style: const TextStyle(
                color: AppColors.accentGold,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickCustomizeSheet(
    BuildContext context,
    MenuItem item,
    CartProvider cart,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: ItemDetailSheet(item: item),
      ),
    );
  }

  Widget _buildCartSidebar(BuildContext context, CartProvider cart) {
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.all(1.5),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(color: const Color(0xFF8B7355), width: 1.2),
        ),
        child: Column(
          children: [
            _buildCartHeader(cart),
            Expanded(child: _buildCartItemsList(cart)),
            _buildCartFooter(context, cart),
          ],
        ),
      ),
    );
  }

  Widget _buildCartHeader(CartProvider cart) {
    return Padding(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'CURRENT ORDER',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => cart.clear(),
                icon: const Icon(Icons.delete_sweep, color: Colors.white30),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildPosTypeSelector(cart),
          if (cart.orderType == 'dining') ...[
            const SizedBox(height: 20),
            Text(
              'SELECT TABLE',
              style: TextStyle(
                color: Colors.white.withOpacity(0.3),
                fontSize: 10,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildPosTableGrid(cart),
          ],
        ],
      ),
    );
  }

  Widget _buildPosTableGrid(CartProvider cart) {
    final settings = context.watch<SettingsProvider>();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(settings.tableCount, (index) {
        final tableNum = index + 1;
        final isSelected = cart.selectedTable == tableNum;
        return GestureDetector(
          onTap: () => cart.setTable(tableNum),
          child: Container(
            width: 45,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.accentGold : Colors.black,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : const Color(0xFF8B7355),
                width: 1.2,
              ),
            ),
            child: Center(
              child: Text(
                '$tableNum',
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildPosTypeSelector(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF8B7355), width: 1.2),
      ),
      child: Row(
        children: [
          _buildPosTypeBtn(cart, 'dining', Icons.restaurant),
          _buildPosTypeBtn(cart, 'takeaway', Icons.shopping_bag),
          _buildPosTypeBtn(cart, 'delivery', Icons.delivery_dining),
        ],
      ),
    );
  }

  Widget _buildPosTypeBtn(CartProvider cart, String type, IconData icon) {
    final isSelected = cart.orderType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => cart.setOrderType(type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accentGold : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isSelected ? Colors.black : Colors.white60,
          ),
        ),
      ),
    );
  }

  Widget _buildCartItemsList(CartProvider cart) {
    final items = cart.items.values.toList();
    final ids = cart.items.keys.toList();

    if (items.isEmpty) {
      return Center(
        child: Text(
          'NO ITEMS ADDED',
          style: TextStyle(
            color: Colors.white10,
            fontSize: 12,
            letterSpacing: 2,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 15),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      '${item.price.toInt()} DH',
                      style: const TextStyle(
                        color: Colors.white30,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _buildCircleBtn(
                    Icons.remove,
                    () => cart.updateQuantity(ids[index], -1),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '${item.quantity}',
                      style: GoogleFonts.poppins(fontSize: 16),
                    ),
                  ),
                  _buildCircleBtn(
                    Icons.add,
                    () => cart.updateQuantity(ids[index], 1),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCircleBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white10),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 14, color: Colors.white70),
      ),
    );
  }

  Widget _buildCartFooter(BuildContext context, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const Divider(color: Colors.white10),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL',
                style: TextStyle(
                  color: Colors.white30,
                  letterSpacing: 1.5,
                  fontSize: 12,
                ),
              ),
              Text(
                '${cart.totalAmount.toInt()} DH',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accentGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          GestureDetector(
            onTap: cart.items.isEmpty
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OrderConfirmationScreen(),
                    ),
                  ),
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.accentGold, Color(0xFFB8860B)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentGold.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  'PRINT & PAY',
                  style: GoogleFonts.poppins(fontSize: 18, color: Colors.black),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
