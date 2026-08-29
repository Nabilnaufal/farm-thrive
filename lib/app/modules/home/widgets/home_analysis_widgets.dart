import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui/app_icons.dart';
import '../controllers/home_controller.dart';
import '../models/home_dashboard_data.dart';
import '../models/soil_parameter.dart';
import '../models/soil_recommendation.dart';
import 'home_shared_widgets.dart';

class HomeAnalysisWidget extends StatelessWidget {
  const HomeAnalysisWidget({required this.controller, super.key});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator(color: homeGreen));
      }
      return HomePageScaffold(
        children: [
          Obx(() {
            final isHistory = controller.selectedHistoryId.value != null;
            return HomeTopHeader(
              title: isHistory ? 'Detail Analisis' : 'Analisis Tanah',
              subtitle: isHistory
                  ? 'Hasil pengukuran ${controller.historyTitle.value} dan checklist perbaikannya.'
                  : 'Hasil analisis dibuat dari data pengukuran dan rekomendasi ahli.',
              actionIcon: isHistory
                  ? AppIcons.arrow_back_rounded
                  : AppIcons.insights_rounded,
              onAction: isHistory ? () => controller.changeTab(3) : null,
            );
          }),
          const SizedBox(height: 16),
          const _AnalysisStatusCard(),
          const SizedBox(height: 16),
          HomeSoilScoreCard(
            title: 'Kondisi Tanah',
            score: controller.soilScore.value,
            status: controller.soilStatus.value,
            description: controller.soilDescription.value,
            confidence: controller.analysisSummary.value,
          ),
          if (controller.analysisContext.value.isNotEmpty) ...[
            const SizedBox(height: 16),
            _FieldContextCard(text: controller.analysisContext.value),
          ],
          if (controller.mlCropRecommendation.value
              case final recommendation?) ...[
            const SizedBox(height: 16),
            _MlCropRecommendationCard(recommendation: recommendation),
          ],
          const SizedBox(height: 22),
          const HomeSectionHeader(title: 'Analisis Parameter'),
          const SizedBox(height: 12),
          ...controller.parameters.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ParameterBreakdown(parameter: item),
            ),
          ),
          const SizedBox(height: 12),
          const HomeSectionHeader(title: 'Rekomendasi Perbaikan'),
          const SizedBox(height: 12),
          ...controller.recommendations.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: HomeRecommendationCard(
                recommendation: item,
                onTap: () => _showRecommendationDetail(context, item),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _CropCompatibilityCard(controller: controller),
          const SizedBox(height: 18),
          _PlantingChecklist(controller: controller),
        ],
      );
    });
  }
}

