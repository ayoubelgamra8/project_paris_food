import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/menu_item.dart';
import '../utils/theme.dart';
import '../widgets/item_detail_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 1. Header & Brand
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PARIS FOOD',
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        color: AppColors.accentGold,
                      ),
                    ),
                    _buildOrderTypeSelector(cart),
                  ],
                ),
              ),

              // 2. QUICK TABLE SELECTOR (Practical for Waiters)
              if (cart.orderType == 'dining') _buildTableStrip(cart),

              // 3. CATEGORY TABS (Horizontal scrolling is faster)
              _buildCategoryTabs(),

              // 4. MENU ITEMS GRID
              Expanded(child: _buildMenuItemsGrid(cart)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderTypeSelector(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8B7355), width: 1.2),
      ),
      child: Row(
        children: [
          _buildTypeBtn(cart, 'dining', Icons.restaurant),
          _buildTypeBtn(cart, 'takeaway', Icons.shopping_bag),
          _buildTypeBtn(cart, 'delivery', Icons.delivery_dining),
        ],
      ),
    );
  }

  Widget _buildTypeBtn(CartProvider cart, String type, IconData icon) {
    final isSelected = cart.orderType == type;
    return GestureDetector(
      onTap: () => cart.setOrderType(type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentGold : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected ? Colors.black : Colors.white60,
        ),
      ),
    );
  }

  Widget _buildTableStrip(CartProvider cart) {
    return Container(
      height: 60,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        itemCount: 15,
        itemBuilder: (context, index) {
          final tableNum = index + 1;
          final isSelected = cart.selectedTable == tableNum;
          return GestureDetector(
            onTap: () => cart.setTable(tableNum),
            child: Container(
              width: 50,
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accentGold : Colors.black,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : const Color(0xFF8B7355),
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '$tableNum',
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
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
        final categories = snapshot.data ?? [];
        if (_selectedCategory == null && categories.isNotEmpty) {
          _selectedCategory = categories.first['name'];
        }

        return Container(
          height: 50,
          margin: const EdgeInsets.symmetric(vertical: 10),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final name = cat['name'];
              final isSelected = _selectedCategory == name;

              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = name),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.black,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : const Color(0xFF8B7355),
                      width: 1.2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    name.toUpperCase(),
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white70,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildMenuItemsGrid(CartProvider cart) {
    if (_selectedCategory == null)
      return const Center(child: CircularProgressIndicator());

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('menu_items')
          .stream(primaryKey: ['id'])
          .eq('category_name', _selectedCategory!)
          .order('name'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final itemsData = snapshot.data ?? [];

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 100),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.8,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: itemsData.length,
          itemBuilder: (context, index) {
            final data = itemsData[index];
            final item = MenuItem(
              id: data['id'].toString(),
              name: data['name'],
              price: (data['price'] as num).toDouble(),
              category: _selectedCategory!,
              imageUrl: data['image_url'] ?? '',
              station: data['station'] ?? 'Kitchen',
            );

            // Count of this item in cart
            int inCart = 0;
            cart.items.values.forEach((ci) {
              if (ci.menuItemId == item.id) inCart += ci.quantity;
            });

            return GestureDetector(
              onLongPress: () {
                _showQuickCustomizeSheet(context, item, cart);
              },
              child: Container(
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
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: _buildItemImage(item),
                          ),
                        ),
                        Text(
                          item.name.toUpperCase(),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${item.price.toInt()} DH',
                          style: const TextStyle(
                            color: AppColors.accentGold,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 15),
                      ],
                    ),
                    // Quick Add Button
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          cart.addItem(item, 1, '');
                          _showSuccessFeedback(context);
                        },
                        child: Container(
                          width: 45,
                          height: 45,
                          decoration: const BoxDecoration(
                            color: AppColors.accentGold,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20),
                              bottomRight: Radius.circular(25),
                            ),
                          ),
                          child: const Icon(Icons.add, color: Colors.black),
                        ),
                      ),
                    ),
                    // Count Badge
                    if (inCart > 0)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$inCart',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showSuccessFeedback(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Added to Cart!'),
        duration: const Duration(milliseconds: 500),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.accentGold.withOpacity(0.8),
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
        height: MediaQuery.of(context).size.height * 0.75,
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

  Widget _buildItemImage(MenuItem item) {
    if (item.imageUrl.isEmpty) {
      return Center(
        child: Icon(
          AppTheme.getIconForItem(item.name, item.category),
          size: 45,
          color: AppColors.accentGold.withOpacity(0.5),
        ),
      );
    }
    if (item.imageUrl.length < 5) {
      return Center(
        child: Text(item.imageUrl, style: const TextStyle(fontSize: 40)),
      );
    }
    return Image.network(
      item.imageUrl,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Icon(
        AppTheme.getIconForItem(item.name, item.category),
        size: 40,
        color: AppColors.accentGold.withOpacity(0.3),
      ),
    );
  }
}
