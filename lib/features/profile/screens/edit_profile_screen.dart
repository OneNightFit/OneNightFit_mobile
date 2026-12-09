import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/features/auth/widgets/auth_widget.dart';
import 'package:onenightfit_mobile/features/profile/models/profile_model.dart';
import 'package:onenightfit_mobile/features/profile/services/profile_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cityController;
  late final TextEditingController _bioController;
  late final TextEditingController _shopNameController;
  late final TextEditingController _shopDescController;
  late final TextEditingController _heightController;
  late final TextEditingController _chestController;
  late final TextEditingController _waistController;

  String _selectedSize = '';
  Set<String> _selectedStyles = {};
  bool _isSaving = false;

  static const List<String> _sizeOptions = ['', 'XS', 'S', 'M', 'L', 'XL', 'XXL'];
  static const Map<String, String> _styleChoices = {
      'elegant': 'Elegant',
      'minimalist': 'Minimalist',
      'vintage': 'Vintage',
      'streetwear': 'Streetwear',
      'classic': 'Classic',
    };

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _firstNameController = TextEditingController(text: p.firstName);
    _lastNameController = TextEditingController(text: p.lastName);
    _phoneController = TextEditingController(text: p.phoneNumber);
    _cityController = TextEditingController(text: p.city);
    _bioController = TextEditingController(text: p.bio);
    _shopNameController = TextEditingController(text: p.shopName);
    _shopDescController = TextEditingController(text: p.shopDescription);
    _heightController = TextEditingController(
      text: p.heightCm != null ? '${p.heightCm}' : '',
    );
    _chestController = TextEditingController(
      text: p.chestCm != null ? '${p.chestCm}' : '',
    );
    _waistController = TextEditingController(
      text: p.waistCm != null ? '${p.waistCm}' : '',
    );

    final normalizedSize = p.clothingSize.toUpperCase();
    _selectedSize = _sizeOptions.contains(normalizedSize) ? normalizedSize : '';

    _selectedStyles = p.resolvedStyles
        .map((s) => s.toLowerCase())
        .where((s) => _styleChoices.containsKey(s))
        .toSet();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    _shopNameController.dispose();
    _shopDescController.dispose();
    _heightController.dispose();
    _chestController.dispose();
    _waistController.dispose();
    super.dispose();
  }

  int? _parseOptionalInt(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final payload = <String, dynamic>{
        'first_name': _firstNameController.text.trim(),
        'last_name': _lastNameController.text.trim(),
        'phone_number': _phoneController.text.trim(),
        'city': _cityController.text.trim(),
        'bio': _bioController.text.trim(),
      };

      if (widget.profile.isSeller) {
        payload['shop_name'] = _shopNameController.text.trim();
        payload['shop_description'] = _shopDescController.text.trim();
      } else {
        payload['clothing_size'] = _selectedSize;
        payload['height_cm'] = _parseOptionalInt(_heightController.text);
        payload['chest_cm'] = _parseOptionalInt(_chestController.text);
        payload['waist_cm'] = _parseOptionalInt(_waistController.text);
        payload['favorite_style'] = _selectedStyles.join(', ');
        payload['favorite_styles'] = _selectedStyles.toList();
      }

      await ProfileService.updateProfile(payload);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.primary600),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'), backgroundColor: AppColors.primary600),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSeller = widget.profile.isSeller;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'Edit ',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    OnfGradientText(
                      'Profile',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                OnfPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _firstNameController,
                              decoration: const InputDecoration(
                                labelText: 'First name',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _lastNameController,
                              decoration: const InputDecoration(
                                labelText: 'Last name',
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (isSeller) ...[
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _shopNameController,
                          decoration: const InputDecoration(
                            labelText: 'Shop name *',
                          ),
                          validator: (v) {
                            if (isSeller && (v == null || v.trim().isEmpty)) {
                              return 'Shop name is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _shopDescController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'About the shop',
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: isSeller ? 'Phone / WhatsApp' : 'Phone',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _cityController,
                        decoration: InputDecoration(
                          labelText: isSeller ? 'Location / City' : 'City',
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _bioController,
                        maxLines: 2,
                        decoration: const InputDecoration(labelText: 'Bio'),
                      ),
                    ],
                  ),
                ),
                if (!isSeller) ...[
                  const SizedBox(height: 16),
                  OnfPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fit & Measurements',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary100,
                          ),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedSize,
                          dropdownColor: AppColors.primary900,
                          decoration: const InputDecoration(
                            labelText: 'Clothing Size',
                          ),
                          items: _sizeOptions.map((size) {
                            return DropdownMenuItem(
                              value: size,
                              child: Text(size.isEmpty ? 'Not specified' : size),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => _selectedSize = val ?? ''),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _heightController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Height (cm)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _chestController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Chest (cm)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _waistController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Waist (cm)',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Favorite Style',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.secondary100,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _styleChoices.entries.map((entry) {
                            final isSelected = _selectedStyles.contains(entry.key);
                            return FilterChip(
                              label: Text(entry.value),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedStyles.add(entry.key);
                                  } else {
                                    _selectedStyles.remove(entry.key);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                OnfGradientButton(
                  label: 'Save Changes',
                  isLoading: _isSaving,
                  onPressed: _handleSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}