import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/auth_session.dart';
import '../../../routes/app_pages.dart';

class StartupView extends StatefulWidget {
  const StartupView({super.key});

  @override
  State<StartupView> createState() => _StartupViewState();
}

class _StartupViewState extends State<StartupView> {
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  @override
  void initState() {
    super.initState();
    _continueToApp();
  }

  Future<void> _continueToApp() async {
    final hasCompletedOnboarding = await AuthSession.hasCompletedOnboarding();
    final token = await AuthSession.readAccessToken();
    if (!mounted) return;

    final route = !hasCompletedOnboarding
        ? Routes.onboarding
        : _apiBaseUrl.isEmpty || (token?.isNotEmpty ?? false)
        ? Routes.home
        : Routes.auth;
    Get.offAllNamed(route);
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Color(0xFFF8FAF6),
    body: Center(child: CircularProgressIndicator(color: Color(0xFF1F7A4D))),
  );
}
