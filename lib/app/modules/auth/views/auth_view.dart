import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
                        controller.isAwaitingEmailVerification.value
                            ? 'Masukkan kode verifikasi'
                            : controller.isRegistering.value
                            ? 'Buat akun Anda'
                            : 'Selamat datang kembali',
                        style: const TextStyle(
                          color: homeInk,
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.isAwaitingEmailVerification.value
                            ? 'Kami mengirim kode 6 digit ke ${controller.emailController.text.trim()}.'
                            : 'Simpan riwayat lahan dan pengukuran Anda dengan aman.',
                        style: const TextStyle(color: homeMuted, height: 1.4),
                      ),
                      const SizedBox(height: 28),
                      if (controller.isAwaitingEmailVerification.value) ...[
                        TextFormField(
                          controller: controller.otpController,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: homeInk,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 10,
                          ),
                          validator: (value) =>
                              value == null || value.length != 6
                              ? 'Masukkan 6 digit kode verifikasi.'
                              : null,
                          decoration: InputDecoration(
                            labelText: 'Kode verifikasi',
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(color: homeLine),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Kode hanya berlaku dalam waktu terbatas. Periksa folder Spam bila email belum terlihat.',
                          style: TextStyle(
                            color: homeMuted,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ] else ...[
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
                          validator: (value) =>
                              value == null || value.length < 8
                              ? 'Kata sandi minimal 8 karakter.'
                              : null,
                        ),
                      ],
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
                                  controller.isAwaitingEmailVerification.value
                                      ? Icons.verified_user_rounded
                                      : controller.isRegistering.value
                                      ? Icons.person_add_alt_1_rounded
                                      : Icons.login_rounded,
                                ),
                          label: Text(
                            controller.isAwaitingEmailVerification.value
                                ? 'Verifikasi dan masuk'
                                : controller.isRegistering.value
                                ? 'Daftar'
                                : 'Masuk',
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
                      if (controller.isAwaitingEmailVerification.value)
                        Align(
                          alignment: Alignment.center,
                          child: TextButton(
                            onPressed: controller.isSubmitting.value
                                ? null
                                : controller.returnToRegistration,
                            child: const Text(
                              'Ubah email atau kembali ke daftar',
                            ),
                          ),
                        )
                      else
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
