import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../ui/app_icons.dart';

enum AppSnackbarTone { info, success, error }

void showAppSnackbar(
  String title,
  String message, {
  AppSnackbarTone tone = AppSnackbarTone.info,
}) {
  final (icon, accent) = switch (tone) {
    AppSnackbarTone.success => (
      AppIcons.check_circle_rounded,
      const Color(0xFF1F9D72),
    ),
    AppSnackbarTone.error => (
      AppIcons.error_outline_rounded,
      const Color(0xFFD86C50),
    ),
    AppSnackbarTone.info => (
      AppIcons.info_outline_rounded,
      const Color(0xFF2F80ED),
    ),
  };
  Get.closeCurrentSnackbar();
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.TOP,
    snackStyle: SnackStyle.FLOATING,
    backgroundColor: Colors.white,
    colorText: const Color(0xFF21352A),
    borderColor: accent.withValues(alpha: .28),
    borderWidth: 1,
    borderRadius: 16,
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
    icon: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: accent, size: 21),
    ),
    duration: const Duration(seconds: 4),
    boxShadows: const [
      BoxShadow(color: Color(0x1A1E3628), blurRadius: 16, offset: Offset(0, 6)),
    ],
  );
}
