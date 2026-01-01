import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_pallete.dart';
import '../../../core/utils/show_snackbar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.name,
    required this.email,
    required this.restaurantName,
    required this.restaurantSlug,
  });

  final String name;
  final String email;
  final String restaurantName;
  final String restaurantSlug;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _restaurantNameController = TextEditingController();
  final _restaurantSlugController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.name;
    _emailController.text = widget.email;
    _restaurantNameController.text = widget.restaurantName;
    _restaurantSlugController.text = widget.restaurantSlug;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _restaurantNameController.dispose();
    _restaurantSlugController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: AppBar(
        title: const Text("Profil"),
        foregroundColor: AppPallete.getTextPrimary(context),
        backgroundColor: AppPallete.getCardColor(context),
        elevation: 1,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
        children: [
          _buildHeader(context),
          const SizedBox(height: 16),
          _buildCard(
            context,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(
                    context,
                    controller: _nameController,
                    label: "Nama",
                    icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Nama wajib diisi";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    context,
                    controller: _emailController,
                    label: "Email",
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Email wajib diisi";
                      }
                      if (!value.contains('@')) {
                        return "Email tidak valid";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    context,
                    controller: _restaurantNameController,
                    label: "Nama Restoran",
                    icon: Icons.store_outlined,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Nama restoran wajib diisi";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    context,
                    controller: _restaurantSlugController,
                    label: "Slug Restoran",
                    icon: Icons.link_outlined,
                    helper: "Contoh: warung-kita",
                    onChanged: (value) {
                      if (value.contains(' ')) {
                        _restaurantSlugController.text = _slugify(value);
                        _restaurantSlugController.selection =
                            TextSelection.fromPosition(
                              TextPosition(
                                offset: _restaurantSlugController.text.length,
                              ),
                            );
                      }
                    },
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Slug wajib diisi";
                      }
                      if (value.contains(' ')) {
                        return "Slug tidak boleh ada spasi";
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveProfile,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save, color: Colors.white),
              label: Text(
                _isSaving ? "Menyimpan..." : "Simpan Profil",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppPallete.greenPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return _buildCard(
      context,
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppPallete.greenPrimary.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              size: 30,
              color: AppPallete.greenPrimary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppPallete.getTextPrimary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.email,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppPallete.getTextSecondary(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              showSnackBar(context, "Fitur ubah foto akan segera hadir");
            },
            child: const Text("Ubah Foto"),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPallete.getCardColor(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(
              Theme.of(context).brightness == Brightness.dark ? 0.12 : 0.05,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppPallete.greenPrimary.withOpacity(0.08)),
      ),
      child: child,
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? helper,
    TextInputType? keyboardType,
    ValueChanged<String>? onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        prefixIcon: Icon(icon, color: AppPallete.greenPrimary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user == null) {
        throw "User tidak login";
      }

      final restaurantId = await _getRestaurantId(supabase, user.id);
      final newName = _nameController.text.trim();
      final newEmail = _emailController.text.trim();
      final newRestaurantName = _restaurantNameController.text.trim();
      final newRestaurantSlug = _slugify(_restaurantSlugController.text.trim());

      await supabase.from('users').update({'name': newName}).eq('id', user.id);
      await supabase
          .from('restaurants')
          .update({'name': newRestaurantName, 'slug': newRestaurantSlug})
          .eq('id', restaurantId);

      if (newEmail != widget.email) {
        await supabase.auth.updateUser(UserAttributes(email: newEmail));
      }

      if (mounted) {
        showSnackBar(context, "Profil berhasil diperbarui");
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        showSnackBar(context, "Gagal simpan profil: $e", isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<String> _getRestaurantId(SupabaseClient client, String userId) async {
    final data = await client
        .from('users')
        .select('restaurant_id')
        .eq('id', userId)
        .single();
    return data['restaurant_id'] as String;
  }

  String _slugify(String input) {
    return input
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'[^a-z0-9-]'), '');
  }
}
