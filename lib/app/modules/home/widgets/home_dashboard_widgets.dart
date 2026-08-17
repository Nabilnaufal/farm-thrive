import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui/app_icons.dart';
import '../controllers/home_controller.dart';
import 'home_shared_widgets.dart';

class HomeDashboardWidget extends StatelessWidget {
  const HomeDashboardWidget({required this.controller, super.key});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator(color: homeGreen));
      }
      return HomePageScaffold(
        children: [
          HomeTopHeader(
            title: 'Selamat datang',
            subtitle: 'Pantau dan tingkatkan kondisi tanah Anda.',
            actionIcon: AppIcons.notifications_none_rounded,
            onAction: () => controller.changeTab(4),
          ),
          const SizedBox(height: 16),
          HomeDeviceStatusCard(controller: controller),
          const SizedBox(height: 16),
          HomeSoilScoreCard(
            title: 'Kondisi Tanah',
            score: controller.soilScore.value,
            status: controller.soilStatus.value,
            description: controller.soilDescription.value,
          ),
          const SizedBox(height: 22),
          const HomeSectionHeader(
            title: 'Parameter Utama',
            action: '6 parameter',
          ),
          const SizedBox(height: 12),
          HomeParameterGrid(parameters: controller.parameters),
          const SizedBox(height: 22),
          const HomeSectionHeader(title: 'Aksi Cepat'),
          const SizedBox(height: 12),
          _DashboardQuickActions(controller: controller),
          const SizedBox(height: 22),
          const HomeSectionHeader(title: 'Rekomendasi Terbaru'),
          const SizedBox(height: 12),
          if (controller.recommendations.isNotEmpty)
            HomeRecommendationCard(
              recommendation: controller.recommendations.first,
              label: 'Prioritas Utama',
              onTap: () => controller.changeTab(2),
            ),
        ],
      );
    });
  }
}

class _DashboardQuickActions extends StatelessWidget {
  const _DashboardQuickActions({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        HomePrimaryButton(
          icon: AppIcons.play_arrow_rounded,
          label: 'Mulai Pengukuran',
          onTap: () {
            controller.changeTab(1);
            controller.resetMeasurement();
          },
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: HomeSecondaryButton(
                icon: AppIcons.sensors_rounded,
                label: 'Perangkat',
                onTap: () => controller.changeTab(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: HomeSecondaryButton(
                icon: AppIcons.insights_rounded,
                label: 'Analisis',
                onTap: () => controller.changeTab(2),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
