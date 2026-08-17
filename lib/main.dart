import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:get/get.dart';

import 'app/routes/app_pages.dart';

void main() {
  runApp(
    GetMaterialApp(
      title: "Farm Thrive",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F7A4D),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF8FAF6),
        textTheme: GoogleFonts.manropeTextTheme(
          const TextTheme(
            headlineSmall: TextStyle(fontSize: 25, letterSpacing: 0),
            titleLarge: TextStyle(fontSize: 21, letterSpacing: 0),
            titleMedium: TextStyle(fontSize: 17, letterSpacing: 0),
            titleSmall: TextStyle(fontSize: 15, letterSpacing: 0),
            bodyMedium: TextStyle(fontSize: 14, letterSpacing: 0),
            labelLarge: TextStyle(fontSize: 13, letterSpacing: 0),
          ),
        ),
      ),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    ),
  );
}
