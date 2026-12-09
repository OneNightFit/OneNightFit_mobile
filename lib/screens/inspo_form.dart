import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/models/onf_product_model.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';
import 'package:onenightfit_mobile/features/inspo/widgets/product_picker_dialog.dart';
import 'package:onenightfit_mobile/widgets/gradient_button.dart';
import 'package:onenightfit_mobile/widgets/left_drawer.dart';

class InspoFormPage extends StatefulWidget {
  final InspoPost? post;

  const InspoFormPage({super.key, this.post});

  @override
  State<InspoFormPage> createState() => _InspoFormPageState();
}

class _InspoFormPageState extends State<InspoFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = "";
  String _caption = "";
  String _hashtags = "";
  final Set<String> _selectedCategories = {};

  // Tag produk ONF (opsional, maks. 10)
  final List<OnfProduct> _taggedProducts = [];
  bool _productsTouched = false;
  static const int _maxProducts = 10;

  bool get _isEdit => widget.post != null;

  @override
  void initState() {
    super.initState();
    final p = widget.post;
    if (p != null) {
      _title = p.title;
      _caption = p.caption;
      _hashtags = p.hashtags.join(', ');
      _selectedCategories.addAll(p.categories);
      _taggedProducts.addAll(p.products);
    }
  }

  XFile? _image;
  Uint8List? _imageBytes;
  String? _imageError;

  final List<String> _categories = ['Women', 'Man', 'Jewelery', 'Electronics'];

  static const int _maxImageSize = 5 * 1024 * 1024;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final name = picked.name.toLowerCase();
    final okType =
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.endsWith('.png');
    final size = await picked.length();

    String? error;
    if (!okType) {
      error = 'Foto harus berformat JPG atau PNG.';
    } else if (size > _maxImageSize) {
      error = 'Ukuran foto maksimal 5 MB.';
    }

    final bytes = error == null ? await picked.readAsBytes() : null;
    setState(() {
      _imageError = error;
      _image = error == null ? picked : null;
      _imageBytes = bytes;
    });
  }

  Future<void> _pickProducts() async {
    final result = await showProductPicker(
      context,
      selected: _taggedProducts,
      maxSelected: _maxProducts,
    );
    if (result == null) return;
    setState(() {
      _taggedProducts
        ..clear()
        ..addAll(result);
      _productsTouched = true;
    });
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _title = "";
      _caption = "";
      _hashtags = "";
      _selectedCategories.clear();
      _taggedProducts.clear();
      _productsTouched = false;
      _image = null;
      _imageBytes = null;
      _imageError = null;
    });
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState!.validate();
    if (!_isEdit && _image == null && _imageError == null) {
      setState(() => _imageError = 'Foto wajib diunggah.');
    }
    if (!formValid || (!_isEdit && _image == null) || _imageError != null) {
      return;
    }

    if (!AuthService.isLoggedIn) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kamu harus login dulu.')));
      return;
    }

    try {
      if (_isEdit) {
        await InspoService().updatePost(
          id: widget.post!.id,
          title: _title,
          caption: _caption,
          hashtags: _hashtags,
          categories: _selectedCategories.toList(),
          image: _image,
          productIds: _productsTouched
              ? _taggedProducts.map((p) => p.id).toList()
              : null,
        );
      } else {
        await InspoService().createPost(
          title: _title,
          caption: _caption,
          hashtags: _hashtags,
          categories: _selectedCategories.toList(),
          image: _image!,
          productIds: _taggedProducts.map((p) => p.id).toList(),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      return;
    }

    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          _isEdit
              ? 'Inspo berhasil diperbarui!'
              : 'Inspo berhasil ditambahkan!',
        ),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (!_isEdit) {
      _resetForm();
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Inspo' : 'Upload Inspo',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: colors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: _isEdit ? null : const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: _pickImage,
                      child: Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _imageError != null
                                ? Colors.red
                                : Colors.grey,
                          ),
                          borderRadius: BorderRadius.circular(5.0),
                        ),
                        child: _imageBytes == null && _isEdit
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(5.0),
                                child: Image.network(
                                  widget.post!.imageUrl,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, e, s) => const Center(
                                    child: Icon(Icons.broken_image_outlined),
                                  ),
                                ),
                              )
                            : _imageBytes == null
                            ? const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add_photo_alternate_outlined,
                                      size: 40,
                                    ),
                                    SizedBox(height: 8),
                                    Text('Pilih foto (JPG/PNG, maks. 5 MB)'),
                                  ],
                                ),
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(5.0),
                                child: Image.memory(
                                  _imageBytes!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                    ),
                    if (_imageError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6.0, left: 4.0),
                        child: Text(
                          _imageError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Judul
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  initialValue: _title,
                  maxLength: 100,
                  decoration: InputDecoration(
                    hintText: "Judul Postingan",
                    labelText: "Judul",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() => _title = value!);
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Judul wajib diisi!";
                    }
                    return null;
                  },
                ),
              ),

              // Caption
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  initialValue: _caption,
                  maxLines: 4,
                  maxLength: 300,
                  decoration: InputDecoration(
                    hintText: "Ceritakan outfit kamu (opsional)",
                    labelText: "Caption",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() => _caption = value!);
                  },
                ),
              ),

              // Kategori
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Text(
                  'Kategori',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Wrap(
                  spacing: 8,
                  children: _categories.map((c) {
                    final selected = _selectedCategories.contains(c);
                    return FilterChip(
                      label: Text(
                        c,
                        style: TextStyle(
                          color: selected
                              ? AppColors.primary800
                              : AppColors.secondary0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      selected: selected,
                      showCheckmark: true,
                      checkmarkColor: AppColors.primary800,
                      backgroundColor: Colors.transparent,
                      selectedColor: AppColors.secondary0,
                      side: const BorderSide(color: AppColors.primary200),
                      onSelected: (value) {
                        setState(() {
                          if (value) {
                            _selectedCategories.add(c);
                          } else {
                            _selectedCategories.remove(c);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),

              // Hashtag
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  initialValue: _hashtags,
                  decoration: InputDecoration(
                    hintText: "Contoh: ootd, formal, y2k",
                    labelText: "Hashtag",
                    helperText: "Pisahkan dengan koma, maksimal 5",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() => _hashtags = value!);
                  },
                ),
              ),

              // Tag Produk ONF
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Text.rich(
                  TextSpan(
                    text: 'Tag Produk ONF ',
                    style: Theme.of(context).textTheme.titleSmall,
                    children: const [
                      TextSpan(
                        text: '(Optional, maks. 10)',
                        style: TextStyle(
                          color: AppColors.neutral400,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _pickProducts,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.secondary0,
                          side: const BorderSide(color: AppColors.secondary0),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          _taggedProducts.isEmpty
                              ? '+ Pilih dari katalog'
                              : '+ Ubah pilihan (${_taggedProducts.length}/$_maxProducts)',
                        ),
                      ),
                    ),
                    if (_taggedProducts.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _taggedProducts.map((p) {
                            return Chip(
                              label: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 180,
                                ),
                                child: Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              deleteIconColor: AppColors.secondary0,
                              onDeleted: () {
                                setState(() {
                                  _taggedProducts.remove(p);
                                  _productsTouched = true;
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),

              // Batal & Posting
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.secondary0,
                        side: const BorderSide(color: AppColors.secondary0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Batal'),
                    ),
                    const SizedBox(width: 12),
                    GradientButton(
                      label: _isEdit ? 'Simpan Perubahan' : 'Posting',
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
