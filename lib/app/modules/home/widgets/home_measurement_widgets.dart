import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui/app_icons.dart';
import '../controllers/home_controller.dart';
import 'home_shared_widgets.dart';

class HomeMeasurementWidget extends StatelessWidget {
  const HomeMeasurementWidget({required this.controller, super.key});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final isUpdating = controller.updatingMeasurementId.value != null;
    return HomePageScaffold(
      children: [
        HomeTopHeader(
          title: isUpdating ? 'Ukur Ulang Lahan' : 'Pengukuran Tanah',
          subtitle: isUpdating
              ? 'Masukkan pembacaan terbaru untuk memperbarui data lahan.'
              : 'Hubungkan perangkat dan ukur kondisi tanah di lapangan.',
          actionIcon: AppIcons.sensors_rounded,
        ),
        const SizedBox(height: 16),
        _MeasurementDeviceCard(controller: controller),
        const SizedBox(height: 18),
        Obx(
          () => switch (controller.measurementStage.value) {
            MeasurementStage.prepare => _PrepareMeasurement(
              controller: controller,
            ),
            MeasurementStage.measuring => _MeasuringState(
              controller: controller,
              onFinish: controller.finishMeasurement,
            ),
            MeasurementStage.result => _MeasurementResult(
              controller: controller,
            ),
          },
        ),
      ],
    );
  }
}

class _MeasurementDeviceCard extends StatelessWidget {
  const _MeasurementDeviceCard({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final connection = controller.deviceConnection.value;
      final connected = connection == DeviceConnection.connected;
      final connecting = connection == DeviceConnection.connecting;
      final title = connected
          ? 'Perangkat siap digunakan'
          : connecting
          ? 'Menghubungkan perangkat...'
          : 'Perangkat belum terhubung';
      return HomeAppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                HomeRoundIcon(
                  icon: connected
                      ? AppIcons.bluetooth_connected_rounded
                      : AppIcons.bluetooth_disabled_rounded,
                  color: connected ? homeInfo : homeWarning,
                  background: Color(0xFFEAF3FF),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: homeInk,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        connected
                            ? 'SOIL-001  |  Signal: Strong'
                            : 'Ketuk tombol untuk menghubungkan SOIL-001',
                        style: TextStyle(color: homeMuted),
                      ),
                    ],
                  ),
                ),
                HomeStatusPill(
                  label: connected
                      ? 'Terhubung'
                      : connecting
                      ? 'Memproses'
                      : 'Offline',
                  color: connected
                      ? homeGreen
                      : connecting
                      ? homeInfo
                      : homeWarning,
                ),
              ],
            ),
            const SizedBox(height: 16),
            HomeSecondaryButton(
              icon: AppIcons.sync_rounded,
              label: 'Hubungkan Perangkat',
              onTap: connecting ? null : controller.connectDevice,
            ),
          ],
        ),
      );
    });
  }
}