class _FieldContextCard extends StatelessWidget {
  const _FieldContextCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      color: const Color(0xFFF5EFE3),
      borderColor: const Color(0xFFE9DCC3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeRoundIcon(
            icon: AppIcons.landscape_outlined,
            color: homeDeepGreen,
            background: Colors.white,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Konteks Lahan',
                  style: TextStyle(color: homeInk, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 5),
                Text(
                  text,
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

class _MlCropRecommendationCard extends StatelessWidget {
  const _MlCropRecommendationCard({required this.recommendation});

  final MlCropRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    return HomeAppCard(
      color: const Color(0xFFEAF3FF),
      borderColor: const Color(0xFFD7E7FA),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeRoundIcon(
            icon: AppIcons.auto_awesome_rounded,
            color: homeInfo,
            background: Colors.white,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saran model tanaman',
                  style: TextStyle(
                    color: homeInk,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${recommendation.crop} • keyakinan ${recommendation.confidence.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: homeDeepGreen,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Model ${recommendation.modelVersion}. Sinyal ini membantu memilih tanaman dan bukan pengganti validasi ahli.',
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

class _AnalysisStatusCard extends StatelessWidget {
  const _AnalysisStatusCard();

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('Data sensor diterima', true, false),
      ('Data divalidasi', true, false),
      ('Parameter dianalisis', true, false),
      ('Menentukan kondisi tanah', false, true),
      ('Membuat rekomendasi', false, false),
    ];
    return HomeAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Hasil Analisis',
            style: TextStyle(
              color: homeInk,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Klasifikasi dan rekomendasi disusun berdasarkan data pengukuran.',
            style: TextStyle(color: homeMuted, height: 1.35),
          ),
          const SizedBox(height: 16),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(
                    step.$1 == 'Membuat rekomendasi'
                        ? AppIcons.radio_button_unchecked_rounded
                        : step.$2
                        ? AppIcons.task_alt_rounded
                        : AppIcons.adjust_rounded,
                    color: step.$2
                        ? homeGreen
                        : step.$3
                        ? homeInfo
                        : homeMuted,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      step.$1,
                      style: TextStyle(
                        color: step.$3 ? homeInk : homeMuted,
                        fontWeight: step.$3 ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ParameterBreakdown extends StatelessWidget {
  const _ParameterBreakdown({required this.parameter});

  final SoilParameter parameter;

  @override
  Widget build(BuildContext context) {
    final isOptimal =
        parameter.status == 'Optimal' || parameter.status == 'Normal';
    return HomeAppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          HomeRoundIcon(
            icon: parameter.icon,
            color: parameter.color,
            background: parameter.color.withValues(alpha: .12),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  parameter.name,
                  style: const TextStyle(
                    color: homeInk,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${parameter.value}${parameter.unit.isEmpty ? '' : ' ${parameter.unit}'}',
                  style: const TextStyle(
                    color: homeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rekomendasi: ${parameter.recommendedRange}',
                  style: const TextStyle(color: homeMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          HomeStatusPill(
            label: isOptimal ? 'Optimal' : parameter.status,
            color: parameter.color,
            icon: isOptimal
                ? AppIcons.check_rounded
                : AppIcons.arrow_downward_rounded,
          ),
        ],
      ),
    );
  }
}

class _CropCompatibilityCard extends StatelessWidget {
  const _CropCompatibilityCard({required this.controller});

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
                icon: AppIcons.agriculture_outlined,
                color: homeGreen,
                background: homeSoftGreen,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Rekomendasi Tanaman',
                  style: TextStyle(
                    color: homeInk,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Obx(() {
            final crop = controller.selectedCropCompatibility;
            final score = crop?.score ?? controller.soilScore.value;
            final suitability = score >= 80
                ? 'Sesuai'
                : score >= 60
                ? 'Cukup Sesuai'
                : 'Perlu Perbaikan';
            final limiting = crop?.limitingParameters ?? const <String>[];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: homeSoftGreen,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFD5EADB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          controller.selectedCrop.value,
                          style: const TextStyle(
                            color: homeDeepGreen,
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      HomeStatusPill(
                        label: '$score% $suitability',
                        color: homeGreen,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    crop?.note ?? 'Pilih tanaman untuk melihat kesesuaiannya.',
                    style: const TextStyle(color: homeMuted, height: 1.35),
                  ),
                  const SizedBox(height: 14),
                  if (limiting.isEmpty)
                    const _CheckText(
                      icon: AppIcons.check_circle_rounded,
                      color: homeGreen,
                      text: 'Parameter utama mendukung persiapan tanam',
                    )
                  else
                    for (final parameter in limiting)
                      _CheckText(
                        icon: AppIcons.warning_amber_rounded,
                        color: homeWarning,
                        text: '$parameter perlu diperbaiki',
                      ),
                  const SizedBox(height: 8),
                  const Text(
                    'Untuk tanaman lain, pilih sebelum pengukuran berikutnya agar analisis dihitung ulang.',
                    style: TextStyle(
                      color: homeMuted,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

void _showRecommendationDetail(
  BuildContext context,
  SoilRecommendation recommendation,
) {
  final basis = recommendation.basis;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFFF8FAF6),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: SingleChildScrollView(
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
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              HomeStatusPill(
                label: recommendation.priority,
                color: recommendation.color,
              ),
              const SizedBox(height: 12),
              Text(
                recommendation.title,
                style: const TextStyle(
                  color: homeInk,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              _DetailSection(
                title: 'Mengapa ini penting',
                text: recommendation.reason,
              ),
              _DetailSection(
                title: 'Tindakan yang disarankan',
                text: recommendation.action,
              ),
              if (basis != null) ...[
                const SizedBox(height: 18),
                const Text(
                  'Dasar Rekomendasi',
                  style: TextStyle(
                    color: homeInk,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                HomeAppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _BasisRow(label: 'Parameter', value: basis.parameter),
                      _BasisRow(
                        label: 'Kondisi aktual',
                        value: basis.actualValue,
                      ),
                      _BasisRow(
                        label: 'Rentang target',
                        value: basis.targetRange,
                      ),
                      if (basis.rule.isNotEmpty)
                        _BasisRow(label: 'Catatan ahli', value: basis.rule),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              const Text(
                'Rekomendasi ini adalah panduan dari hasil pengukuran dan pengetahuan ahli. Tindakan akhir perlu disesuaikan dengan jenis tanaman, kondisi lahan, dan arahan tenaga ahli.',
                style: TextStyle(color: homeMuted, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: homeInk, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(text, style: const TextStyle(color: homeMuted, height: 1.4)),
      ],
    ),
  );
}

class _BasisRow extends StatelessWidget {
  const _BasisRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: RichText(
      text: TextSpan(
        style: const TextStyle(color: homeMuted, height: 1.35),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          TextSpan(text: value),
        ],
      ),
    ),
  );
}

class _PlantingChecklist extends StatelessWidget {
  const _PlantingChecklist({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    const items = [
      'Koreksi pH',
      'Perbaiki Nitrogen',
      'Kondisi kelembapan sesuai',
      'Phosphorus mencukupi',
      'Lakukan pengukuran ulang',
    ];
    return HomeAppCard(
      
      child: Obx(() {
        final done = controller.checkedPreparation.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Persiapan Sebelum Menanam',
              style: TextStyle(
                color: homeInk,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$done dari ${items.length} langkah selesai',
              style: const TextStyle(
                color: homeMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: done / items.length,
              minHeight: 9,
              backgroundColor: const Color(0xFFE7EEE8),
              valueColor: const AlwaysStoppedAnimation<Color>(homeGreen),
              borderRadius: BorderRadius.circular(20),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < items.length; i++)
              _ChecklistRow(
                label: items[i],
                checked: controller.checkedPreparation.contains(i),
                onTap: () => controller.togglePreparation(i),
              ),
          ],
        );
      }),
    );
  }
}

class _CheckText extends StatelessWidget {
  const _CheckText({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: homeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({
    required this.label,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Icon(
              checked
                  ? AppIcons.check_box_rounded
                  : AppIcons.check_box_outline_blank_rounded,
              color: checked ? homeGreen : homeMuted,
              size: 24,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: checked ? homeInk : homeMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
