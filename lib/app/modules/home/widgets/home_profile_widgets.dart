import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui/app_icons.dart';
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
          actionIcon: AppIcons.settings_outlined,
        ),
        const SizedBox(height: 16),
        _ProfileCard(controller: controller),
        const SizedBox(height: 18),
        const HomeSectionHeader(title: 'Lahan Saya'),
        const SizedBox(height: 12),
        _FieldCard(controller: controller),
        const SizedBox(height: 18),
        const HomeSectionHeader(title: 'Perangkat Saya'),
        const SizedBox(height: 12),
        _DeviceManageCard(controller: controller),
        const SizedBox(height: 18),
        const HomeSectionHeader(title: 'Notifikasi'),
        const SizedBox(height: 12),
        const _NotificationCard(
          icon: AppIcons.task_alt_rounded,
          title: 'Pengukuran selesai',
          message: 'Analisis tanah telah selesai dan siap ditinjau.',
          color: homeGreen,
        ),
        const SizedBox(height: 10),
        const _NotificationCard(
          icon: AppIcons.report_problem_outlined,
          title: 'Perlu perhatian',
          message: 'Nilai pH pada Lahan A berada di bawah rentang rekomendasi.',
          color: homeWarning,
        ),
        const SizedBox(height: 18),
        _MenuSection(
          title: 'Aplikasi',
          items: [
            _MenuItem(
              AppIcons.info_outline_rounded,
              'Tentang Farm Thrive',
              () => _showProfileInfo(context, _ProfileInfo.about),
            ),
            _MenuItem(
              AppIcons.menu_book_outlined,
              'Panduan Penggunaan',
              () => _showProfileInfo(context, _ProfileInfo.guide),
            ),
            _MenuItem(
              AppIcons.help_outline_rounded,
              'Bantuan',
              () => _showProfileInfo(context, _ProfileInfo.help),
            ),
            _MenuItem(
              AppIcons.privacy_tip_outlined,
              'Kebijakan Privasi',
              () => _showProfileInfo(context, _ProfileInfo.privacy),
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
                AppIcons.person_rounded,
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
            if (controller.provider.isBackendConfigured) ...[
              IconButton(
                tooltip: 'Edit profil',
                onPressed: () => _showNameEditor(context, controller),
                icon: const Icon(
                  AppIcons.edit_rounded,
                  color: Color(0xFFBFE1CB),
                ),
              ),
              IconButton(
                tooltip: 'Keluar',
                onPressed: controller.signOut,
                icon: const Icon(
                  AppIcons.logout_rounded,
                  color: Color(0xFFBFE1CB),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FieldCard extends StatelessWidget {
  const _FieldCard({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showFieldEditor(context, controller),
          borderRadius: BorderRadius.circular(20),
          child: HomeAppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const HomeRoundIcon(
                      icon: AppIcons.landscape_outlined,
                      color: homeGreen,
                      background: homeSoftGreen,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.fieldName.value,
                            style: const TextStyle(
                              color: homeInk,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${controller.fieldArea.value}  |  ${controller.fieldLocation.value}',
                            style: const TextStyle(color: homeMuted),
                          ),
                        ],
                      ),
                    ),
                    const HomeScoreBadge(score: 72),
                    const SizedBox(width: 6),
                    const Icon(
                      AppIcons.edit_outlined,
                      color: homeGreen,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    HomeStatusPill(
                      label: controller.fieldCrop.value,
                      color: homeGreen,
                    ),
                    HomeStatusPill(
                      label: 'Jenis tanah: ${controller.soilType.value}',
                      color: homeInfo,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Ketuk untuk mengubah informasi lahan',
                  style: TextStyle(
                    color: homeGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showNameEditor(
  BuildContext context,
  HomeController controller,
) async {
  final nameController = TextEditingController(text: controller.userName.value);
  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Edit nama profil'),
      content: TextField(
        controller: nameController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Nama'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(dialogContext, nameController.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  nameController.dispose();
  if (name != null && name.length >= 2) {
    await controller.saveProfile({'name': name});
  }
}

Future<void> _showFieldEditor(
  BuildContext context,
  HomeController controller,
) async {
  final name = TextEditingController(text: controller.fieldName.value);
  final area = TextEditingController(text: controller.fieldArea.value);
  final location = TextEditingController(text: controller.fieldLocation.value);
  final crop = TextEditingController(text: controller.fieldCrop.value);
  final soil = TextEditingController(text: controller.soilType.value);
  final values = await showDialog<Map<String, String>>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Edit informasi lahan'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _EditField(controller: name, label: 'Nama lahan'),
            _EditField(controller: area, label: 'Luas lahan'),
            _EditField(controller: location, label: 'Lokasi'),
            _EditField(controller: crop, label: 'Tanaman utama'),
            _EditField(controller: soil, label: 'Jenis tanah'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, {
            'field_name': name.text.trim(),
            'field_area': area.text.trim(),
            'field_location': location.text.trim(),
            'field_crop': crop.text.trim(),
            'soil_type': soil.text.trim(),
          }),
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
  for (final field in [name, area, location, crop, soil]) {
    field.dispose();
  }
  if (values != null) await controller.saveProfile(values);
}

class _EditField extends StatelessWidget {
  const _EditField({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label),
    ),
  );
}

enum _ProfileInfo { about, guide, help, privacy }

void _showProfileInfo(BuildContext context, _ProfileInfo type) {
  final content = switch (type) {
    _ProfileInfo.about => (
      'Tentang Farm Thrive',
      'Farm Thrive membantu petani mencatat pengukuran tanah dan memahami rekomendasi perbaikan berdasarkan parameter pH, kelembapan, suhu, nitrogen, fosfor, serta kalium.',
      const [
        'Data pengukuran tersimpan aman di akun Anda.',
        'Rekomendasi adalah panduan dan perlu disesuaikan dengan kondisi lahan serta ahli setempat.',
      ],
    ),
    _ProfileInfo.guide => (
      'Panduan Penggunaan',
      'Ikuti alur berikut untuk memperoleh hasil yang lebih konsisten.',
      const [
        'Perbarui informasi lahan dan tanaman utama pada menu Profil.',
        'Masukkan data sensor pada menu Pengukuran.',
        'Tinjau hasil analisis dan centang perbaikan yang sudah dilakukan.',
        'Lakukan pengukuran ulang untuk memantau perubahan kondisi tanah.',
      ],
    ),
    _ProfileInfo.help => (
      'Bantuan',
      'Jika data tidak tersimpan atau hasil belum muncul, coba langkah berikut.',
      const [
        'Pastikan perangkat terhubung ke internet.',
        'Pastikan email akun sudah dikonfirmasi dan Anda sudah masuk kembali.',
        'Perbarui aplikasi ke versi terbaru setelah ada pembaruan.',
        'Catat waktu dan pesan kesalahan bila masalah tetap terjadi.',
      ],
    ),
    _ProfileInfo.privacy => (
      'Kebijakan Privasi',
      'Farm Thrive menggunakan data akun dan pengukuran tanah untuk menjalankan fitur aplikasi.',
      const [
        'Data riwayat hanya dapat diakses dari akun yang membuatnya.',
        'Anda dapat menghapus pengukuran melalui menu Riwayat.',
        'Data sensor digunakan untuk menghasilkan analisis dan rekomendasi di aplikasi.',
      ],
    ),
  };
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFF8FAF6),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: homeLine,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              content.$1,
              style: const TextStyle(
                color: homeInk,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              content.$2,
              style: const TextStyle(color: homeMuted, height: 1.4),
            ),
            const SizedBox(height: 16),
            for (final item in content.$3)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      AppIcons.check_circle_rounded,
                      color: homeGreen,
                      size: 19,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(color: homeInk, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            HomePrimaryButton(
              icon: AppIcons.done_rounded,
              label: 'Mengerti',
              onTap: () => Navigator.pop(sheetContext),
            ),
          ],
        ),
      ),
    ),
  );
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
                icon: AppIcons.memory_rounded,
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
                  icon: AppIcons.science_outlined,
                  label: 'Test Sensor',
                  onTap: controller.testSensor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HomeSecondaryButton(
                  icon: AppIcons.tune_rounded,
                  label: 'Kalibrasi',
                  onTap: controller.calibrateSensor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          HomeSecondaryButton(
            icon: AppIcons.bluetooth_disabled_rounded,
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
                    const Icon(
                      AppIcons.chevron_right_rounded,
                      color: homeMuted,
                    ),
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
