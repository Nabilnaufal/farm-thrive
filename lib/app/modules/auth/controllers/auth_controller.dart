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
  final otpController = TextEditingController();
  final isRegistering = false.obs;
  final isAwaitingEmailVerification = false.obs;
  final isSubmitting = false.obs;
  final obscurePassword = true.obs;

  void toggleMode() {
    isRegistering.toggle();
    isAwaitingEmailVerification.value = false;
    otpController.clear();
  }

  void returnToRegistration() {
    isAwaitingEmailVerification.value = false;
    otpController.clear();
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    if (isAwaitingEmailVerification.value) {
      await _verifyEmailOtp();
      return;
    }
    isSubmitting.value = true;
    try {
      final result = await provider.authenticate(
        isRegistering: isRegistering.value,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      if (result.requiresEmailConfirmation) {
        _showOtpEntry(
          title: 'Kode verifikasi dikirim',
          message: 'Masukkan kode dari email untuk mengaktifkan akun Anda.',
          tone: AppSnackbarTone.success,
        );
        return;
      }
      Get.offAllNamed(Routes.home);
    } on StateError catch (error) {
      if (isRegistering.value) {
        _showOtpEntry(
          title: 'Periksa email Anda',
          message:
              'Jika kode OTP sudah diterima, masukkan kode tersebut untuk mengaktifkan akun. Jika belum ada, tunggu sebentar lalu daftar kembali.',
          tone: AppSnackbarTone.info,
        );
        return;
      }
      showAppSnackbar(
        'Belum dapat masuk',
        error.message,
        tone: AppSnackbarTone.error,
      );
    } catch (_) {
      if (isRegistering.value) {
        _showOtpEntry(
          title: 'Periksa email Anda',
          message:
              'Jika kode OTP sudah diterima, masukkan kode tersebut untuk mengaktifkan akun. Jika belum ada, tunggu sebentar lalu daftar kembali.',
          tone: AppSnackbarTone.info,
        );
        return;
      }
      showAppSnackbar(
        'Koneksi belum tersedia',
        'Periksa koneksi internet Anda, lalu coba lagi.',
        tone: AppSnackbarTone.error,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void _showOtpEntry({
    required String title,
    required String message,
    required AppSnackbarTone tone,
  }) {
    isAwaitingEmailVerification.value = true;
    otpController.clear();
    showAppSnackbar(title, message, tone: tone);
  }

  Future<void> _verifyEmailOtp() async {
    isSubmitting.value = true;
    try {
      await provider.verifyEmailOtp(
        email: emailController.text.trim(),
        token: otpController.text.trim(),
      );
      showAppSnackbar(
        'Email berhasil dikonfirmasi',
        'Akun Anda siap digunakan.',
        tone: AppSnackbarTone.success,
      );
      Get.offAllNamed(Routes.home);
    } on StateError catch (error) {
      showAppSnackbar(
        'Kode belum dapat dikonfirmasi',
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
    otpController.dispose();
    super.onClose();
  }
}
