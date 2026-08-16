import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../widgets/home_analysis_widgets.dart';
import '../widgets/home_dashboard_widgets.dart';
import '../widgets/home_history_widgets.dart';
import '../widgets/home_measurement_widgets.dart';
import '../widgets/home_profile_widgets.dart';
import '../widgets/home_shared_widgets.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        backgroundColor: const Color(0xFFF8FAF6),
        body: SafeArea(child: _buildPage(controller.selectedIndex.value)),
        bottomNavigationBar: HomeBottomNavigation(
          selectedIndex: controller.selectedIndex.value,
          onTap: controller.changeTab,
        ),
      ),
    );
  }

  Widget _buildPage(int index) {
    return switch (index) {
      0 => HomeDashboardWidget(controller: controller),
      1 => HomeMeasurementWidget(controller: controller),
      2 => HomeAnalysisWidget(controller: controller),
      3 => HomeHistoryWidget(controller: controller),
      _ => HomeProfileWidget(controller: controller),
    };
  }
}
