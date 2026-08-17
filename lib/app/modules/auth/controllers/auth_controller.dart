import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_pages.dart';
import '../providers/auth_provider.dart';

class AuthController extends GetxController {
  AuthController({required this.provider});

  final AuthProvider provider;
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isRegistering = false.obs;
  final isSubmitting = false.obs;
  final obscurePassword = true.obs;

  void toggleMode() => isRegistering.toggle();

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    isSubmitting.value = true;
    try {
      final result = await provider.authenticate(
        isRegistering: isRegistering.value,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      if (result.requiresEmailConfirmation) {
        showAppSnackbar(
          'Cek email Anda',
          'Akun berhasil dibuat. Konfirmasi email terlebih dahulu, lalu masuk.',
          tone: AppSnackbarTone.success,
        );
        return;
      }
      Get.offAllNamed(Routes.home);
    } on StateError catch (error) {
      showAppSnackbar(
        'Belum dapat masuk',
        error.message,
        tone: AppSnackbarTone.error,
      );
    } catch (_) {
      showAppSnackbar(
        'Koneksi belum tersedia',
        'Periksa koneksi internet Anda, lalu coba lagi.',
        tone: AppSnackbarTone.error,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
