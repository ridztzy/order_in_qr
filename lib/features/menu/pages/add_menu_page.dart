import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/common/widgets/app_button.dart';
import '../../../core/common/widgets/app_text_field.dart';
import '../../../core/theme/app_pallete.dart';
import '../../../core/utils/validators.dart';
import '../controllers/menu_controller.dart';

class AddMenuPage extends ConsumerStatefulWidget {
  const AddMenuPage({super.key});

  @override
  ConsumerState<AddMenuPage> createState() => _AddMenuPageState();
}

class _AddMenuPageState extends ConsumerState<AddMenuPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  File? _selectedImage;
  String? _selectedCategory;
  bool _isAvailable = true;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
    });
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ref
          .read(menuControllerProvider.notifier)
          .addMenu(
            name: _nameController.text,
            price: _priceController.text,
            description: _descController.text,
            category: _selectedCategory,
            image: _selectedImage,
            isAvailable: _isAvailable,
            context: context,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(menuControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: AppBar(
        title: Text(
          "Tambah Menu Baru",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppPallete.getTextPrimary(context),
          ),
        ),
        backgroundColor: AppPallete.getCardColor(context),
        elevation: 1,
        iconTheme: IconThemeData(color: AppPallete.getTextPrimary(context)),
        foregroundColor: AppPallete.getTextPrimary(context),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Informasi Menu",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "Lengkapi detail menu di bawah",
                style: TextStyle(
                  fontSize: 12,
                  color: AppPallete.getTextSecondary(context),
                ),
              ),
              const SizedBox(height: 20),

              GestureDetector(
                onTap: _pickImage,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[800]
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppPallete.greenPrimary.withOpacity(0.3),
                      width: 2,
                      style: _selectedImage == null
                          ? BorderStyle.solid
                          : BorderStyle.none,
                    ),
                    image: _selectedImage != null
                        ? DecorationImage(
                            image: FileImage(_selectedImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _selectedImage == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppPallete.greenPrimary.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.add_a_photo,
                                size: 30,
                                color: AppPallete.greenPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              "Upload Foto Menu",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppPallete.getTextPrimary(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Tap untuk pilih gambar",
                              style: TextStyle(
                                fontSize: 12,
                                color: AppPallete.getTextSecondary(context),
                              ),
                            ),
                          ],
                        )
                      : Stack(
                          children: [
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.file(
                                  _selectedImage!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: GestureDetector(
                                onTap: _removeImage,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 20),

              AppTextField(
                hintText: "Nama Menu",
                controller: _nameController,
                validator: Validators.required,
                label: "Nama Menu *",
                prefixIcon: Icons.restaurant_menu,
              ),
              const SizedBox(height: 16),
              AppTextField(
                hintText: "Rp 15.000",
                controller: _priceController,
                keyboardType: TextInputType.number,
                validator: Validators.required,
                label: "Harga *",
                prefixIcon: Icons.attach_money,
              ),
              const SizedBox(height: 16),

              Text(
                "Kategori",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppPallete.getTextPrimary(context),
                ),
              ),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[800]
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16),
                  ),
                  hint: Text(
                    "Pilih kategori (opsional)",
                    style: TextStyle(
                      color: AppPallete.getTextSecondary(context),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Makanan', child: Text('Makanan')),
                    DropdownMenuItem(value: 'Minuman', child: Text('Minuman')),
                    DropdownMenuItem(value: 'Dessert', child: Text('Dessert')),
                    DropdownMenuItem(value: 'Snack', child: Text('Snack')),
                  ],
                  onChanged: (v) => setState(() => _selectedCategory = v),
                  dropdownColor: AppPallete.getCardColor(context),
                  icon: Icon(
                    Icons.arrow_drop_down,
                    color: AppPallete.greenPrimary,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[800]
                      : Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.inventory,
                          color: AppPallete.getTextPrimary(context),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Status Ketersediaan",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppPallete.getTextPrimary(context),
                              ),
                            ),
                            Text(
                              _isAvailable
                                  ? "Menu aktif dijual"
                                  : "Menu tidak dijual",
                              style: TextStyle(
                                fontSize: 12,
                                color: AppPallete.getTextSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Switch(
                      value: _isAvailable,
                      onChanged: (value) =>
                          setState(() => _isAvailable = value),
                      activeColor: AppPallete.greenPrimary,
                      activeTrackColor: AppPallete.greenPrimary.withOpacity(
                        0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              AppTextField(
                hintText: "Deskripsi menu (opsional)",
                controller: _descController,
                label: "Deskripsi",
                maxLines: 4,
              ),
              const SizedBox(height: 30),

              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppPallete.greenPrimary.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: AppButton(
                    text: "Simpan Menu",
                    isLoading: isLoading,
                    onPressed: _submit,
                    backgroundColor: AppPallete.greenPrimary,
                    textColor: Colors.white,
                    height: 50,
                  ),
                ),
              ),

              if (isLoading)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info,
                        size: 14,
                        color: AppPallete.getTextSecondary(context),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Menyimpan menu...",
                        style: TextStyle(
                          fontSize: 12,
                          color: AppPallete.getTextSecondary(context),
                        ),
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

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
