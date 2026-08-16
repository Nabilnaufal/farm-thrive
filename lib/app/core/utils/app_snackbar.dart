import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showAppSnackbar(String title, String message) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.TOP,
    snackStyle: SnackStyle.FLOATING,
    backgroundColor: Colors.white,
    colorText: const Color(0xFF21352A),
    borderColor: const Color(0xFFE2E8E3),
    borderWidth: 1,
    borderRadius: 16,
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    boxShadows: const [
      BoxShadow(color: Color(0x1A1E3628), blurRadius: 16, offset: Offset(0, 6)),
    ],
  );
}