class _PrepareMeasurement extends StatelessWidget {
  const _PrepareMeasurement({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final isUpdating = controller.updatingMeasurementId.value != null;
    const steps = [
      'Masukkan sensor ke dalam tanah.',
      'Pastikan sensor berada pada kedalaman yang sesuai.',
      'Tunggu hingga pembacaan stabil.',
      'Tekan mulai pengukuran.',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: isUpdating ? 'Perbarui Pengukuran' : 'Siapkan Pengukuran',
        ),
        const SizedBox(height: 12),
        HomeAppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isUpdating) ...[
                const Text(
                  'Mode ukur ulang',
                  style: TextStyle(
                    color: homeGreen,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Nilai terakhir sudah terisi. Ganti dengan pembacaan terbaru sebelum melanjutkan.',
                  style: TextStyle(color: homeMuted, height: 1.35),
                ),
                const SizedBox(height: 18),
              ],
              const Text(
                'Tanaman yang akan ditanam',
                style: TextStyle(
                  color: homeInk,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Pilih sebelum mengukur agar rentang parameter disesuaikan.',
                style: TextStyle(color: homeMuted, height: 1.35),
              ),
              const SizedBox(height: 12),
              Obx(() {
                final crops = controller.crops.isEmpty
                    ? const ['Padi', 'Jagung', 'Tomat']
                    : controller.crops;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: crops.map((crop) {
                    final selected = controller.selectedCrop.value == crop;
                    return ChoiceChip(
                      label: Text(crop),
                      selected: selected,
                      onSelected: (_) => controller.selectCrop(crop),
                      selectedColor: homeGreen,
                      backgroundColor: Colors.white,
                      side: BorderSide(color: selected ? homeGreen : homeLine),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : homeInk,
                        fontWeight: FontWeight.w800,
                      ),
                      showCheckmark: false,
                    );
                  }).toList(),
                );
              }),
              const SizedBox(height: 16),
              TextField(
                controller: controller.fieldNameInputController,
                decoration: InputDecoration(
                  labelText: 'Nama lahan',
                  prefixIcon: const Icon(AppIcons.landscape_outlined),
                  filled: true,
                  fillColor: const Color(0xFFF8FAF6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: homeLine),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: homeLine),
                  ),
                ),
              ),
              if (HomeController.manualSensorInputEnabled) ...[
                const SizedBox(height: 20),
                const Text(
                  'Pratinjau Pembacaan Sensor',
                  style: TextStyle(
                    color: homeInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Menampilkan nilai parameter dari perangkat. Pastikan pembacaan stabil sebelum memulai pengukuran.',
                  style: TextStyle(color: homeMuted, height: 1.35),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.2,
                  children: [
                    _SensorInput(
                      label: 'pH',
                      controller: controller.phInputController,
                    ),
                    _SensorInput(
                      label: 'Kelembapan (%)',
                      controller: controller.moistureInputController,
                    ),
                    _SensorInput(
                      label: 'Suhu (°C)',
                      controller: controller.temperatureInputController,
                    ),
                    _SensorInput(
                      label: 'Nitrogen (mg/kg)',
                      controller: controller.nitrogenInputController,
                    ),
                    _SensorInput(
                      label: 'Fosfor (mg/kg)',
                      controller: controller.phosphorusInputController,
                    ),
                    _SensorInput(
                      label: 'Kalium (mg/kg)',
                      controller: controller.potassiumInputController,
                    ),
                    _SensorInput(
                      label: 'EC (opsional)',
                      controller: controller.ecInputController,
                    ),
                    _SensorInput(
                      label: 'Curah hujan (mm)',
                      controller: controller.rainfallInputController,
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 20),
                const HomeAppCard(
                  color: Color(0xFFEAF3FF),
                  borderColor: Color(0xFFD7E7FA),
                  child: Text(
                    'Menunggu pembacaan sensor. Pengukuran akan dimulai setelah data dari perangkat diterima.',
                    style: TextStyle(color: homeInk, height: 1.35),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i == steps.length - 1 ? 0 : 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: homeSoftGreen,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: homeGreen,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          steps[i],
                          style: const TextStyle(
                            color: homeInk,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 18),
              HomePrimaryButton(
                icon: AppIcons.play_arrow_rounded,
                label: isUpdating ? 'Mulai Ukur Ulang' : 'Mulai Pengukuran',
                onTap: controller.startMeasurement,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SensorInput extends StatelessWidget {
  const _SensorInput({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF8FAF6),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: homeLine),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: homeLine),
        ),
      ),
    );
  }
}

class _MeasuringState extends StatelessWidget {
  const _MeasuringState({required this.controller, required this.onFinish});

  final HomeController controller;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final values = controller.draftParameters
        .map(
          (parameter) => (
            parameter.name,
            '${parameter.value}${parameter.unit.isEmpty ? '' : ' ${parameter.unit}'}',
          ),
        )
        .toList();
    return Column(
      children: [
        HomeAppCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'Sedang Mengukur...',
                style: TextStyle(
                  color: homeInk,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 170,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 152,
                      height: 152,
                      decoration: const BoxDecoration(
                        color: homeEarth,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Positioned(
                      bottom: 34,
                      child: Container(
                        width: 190,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B6A47),
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 18,
                      child: Container(
                        width: 18,
                        height: 112,
                        decoration: BoxDecoration(
                          color: homeDeepGreen,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 20,
                      child: Container(
                        width: 74,
                        height: 54,
                        decoration: BoxDecoration(
                          color: homeGreen,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(
                          AppIcons.sensors_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 56,
                      child: Container(
                        width: 140,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const LinearProgressIndicator(
                value: .68,
                minHeight: 10,
                backgroundColor: Color(0xFFE7EEE8),
                valueColor: AlwaysStoppedAnimation<Color>(homeGreen),
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Menstabilkan sensor...',
                    style: TextStyle(
                      color: homeMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '68%',
                    style: TextStyle(
                      color: homeGreen,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          itemCount: values.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.35,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (_, index) => HomeAppCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  values[index].$1,
                  style: const TextStyle(
                    color: homeMuted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  values[index].$2,
                  style: const TextStyle(
                    color: homeInk,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        HomeSecondaryButton(
          icon: AppIcons.task_alt_rounded,
          label: 'Selesaikan Pengukuran',
          onTap: onFinish,
        ),
      ],
    );
  }
}

class _MeasurementResult extends StatelessWidget {
  const _MeasurementResult({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final isUpdating = controller.updatingMeasurementId.value != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeAppCard(
          color: homeSoftGreen,
          borderColor: const Color(0xFFD5EADB),
          child: Row(
            children: [
              const HomeRoundIcon(
                icon: AppIcons.task_alt_rounded,
                color: homeGreen,
                background: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengukuran Selesai',
                      style: TextStyle(
                        color: homeDeepGreen,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _formatMeasurementDate(controller.measurementAt.value),
                      style: const TextStyle(color: homeMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        HomeParameterGrid(
          parameters: controller.draftParameters.isEmpty
              ? controller.parameters
              : controller.draftParameters,
        ),
        const SizedBox(height: 18),
        Obx(
          () => controller.isSavingMeasurement.value
              ? _AnalysisLoadingCard(
                  analyzing: controller.isAnalyzingMeasurement.value,
                )
              : Column(
                  children: [
                    HomePrimaryButton(
                      icon: AppIcons.insights_rounded,
                      label: isUpdating
                          ? 'Perbarui & Analisis Tanah'
                          : 'Analisis Tanah',
                      onTap: controller.analyzeCurrentMeasurement,
                    ),
                    const SizedBox(height: 10),
                    HomeSecondaryButton(
                      icon: AppIcons.save_alt_rounded,
                      label: isUpdating
                          ? 'Perbarui Pengukuran'
                          : 'Simpan Pengukuran',
                      onTap: controller.saveCurrentMeasurement,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _AnalysisLoadingCard extends StatelessWidget {
  const _AnalysisLoadingCard({required this.analyzing});

  final bool analyzing;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      color: homeSoftGreen,
      borderColor: const Color(0xFFD5EADB),
      child: Row(
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 3, color: homeGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  analyzing ? 'Menyiapkan analisis' : 'Menyimpan pengukuran',
                  style: TextStyle(
                    color: homeDeepGreen,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  analyzing
                      ? 'Data sedang diproses. Hasil akan tampil sebentar lagi.'
                      : 'Data sedang disimpan dengan aman.',
                  style: TextStyle(color: homeMuted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _formatMeasurementDate(DateTime? value) {
  final date = (value ?? DateTime.now()).toUtc().add(const Duration(hours: 7));
  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${date.day} ${months[date.month - 1]} ${date.year}  |  $hour:$minute WIB';
}
