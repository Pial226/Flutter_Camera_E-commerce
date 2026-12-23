import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? productToEdit;
  const AddEditProductScreen({super.key, this.productToEdit});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _brandController;
  late TextEditingController _priceController;
  late TextEditingController _oldPriceController;
  late TextEditingController _stockController;
  late TextEditingController _specsController;
  late TextEditingController _imageUrlController;
  late TextEditingController _descriptionController;

  String _selectedCategory = 'Cameras';
  bool _isLoading = false;
  final ProductService _productService = ProductService();
  final AuthService _authService = AuthService();

  final List<String> _categories = [
    'Cameras',
    'Lenses',
    'Tripods',
    'Lighting',
    'Accessories'
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.productToEdit;
    _nameController = TextEditingController(text: p?.name ?? '');
    _brandController = TextEditingController(text: p?.brand ?? '');
    _priceController = TextEditingController(text: p != null ? p.price.toInt().toString() : '');
    _oldPriceController = TextEditingController(text: p != null && p.oldPrice > 0 ? p.oldPrice.toInt().toString() : '');
    _stockController = TextEditingController(text: p != null ? p.stock.toString() : '10');
    _specsController = TextEditingController(text: p != null ? p.specs.join(', ') : '');
    _imageUrlController = TextEditingController(
      text: p?.imageUrl ?? 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?q=80&w=600',
    );
    _descriptionController = TextEditingController(text: p?.description ?? '');

    if (p != null && _categories.contains(p.category)) {
      _selectedCategory = p.category;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _oldPriceController.dispose();
    _stockController.dispose();
    _specsController.dispose();
    _imageUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final currentUserId = _authService.currentUser?.uid ?? 'admin';
      final specsList = _specsController.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      if (widget.productToEdit != null) {
        // Update existing product
        ProductModel updated = ProductModel(
          id: widget.productToEdit!.id,
          name: _nameController.text.trim(),
          brand: _brandController.text.trim(),
          category: _selectedCategory,
          price: double.parse(_priceController.text.trim()),
          oldPrice: double.tryParse(_oldPriceController.text.trim()) ?? 0.0,
          description: _descriptionController.text.trim(),
          imageUrl: _imageUrlController.text.trim(),
          specs: specsList,
          stock: int.tryParse(_stockController.text.trim()) ?? 1,
          sellerId: currentUserId,
        );

        await _productService.updateProduct(updated);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Create new product
        ProductModel newProd = ProductModel(
          id: '',
          name: _nameController.text.trim(),
          brand: _brandController.text.trim(),
          category: _selectedCategory,
          price: double.parse(_priceController.text.trim()),
          oldPrice: double.tryParse(_oldPriceController.text.trim()) ?? 0.0,
          description: _descriptionController.text.trim(),
          imageUrl: _imageUrlController.text.trim(),
          specs: specsList,
          stock: int.tryParse(_stockController.text.trim()) ?? 1,
          sellerId: currentUserId,
        );

        await _productService.addProduct(newProd);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera/Product listed for sale successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save product: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.productToEdit != null;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: Text(
          isEditing ? 'Edit Product' : 'Add Camera / Product',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Image Preview
              Center(
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF333333)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      _imageUrlController.text,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, color: Color(0xFFFF6600), size: 36),
                            SizedBox(height: 6),
                            Text(
                              'Camera Photo',
                              style: TextStyle(color: Colors.grey, fontSize: 11),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Product Name Field
              _buildTextField(
                controller: _nameController,
                label: 'Product Name',
                hint: 'e.g. Sony A6700',
                validator: (val) => val == null || val.isEmpty ? 'Enter product name' : null,
              ),
              const SizedBox(height: 14),

              // Brand Field
              _buildTextField(
                controller: _brandController,
                label: 'Brand',
                hint: 'e.g. Sony, Canon, Nikon',
                validator: (val) => val == null || val.isEmpty ? 'Enter brand name' : null,
              ),
              const SizedBox(height: 14),

              // Category Dropdown Field
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Category',
                    style: TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF333333)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        dropdownColor: const Color(0xFF1E1E1E),
                        isExpanded: true,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        items: _categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCategory = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Price & Old Price Row
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _priceController,
                      label: 'Price (৳)',
                      hint: '85000',
                      keyboardType: TextInputType.number,
                      validator: (val) => val == null || val.isEmpty ? 'Enter price' : null,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildTextField(
                      controller: _oldPriceController,
                      label: 'Old Price (৳)',
                      hint: '100000',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Stock & Specs
              Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: _buildTextField(
                      controller: _stockController,
                      label: 'Stock Quantity',
                      hint: '10',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildTextField(
                      controller: _specsController,
                      label: 'Specs (comma separated)',
                      hint: '24MP APS-C, 4K 60fps',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Image URL Field
              _buildTextField(
                controller: _imageUrlController,
                label: 'Image URL',
                hint: 'https://...',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),

              // Description Field
              _buildTextField(
                controller: _descriptionController,
                label: 'Description',
                hint: 'Enter detailed camera specification or features...',
                maxLines: 3,
              ),
              const SizedBox(height: 28),

              // Save Product Button
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6600),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text(
                          isEditing ? 'Update Product' : 'Save Product',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 13, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          validator: validator,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFF1E1E1E),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF333333)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF333333)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFFF6600), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
