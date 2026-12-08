import 'dart:typed_data';

import 'package:onenightfit_mobile/widgets/gradient_button.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:onenightfit_mobile/widgets/left_drawer.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/features/inspo/models/inspo_model.dart';
import 'package:onenightfit_mobile/features/inspo/services/inspo_services.dart';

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

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _title = "";
      _caption = "";
      _hashtags = "";
      _selectedCategories.clear();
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
      if (!formValid || (!_isEdit && _image == null) || _imageError != null)
      {
      return;
    }
    if (!AuthService.isLoggedIn) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kamu harus login dulu.')));
      return;
    }

    try {
      await InspoService().createPost(
        title: _title,
        caption: _caption,
        hashtags: _hashtags,
        categories: _selectedCategories.toList(),
        image: _image!,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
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
        );
      } else {
        await InspoService().createPost(
          title: _title,
          caption: _caption,
          hashtags: _hashtags,
          categories: _selectedCategories.toList(),
          image: _image!,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _resetForm();
      Navigator.pop(context, true);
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
    if (!_isEdit) _resetForm();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEdit ? 'Edit Inspo' : 'Upload Inspo',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                    return FilterChip(
                      label: Text(
                        c,
                        style: TextStyle(
                          color: _selectedCategories.contains(c)
                              ? AppColors.purple8
                              : AppColors.orange0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      selected: _selectedCategories.contains(c),
                      showCheckmark: true,
                      checkmarkColor: AppColors.purple8,
                      backgroundColor: Colors.transparent,
                      selectedColor: AppColors.orange0,
                      side: const BorderSide(color: AppColors.purple2),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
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

              // Simpan
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GradientButton(
                    label: _isEdit ? 'Simpan Perubahan' : 'Save',
                    onPressed: _submit,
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
