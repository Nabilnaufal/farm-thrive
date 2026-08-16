import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../home/widgets/home_shared_widgets.dart';
import '../controllers/auth_controller.dart';

class AuthView extends GetView<AuthController> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF6),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Obx(
                () => Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _Brand(),
                      const SizedBox(height: 42),
                      Text(
                        controller.isRegistering.value
                            ? 'Buat akun Anda'
                            : 'Selamat datang kembali',
                        style: const TextStyle(
                          color: homeInk,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Simpan riwayat lahan dan pengukuran Anda dengan aman.',
                        style: TextStyle(color: homeMuted, height: 1.4),
                      ),
                      const SizedBox(height: 28),
                      if (controller.isRegistering.value) ...[
                        _AuthTextField(
                          controller: controller.nameController,
                          label: 'Nama',
                          icon: Icons.person_outline_rounded,
                          validator: (value) =>
                              value == null || value.trim().length < 2
                              ? 'Masukkan nama minimal 2 karakter.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                      ],
                      _AuthTextField(
                        controller: controller.emailController,
                        label: 'Email',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) =>
                            value == null || !value.contains('@')
                            ? 'Masukkan alamat email yang valid.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      _AuthTextField(
                        controller: controller.passwordController,
                        label: 'Kata sandi',
                        icon: Icons.lock_outline_rounded,
                        obscureText: controller.obscurePassword.value,
                        suffixIcon: IconButton(
                          onPressed: controller.obscurePassword.toggle,
                          icon: Icon(
                            controller.obscurePassword.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                        validator: (value) => value == null || value.length < 8
                            ? 'Kata sandi minimal 8 karakter.'
                            : null,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : () => controller.submit(),
                          icon: controller.isSubmitting.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  controller.isRegistering.value
                                      ? Icons.person_add_alt_1_rounded
                                      : Icons.login_rounded,
                                ),
                          label: Text(
                            controller.isRegistering.value ? 'Daftar' : 'Masuk',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: homeGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.center,
                        child: TextButton(
                          onPressed: controller.isSubmitting.value
                              ? null
                              : controller.toggleMode,
                          child: Text(
                            controller.isRegistering.value
                                ? 'Sudah punya akun? Masuk'
                                : 'Belum punya akun? Daftar',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        HomeRoundIcon(
          icon: Icons.eco_rounded,
          color: Colors.white,
          background: homeGreen,
          size: 46,
        ),
        SizedBox(width: 12),
        Text(
          'Farm Thrive',
          style: TextStyle(
            color: homeDeepGreen,
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.validator,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: homeLine),
        ),
      ),
    );
  }
}
