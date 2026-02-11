import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/menu_item.dart';
import '../providers/cart_provider.dart';
import '../utils/theme.dart';

class ItemDetailSheet extends StatefulWidget {
  final MenuItem item;

  const ItemDetailSheet({super.key, required this.item});

  @override
  State<ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends State<ItemDetailSheet> {
  int _quantity = 1;
  final Set<String> _selectedOptions = {};

  final List<String> _options = [
    'HOT',
    'KETCHUP',
    'ALGERIENNE',
    'MAYONNAISE',
    'EXTRA CHEESE',
    'NO ONION',
  ];

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.item.price * _quantity;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Handle Bar (Visual Cue)
          Center(
            child: Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 25),

          // 2. Premium Header: Image, Title & Price
          Row(
            children: [
              Hero(
                tag: 'customize_${widget.item.id}',
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: const Color(0xFF8B7355),
                      width: 1.2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: _buildImage(),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.category.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.accentGold.withOpacity(0.7),
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.item.name.toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${widget.item.price.toInt()} DH / Unit',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white60,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 35),

          // 3. Selection Area (Scrollable if needed)
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Quantity Section ---
                  _buildSectionTitle('QUANTITY'),
                  const SizedBox(height: 15),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF8B7355),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildQtyBtn(Icons.remove, () {
                          if (_quantity > 1) setState(() => _quantity--);
                        }),
                        Text(
                          '$_quantity',
                          style: GoogleFonts.poppins(
                            fontSize: 36,
                            color: Colors.white,
                          ),
                        ),
                        _buildQtyBtn(
                          Icons.add,
                          () => setState(() => _quantity++),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 35),

                  // --- Customization Section ---
                  _buildSectionTitle('CUSTOMIZE YOUR MEAL'),
                  const SizedBox(height: 15),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _options.map((option) {
                      final isSelected = _selectedOptions.contains(option);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedOptions.remove(option);
                            } else {
                              _selectedOptions.add(option);
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.accentGold
                                : Colors.black,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : const Color(0xFF8B7355),
                              width: 1.2,
                            ),
                          ),
                          child: Text(
                            option,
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
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // 4. Action Button with Dynamic Price
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () {
              final notes = _selectedOptions.join(', ');
              context.read<CartProvider>().addItem(
                widget.item,
                _quantity,
                notes,
              );
              Navigator.pop(context);
              _showSuccess(context);
            },
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.accentGold, Color(0xFFB8860B)],
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentGold.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CONFIRM ADD',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        color: Colors.black,
                        letterSpacing: 1,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${totalPrice.toInt()} DH',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white.withOpacity(0.3),
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }

  void _showSuccess(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Added with customizations!'),
        duration: Duration(milliseconds: 700),
      ),
    );
  }

  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  Widget _buildImage() {
    if (widget.item.imageUrl.isEmpty) {
      return Icon(
        AppTheme.getIconForItem(widget.item.name, widget.item.category),
        size: 50,
        color: AppColors.accentGold.withOpacity(0.5),
      );
    }
    if (widget.item.imageUrl.length < 5) {
      return Center(
        child: Text(widget.item.imageUrl, style: const TextStyle(fontSize: 40)),
      );
    }
    return Image.network(
      widget.item.imageUrl,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) => Icon(
        AppTheme.getIconForItem(widget.item.name, widget.item.category),
        size: 50,
        color: AppColors.accentGold.withOpacity(0.3),
      ),
    );
  }
}
