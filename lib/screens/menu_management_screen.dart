import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/gestures.dart';
import '../utils/theme.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  final _supabase = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedFilterCategory = 'All';
  String _selectedCategory = 'Main';
  String _selectedStation = 'Kitchen';

  final List<String> _stations = ['Kitchen', 'Bar', 'Grill', 'Pizza Oven'];

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addMenuItem() async {
    if (_formKey.currentState!.validate()) {
      try {
        await _supabase.from('menu_items').insert({
          'name': _nameController.text.trim(),
          'price': double.parse(_priceController.text.trim()),
          'description': _descriptionController.text.trim(),
          'category_name': _selectedCategory,
          'station': _selectedStation.toLowerCase(),
          'image_url':
              'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=500&auto=format&fit=crop&q=60',
        });
        _resetForm();
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Product added!')));
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _updateMenuItem(String id) async {
    if (_formKey.currentState!.validate()) {
      try {
        await _supabase
            .from('menu_items')
            .update({
              'name': _nameController.text.trim(),
              'price': double.parse(_priceController.text.trim()),
              'description': _descriptionController.text.trim(),
              'category_name': _selectedCategory,
              'station': _selectedStation.toLowerCase(),
            })
            .eq('id', id);
        _resetForm();
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Product updated!')));
      } catch (e) {
        if (mounted)
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _deleteMenuItem(String id) async {
    try {
      await _supabase.from('menu_items').delete().eq('id', id);
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Product deleted!')));
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _resetForm() {
    _nameController.clear();
    _priceController.clear();
    _descriptionController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MENU MANAGEMENT',
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    'Add or update your restaurant offerings',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.4),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddProductDialog(context),
                icon: const Icon(Icons.add, color: Colors.black),
                label: const Text(
                  'ADD NEW PRODUCT',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentGold,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: _supabase
                .from('categories')
                .stream(primaryKey: ['id'])
                .order('name'),
            builder: (context, snapshot) {
              final cats =
                  snapshot.data?.map((e) => e['name'].toString()).toList() ??
                  [];
              return _buildFilterTabs(cats);
            },
          ),
          const SizedBox(height: 20),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _supabase
                  .from('menu_items')
                  .stream(primaryKey: ['id'])
                  .order('name'),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                var items = snapshot.data ?? [];

                if (_selectedFilterCategory != 'All') {
                  items = items
                      .where(
                        (i) => i['category_name'] == _selectedFilterCategory,
                      )
                      .toList();
                }

                if (items.isEmpty)
                  return const Center(
                    child: Text('No items found in this category.'),
                  );

                return Container(
                  decoration: AppTheme.glassDecoration,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: items.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: Colors.white10),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            AppTheme.getIconForItem(
                              item['name'],
                              item['category_name'] ?? 'Main',
                            ),
                            color: AppColors.accentGold,
                          ),
                        ),
                        title: Text(
                          item['name'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${item['category_name']} • ${item['station'].toString().toUpperCase()}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 12,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${item['price']} DH',
                              style: GoogleFonts.poppins(
                                color: AppColors.accentGold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(width: 20),
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.white30,
                                size: 20,
                              ),
                              onPressed: () =>
                                  _showAddProductDialog(context, item: item),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                              onPressed: () => _confirmDelete(context, item),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(List<String> dynamicCategories) {
    final filters = ['All', ...dynamicCategories];
    return SizedBox(
      height: 50,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
        ),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          itemCount: filters.length,
          itemBuilder: (context, index) {
            final cat = filters[index];
            final isSelected = _selectedFilterCategory == cat;
            return GestureDetector(
              onTap: () => setState(() => _selectedFilterCategory = cat),
              child: Container(
                margin: const EdgeInsets.only(right: 15, bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 25),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.accentGold
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.accentGold.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),

                alignment: Alignment.center,
                child: Text(
                  cat.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? Colors.black : Colors.white60,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          'DELETE PRODUCT?',
          style: GoogleFonts.poppins(color: Colors.redAccent),
        ),
        content: Text('Are you sure you want to delete ${item['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              _deleteMenuItem(item['id'].toString());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog(
    BuildContext context, {
    Map<String, dynamic>? item,
  }) {
    if (item != null) {
      _nameController.text = item['name'];
      _priceController.text = item['price'].toString();
      _descriptionController.text = item['description'] ?? '';
      _selectedCategory = item['category_name'] ?? 'Main';
      _selectedStation = (item['station'] ?? 'Kitchen').toString().capitalize();
    } else {
      _resetForm();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Text(
          item == null ? 'ADD NEW PRODUCT' : 'EDIT PRODUCT',
          style: GoogleFonts.poppins(color: AppColors.accentGold),
        ),
        content: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _supabase
              .from('categories')
              .stream(primaryKey: ['id'])
              .order('name'),
          builder: (context, snapshot) {
            final categories =
                snapshot.data?.map((e) => e['name'].toString()).toList() ??
                ['Main'];
            if (!_categories_contains(_selectedCategory, categories)) {
              _selectedCategory = categories.first;
            }

            return SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTextField(
                      _nameController,
                      'Product Name',
                      Icons.fastfood_outlined,
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      _priceController,
                      'Price (DH)',
                      Icons.payments_outlined,
                      isNumber: true,
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(
                      _descriptionController,
                      'Description',
                      Icons.description_outlined,
                      maxLines: 3,
                    ),
                    const SizedBox(height: 15),
                    _buildDropdown(
                      'Category',
                      _selectedCategory,
                      categories,
                      (val) => setState(() => _selectedCategory = val!),
                    ),
                    const SizedBox(height: 15),
                    _buildDropdown(
                      'Station',
                      _selectedStation,
                      _stations,
                      (val) => setState(() => _selectedStation = val!),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: Colors.white24),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (item == null)
                _addMenuItem();
              else
                _updateMenuItem(item['id'].toString());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentGold,
            ),
            child: Text(
              item == null ? 'SAVE PRODUCT' : 'UPDATE PRODUCT',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _categories_contains(String target, List<String> list) {
    return list.contains(target);
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isNumber = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white30),
        prefixIcon: Icon(icon, color: AppColors.accentGold, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white30, fontSize: 12),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(15),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: const Color(0xFF2A2A2A),
              style: const TextStyle(color: Colors.white),
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (this.isEmpty) return this;
    return "${this[0].toUpperCase()}${this.substring(1).toLowerCase()}";
  }
}
