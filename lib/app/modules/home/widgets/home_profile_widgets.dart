import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import 'home_shared_widgets.dart';

class HomeProfileWidget extends StatelessWidget {
  const HomeProfileWidget({required this.controller, super.key});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return HomePageScaffold(
      children: [
        const HomeTopHeader(
          title: 'Profil',
          subtitle: 'Kelola akun, lahan, perangkat, dan preferensi aplikasi.',
          actionIcon: Icons.settings_outlined,
        ),
        const SizedBox(height: 16),
        _ProfileCard(controller: controller),
        const SizedBox(height: 18),
        const HomeSectionHeader(title: 'Lahan Saya'),
        const SizedBox(height: 12),
        const _FieldCard(),
        const SizedBox(height: 18),
        const HomeSectionHeader(title: 'Perangkat Saya'),
        const SizedBox(height: 12),
        _DeviceManageCard(controller: controller),
        const SizedBox(height: 18),
        const HomeSectionHeader(title: 'Notifikasi'),
        const SizedBox(height: 12),
        const _NotificationCard(
          icon: Icons.task_alt_rounded,
          title: 'Pengukuran selesai',
          message: 'Analisis tanah telah selesai dan siap ditinjau.',
          color: homeGreen,
        ),
        const SizedBox(height: 10),
        const _NotificationCard(
          icon: Icons.report_problem_outlined,
          title: 'Perlu perhatian',
          message: 'Nilai pH pada Lahan A berada di bawah rentang rekomendasi.',
          color: homeWarning,
        ),
        const SizedBox(height: 18),
        _MenuSection(
          title: 'Aplikasi',
          items: [
            _MenuItem(
              Icons.info_outline_rounded,
              'Tentang Farm Thrive',
              () => controller.showFeatureInfo('Tentang Farm Thrive'),
            ),
            _MenuItem(
              Icons.menu_book_outlined,
              'Panduan Penggunaan',
              () => controller.showFeatureInfo('Panduan Penggunaan'),
            ),
            _MenuItem(
              Icons.help_outline_rounded,
              'Bantuan',
              () => controller.showFeatureInfo('Bantuan'),
            ),
            _MenuItem(
              Icons.privacy_tip_outlined,
              'Kebijakan Privasi',
              () => controller.showFeatureInfo('Kebijakan Privasi'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => HomeAppCard(
        color: homeDeepGreen,
        borderColor: homeDeepGreen,
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.userName.value,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Petani / Pengguna',
                    style: TextStyle(color: Color(0xFFBFE1CB)),
                  ),
                ],
              ),
            ),
            if (controller.provider.isBackendConfigured)
              IconButton(
                tooltip: 'Keluar',
                onPressed: controller.signOut,
                icon: const Icon(
                  Icons.logout_rounded,
                  color: Color(0xFFBFE1CB),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FieldCard extends StatelessWidget {
  const _FieldCard();

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HomeRoundIcon(
                icon: Icons.landscape_outlined,
                color: homeGreen,
                background: homeSoftGreen,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lahan Sawah 01',
                      style: TextStyle(
                        color: homeInk,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '2,000 m2  |  Desa Tanjung Pura',
                      style: TextStyle(color: homeMuted),
                    ),
                  ],
                ),
              ),
              const HomeScoreBadge(score: 72),
            ],
          ),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              HomeStatusPill(label: 'Padi', color: homeGreen),
              HomeStatusPill(label: 'Jenis tanah: Lempung', color: homeInfo),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeviceManageCard extends StatelessWidget {
  const _DeviceManageCard({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HomeRoundIcon(
                icon: Icons.memory_rounded,
                color: homeInfo,
                background: Color(0xFFEAF3FF),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SOIL-001',
                      style: TextStyle(
                        color: homeInk,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Battery 82%  |  Signal Strong  |  14:35',
                      style: TextStyle(color: homeMuted),
                    ),
                  ],
                ),
              ),
              const HomeStatusPill(label: 'Connected', color: homeGreen),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: HomeSecondaryButton(
                  icon: Icons.science_outlined,
                  label: 'Test Sensor',
                  onTap: controller.testSensor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HomeSecondaryButton(
                  icon: Icons.tune_rounded,
                  label: 'Kalibrasi',
                  onTap: controller.calibrateSensor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          HomeSecondaryButton(
            icon: Icons.bluetooth_disabled_rounded,
            label: 'Putuskan Perangkat',
            onTap: controller.disconnectDevice,
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeRoundIcon(
            icon: icon,
            color: color,
            background: color.withValues(alpha: .12),
            size: 38,
            iconSize: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: homeInk,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(color: homeMuted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.items});

  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: homeInk,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          for (final item in items)
            InkWell(
              onTap: item.onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(item.icon, color: homeGreen, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.label,
                        style: const TextStyle(
                          color: homeInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: homeMuted),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}
