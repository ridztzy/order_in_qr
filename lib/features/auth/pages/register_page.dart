import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/common/widgets/app_button.dart';
import '../../../core/common/widgets/app_text_field.dart';
import '../../../core/utils/validators.dart';
import '../controllers/auth_controller.dart';
import '../../../core/theme/app_pallete.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _restoNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _restoNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRegister() {
    if (_formKey.currentState!.validate()) {
      ref
          .read(authControllerProvider.notifier)
          .register(
            email: _emailController.text,
            password: _passwordController.text,
            ownerName: _nameController.text,
            restaurantName: _restoNameController.text,
            context: context,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(authControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: AppPallete.getBackground(context),
      appBar: AppBar(title: const Text('Daftar Partner Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Mulai Bisnis Digitalmu',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              const Text('Isi data restoran dan pemilik dengan benar.'),
              const SizedBox(height: 25),

              AppTextField(
                hintText: 'Nama Lengkap Pemilik',
                controller: _nameController,
                validator: Validators.required,
              ),
              const SizedBox(height: 15),

              AppTextField(
                hintText: 'Nama Restoran (Contoh: Seblak Judes)',
                controller: _restoNameController,
                validator: Validators.required,
              ),
              const SizedBox(height: 15),

              AppTextField(
                hintText: 'Email Login',
                controller: _emailController,
                validator: Validators.email,
              ),
              const SizedBox(height: 15),

              AppTextField(
                hintText: 'Password',
                controller: _passwordController,
                isObscure: true,
                validator: (val) => Validators.minLength(val, 6),
              ),
              const SizedBox(height: 30),

              AppButton(
                text: 'Daftarkan Restoran',
                isLoading: isLoading,
                onPressed: _onRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
