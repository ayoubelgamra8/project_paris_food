import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../utils/theme.dart';

class ItemDetailScreen extends StatefulWidget {
  final MenuItem item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  int _quantity = 1;
  int _tableNumber = 1;
  final Set<String> _selectedOptions = {};

  final List<String> _options = [
    'HOT',
    'IMPORTED',
    'KETCHUP',
    'DELIVERY',
    'ALGERIENNE',
    'MAYONNAISE',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.backgroundGradient,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Group 13: Hero Section
              Center(
                child: SizedBox(
                  width: 391,
                  height: 265,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Rectangle 2 (Background)
                      Positioned(
                        top: 9,
                        child: Container(
                          width: 391,
                          height: 221,
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFF8B7355),
                              width: 1.2,
                            ),
                          ),
                        ),
                      ),
                      // Ellipse 2 (Shadow)
                      Positioned(
                        left: 22,
                        top: 182,
                        child: Container(
                          width: 184,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0E0E0E).withOpacity(0.7),
                            borderRadius: const BorderRadius.all(
                              Radius.elliptical(92, 16),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0E0E0E).withOpacity(0.7),
                                blurRadius: 10,
                                spreadRadius: 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Main Dish Image
                      Positioned(
                        left: 3,
                        top: 9,
                        child: Image.asset(
                          widget.item.imageUrl,
                          width: 212,
                          height: 211,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.fastfood,
                                size: 100,
                                color: Colors.white12,
                              ),
                        ),
                      ),
                      // Category Title (Joti One, 50px)
                      Positioned(
                        left: 191,
                        top: 87,
                        child: Text(
                          widget.item.category.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 50,
                            fontWeight: FontWeight.bold,
                            color: Colors.white.withOpacity(0.6),
                            height: 1.34,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Frame 6 Area
              Container(
                width: 392,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: Column(
                  children: [
                    // Item Name (Joti One, 30px)
                    Text(
                      widget.item.name.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withOpacity(0.8),
                        height: 1.33,
                      ),
                    ),

                    const SizedBox(height: 15),

                    // PLUS MOIN (Quantity Selector)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildQtyControl(
                          '+',
                          () => setState(() => _quantity++),
                        ),
                        SizedBox(
                          width: 80,
                          child: Text(
                            '$_quantity',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        _buildQtyControl('-', () {
                          if (_quantity > 1) setState(() => _quantity--);
                        }),
                      ],
                    ),

                    const SizedBox(height: 30),

                    // Table Section (Hidden if DELIVERY or IMPORTED is selected)
                    if (!_selectedOptions.contains('DELIVERY') &&
                        !_selectedOptions.contains('IMPORTED'))
                      _buildOptionBox('TABLE', '$_tableNumber', isTable: true),

                    const SizedBox(height: 10),

                    // Options Grid
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: _options
                          .map((option) => _buildOptionBox(option, ''))
                          .toList(),
                    ),

                    const SizedBox(height: 50),

                    // ADD TO CART BUTTON
                    GestureDetector(
                      onTap: () {
                        final notes = _selectedOptions.join(', ');
                        final cart = context.read<CartProvider>();

                        // If DELIVERY or IMPORTED, table should be 0 or null
                        final tableToSet =
                            (_selectedOptions.contains('DELIVERY') ||
                                _selectedOptions.contains('IMPORTED'))
                            ? 0
                            : _tableNumber;

                        cart.addItem(widget.item, _quantity, notes);
                        cart.setTable(tableToSet);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Added to Cart!')),
                        );
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 298,
                        height: 65.72,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBFB),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(
                            'ADD TO CART',
                            style: GoogleFonts.poppins(
                              fontSize: 30,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQtyControl(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 106,
        height: 60,
        decoration: BoxDecoration(
          color: const Color(0xFFD9D9D9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 60,
              color: Colors.black,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionBox(String title, String val, {bool isTable = false}) {
    final isSelected = isTable ? true : _selectedOptions.contains(title);
    return GestureDetector(
      onTap: isTable
          ? () {
              setState(() {
                _tableNumber = (_tableNumber % 15) + 1; // 1 to 15
                // Deselect delivery/imported if a table is chosen
                _selectedOptions.remove('DELIVERY');
                _selectedOptions.remove('IMPORTED');
              });
            }
          : () {
              setState(() {
                if (isSelected) {
                  _selectedOptions.remove(title);
                } else {
                  _selectedOptions.add(title);
                }
              });
            },
      child: Stack(
        children: [
          Container(
            width: 183,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isSelected
                    ? AppColors.accentGold
                    : const Color(0xFF8B7355),
                width: 1.2,
              ),
            ),
            child: Center(
              child: Text(
                title,
                style: GoogleFonts.poppins(fontSize: 20, color: Colors.white),
              ),
            ),
          ),
          if (isTable || isSelected)
            Positioned(
              right: 5,
              top: 5,
              child: Container(
                width: 47,
                height: 43,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF8B7355),
                    width: 1.2,
                  ),
                ),
                child: Center(
                  child: isTable
                      ? Text(
                          val,
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check, color: Colors.white, size: 25),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
