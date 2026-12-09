import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:onenightfit_mobile/features/catalog/models/product_model.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';

class ProductFormResult {
  const ProductFormResult({required this.product, this.image});

  final Product product;
  final XFile? image;
}

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.initialProduct});

  final Product? initialProduct;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  XFile? _pickedImage;
  Uint8List? _pickedImageBytes;
  String? _imageError;
  String? _imageSource;
  String _category = 'women_clothing';
  String _size = 'S';

  static const int _maxImageSize = 5 * 1024 * 1024;

  @override
  void initState() {
    super.initState();
    final product = widget.initialProduct;
    if (product == null) return;

    _nameController.text = product.name;
    _descriptionController.text = product.description;
    _priceController.text = product.price.toStringAsFixed(0);
    _imageSource = product.imageSource;
    _imageController.text = product.imageUrl;
    _category = product.categoryCode;
    if (productSizes.contains(product.size)) _size = product.size;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveProduct() {
    if (!_formKey.currentState!.validate()) return;
    if (_imageError != null) return;

    final initialProduct = widget.initialProduct;
    final product = Product(
      id:
          initialProduct?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      seller: initialProduct?.seller ?? '',
      description: _descriptionController.text.trim(),
      category: categoryLabel(_category),
      categoryCode: _category,
      size: _size,
      price: double.parse(_priceController.text.trim()),
      rating: initialProduct?.rating ?? 5.0,
      imageUrl: _imageController.text.trim(),
      imageSource:
          _imageSource ?? (_imageController.text.trim().isEmpty ? null : 'url'),
      reviewCount: initialProduct?.reviewCount ?? 0,
      isWishlisted: initialProduct?.isWishlisted ?? false,
      isOwner: initialProduct?.isOwner ?? false,
    );
    Navigator.of(context)
        .pop(ProductFormResult(product: product, image: _pickedImage));
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null || !mounted) return;

      final name = picked.name.toLowerCase();
      final isSupportedType =
          name.endsWith('.jpg') ||
          name.endsWith('.jpeg') ||
          name.endsWith('.png');
      if (!isSupportedType) {
        setState(() => _imageError = 'Choose a JPG or PNG image.');
        return;
      }

      if (await picked.length() > _maxImageSize) {
        if (!mounted) return;
        setState(() => _imageError = 'Image size must be 5 MB or less.');
        return;
      }

      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _pickedImage = picked;
        _pickedImageBytes = bytes;
        _imageError = null;
        _imageSource = 'upload';
      });
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not select image. $error')));
    }
  }

  InputDecoration _decoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.primary100),
    filled: true,
    fillColor: AppColors.primary850,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary700),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary700),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary300, width: 1.5),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary900,
      appBar: AppBar(
        title: Text(
          widget.initialProduct == null ? 'Add Product' : 'Edit Product',
        ),
        backgroundColor: AppColors.primary800,
        foregroundColor: AppColors.primary0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Text(
                widget.initialProduct == null
                    ? 'Add a new piece'
                    : 'Edit this piece',
                style: TextStyle(
                  color: AppColors.primary0,
                  fontFamily: 'InstrumentSerif',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                widget.initialProduct == null
                    ? 'Add the details to list it in your catalog.'
                    : 'Update the details for this product.',
                style: TextStyle(color: AppColors.primary100, fontSize: 14),
              ),
              // === Form Fields ===
              // --- Name
              const SizedBox(height: 25),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(color: AppColors.primary0),
                decoration: _decoration('Product name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a product name'
                    : null,
              ),
              // --- Description
              const SizedBox(height: 15),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(color: AppColors.primary0),
                decoration: _decoration('Product description'),
                maxLines: 3,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a product description'
                    : null,
              ),
              // --- Seller
              // Seller is supplied by the authenticated user's username.
              // Category
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                initialValue: _category,
                dropdownColor: AppColors.primary850,
                style: const TextStyle(color: AppColors.primary0),
                decoration: _decoration('Category'),
                items: productCategories
                    .where((category) => category != 'All')
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(
                          categoryLabel(category),
                          style: const TextStyle(color: AppColors.primary0),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              // --- Size
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                initialValue: _size,
                dropdownColor: AppColors.primary850,
                style: const TextStyle(color: AppColors.primary0),
                decoration: _decoration('Size'),
                items: productSizes
                    .map(
                      (size) => DropdownMenuItem(
                        value: size,
                        child: Text(
                          size,
                          style: const TextStyle(color: AppColors.primary0),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _size = value);
                },
              ),
              // --- Price
              const SizedBox(height: 15),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(color: AppColors.primary0),
                decoration: _decoration('Price (IDR)'),
                validator: (value) {
                  final price = int.tryParse(value ?? '');
                  if (price == null || price <= 0) return 'Enter a valid price';
                  return null;
                },
              ),
              // --- Image URL
              const SizedBox(height: 15),
              TextFormField(
                controller: _imageController,
                keyboardType: TextInputType.url,
                style: const TextStyle(color: AppColors.primary0),
                decoration: _decoration('Product photo URL (optional)'),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return null;
                  final uri = Uri.tryParse(text);
                  if (uri == null ||
                      !uri.hasAuthority ||
                      uri.host.isEmpty ||
                      !{'http', 'https'}.contains(uri.scheme.toLowerCase())) {
                    return 'Enter an HTTP or HTTPS image URL.';
                  }
                  return null;
                },
                onChanged: (_) {
                  setState(() {
                    _imageSource = 'url';
                    _pickedImage = null;
                    _pickedImageBytes = null;
                    _imageError = null;
                  });
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickImage,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary100,
                  side: const BorderSide(color: AppColors.primary700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.upload_file_rounded),
                label: Text(
                  _pickedImage == null
                      ? 'Choose image from device'
                      : 'Change selected image',
                ),
              ),
              if (_pickedImage != null) ...[
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(
                    _pickedImageBytes!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _pickedImage!.name,
                  style: const TextStyle(
                    color: AppColors.primary100,
                    fontSize: 12,
                  ),
                ),
              ],
              if (_imageError != null) ...[
                const SizedBox(height: 4),
                Text(
                  _imageError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              const Text(
                'Upload a JPG or PNG image up to 5 MB.',
                style: TextStyle(color: AppColors.primary100, fontSize: 12),
              ),
              // === End of Form Fields ===

              // === Save Button ===
              const SizedBox(height: 27),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _saveProduct,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary700,
                    foregroundColor: AppColors.primary0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: Icon(
                    widget.initialProduct == null
                        ? Icons.add_rounded
                        : Icons.save_outlined,
                  ),
                  label: Text(
                    widget.initialProduct == null
                        ? 'Save Product'
                        : 'Save changes',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
