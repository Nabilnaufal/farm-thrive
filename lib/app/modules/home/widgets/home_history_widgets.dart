import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui/app_icons.dart';
import '../controllers/home_controller.dart';
import '../models/measurement_history.dart';
import 'home_shared_widgets.dart';

class HomeHistoryWidget extends StatelessWidget {
  const HomeHistoryWidget({required this.controller, super.key});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return HomePageScaffold(
      children: [
        const HomeTopHeader(
          title: 'Riwayat Pengukuran',
          subtitle: 'Pantau perubahan kondisi tanah dari waktu ke waktu.',
          actionIcon: AppIcons.calendar_month_outlined,
        ),
        const SizedBox(height: 16),
        Obx(() {
          final trends = _trendsByField(controller.histories);
          if (trends.isEmpty) return const SizedBox.shrink();
          return Column(
            children: [
              for (var index = 0; index < trends.length; index++) ...[
                _TrendCard(
                  fieldName: trends[index].fieldName,
                  histories: trends[index].histories,
                ),
                const SizedBox(height: 16),
              ],
            ],
          );
        }),
        const SizedBox(height: 6),
        const HomeSectionHeader(title: 'Pengukuran Terbaru'),
        const SizedBox(height: 12),
        Obx(
          () => Column(
            children: [
              for (final item in controller.histories)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _HistoryCard(
                    history: item,
                    onTap: () => controller.openHistory(item),
                    onRemeasure: () => controller.remeasureHistory(item),
                    onDelete: () => controller.deleteHistory(item),
                  ),
                ),
              if (controller.histories.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Belum ada riwayat pengukuran.',
                    style: TextStyle(color: homeMuted),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldTrend {
  const _FieldTrend({required this.fieldName, required this.histories});

  final String fieldName;
  final List<MeasurementHistory> histories;
}

List<_FieldTrend> _trendsByField(List<MeasurementHistory> histories) {
  final grouped = <String, List<MeasurementHistory>>{};
  final displayNames = <String, String>{};
  for (final history in histories) {
    final displayName = history.fieldName.trim().isEmpty
        ? 'Lahan tanpa nama'
        : history.fieldName.trim();
    final key = displayName.toLowerCase();
    grouped.putIfAbsent(key, () => []).add(history);
    displayNames.putIfAbsent(key, () => displayName);
  }

  return grouped.entries.map((entry) {
    final ordered = [...entry.value]
      ..sort(
        (a, b) => (a.measuredAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(b.measuredAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
      );
    // Enam titik terakhir tetap mudah dibaca, namun selalu memakai data asli.
    final recent = ordered.length > 6
        ? ordered.sublist(ordered.length - 6)
        : ordered;
    return _FieldTrend(fieldName: displayNames[entry.key]!, histories: recent);
  }).toList();
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.fieldName, required this.histories});

  final String fieldName;
  final List<MeasurementHistory> histories;

  @override
  Widget build(BuildContext context) {
    final values = histories.map((item) => item.score).toList();
    final hasTrend = values.length >= 2;
    final change = hasTrend ? values.last - values.first : 0;
    final changeText = change == 0
        ? 'Skor stabil pada ${values.last}'
        : 'Skor ${change > 0 ? 'naik' : 'turun'} ${change.abs()} poin '
              '(${values.first} → ${values.last})';
    return HomeAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HomeRoundIcon(
                icon: AppIcons.trending_up_rounded,
                color: homeGreen,
                background: homeSoftGreen,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Perkembangan $fieldName',
                      style: TextStyle(
                        color: homeInk,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      hasTrend
                          ? changeText
                          : 'Belum cukup data untuk menampilkan perkembangan.',
                      style: TextStyle(color: homeMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasTrend) ...[
            const SizedBox(height: 18),
            SizedBox(
              height: 138,
              width: double.infinity,
              child: CustomPaint(
                painter: _MiniLineChartPainter(
                  values: values,
                  color: homeGreen,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TrendDateLabel(
                  history: histories.first,
                  alignment: TextAlign.left,
                ),
                _TrendDateLabel(
                  history: histories.last,
                  alignment: TextAlign.right,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TrendDateLabel extends StatelessWidget {
  const _TrendDateLabel({required this.history, required this.alignment});

  final MeasurementHistory history;
  final TextAlign alignment;

  @override
  Widget build(BuildContext context) {
    final date = history.date.split(' • ').first;
    return Text(
      date,
      textAlign: alignment,
      style: const TextStyle(
        color: homeMuted,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.history,
    required this.onTap,
    required this.onRemeasure,
    required this.onDelete,
  });

  final MeasurementHistory history;
  final VoidCallback onTap;
  final VoidCallback onRemeasure;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: HomeAppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          history.date,
                          style: const TextStyle(
                            color: homeGreen,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          history.fieldName,
                          style: const TextStyle(
                            color: homeInk,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  HomeScoreBadge(score: history.score),
                  const SizedBox(width: 4),
                  IconButton(
                    onPressed: onDelete,
                    tooltip: 'Hapus riwayat',
                    icon: const Icon(AppIcons.delete_outline_rounded),
                    color: const Color(0xFFD86C50),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: homeLine),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MetricText(label: 'pH', value: history.ph),
                  ),
                  Expanded(
                    child: _MetricText(label: 'N', value: history.nitrogen),
                  ),
                  Expanded(
                    child: _MetricText(label: 'P', value: history.phosphorus),
                  ),
                  Expanded(
                    child: _MetricText(label: 'K', value: history.potassium),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              HomeSecondaryButton(
                icon: AppIcons.sync_rounded,
                label: 'Ukur Ulang & Perbarui Data',
                onTap: onRemeasure,
              ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'Ketuk untuk melihat hasil lengkap',
                    style: TextStyle(
                      color: homeGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    AppIcons.arrow_forward_rounded,
                    color: homeGreen,
                    size: 16,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricText extends StatelessWidget {
  const _MetricText({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: homeMuted,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: homeInk,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}

class _MiniLineChartPainter extends CustomPainter {
  const _MiniLineChartPainter({required this.values, required this.color});

  final List<int> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = homeLine
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final minValue = values.reduce(math.min).toDouble() - 8;
    final maxValue = values.reduce(math.max).toDouble() + 8;
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          size.width * i / (values.length - 1),
          size.height -
              ((values[i] - minValue) / (maxValue - minValue) * size.height),
        ),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: .22), color.withValues(alpha: .02)],
      ).createShader(Offset.zero & size);
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 7, Paint()..color = Colors.white);
      canvas.drawCircle(points[i], 5, Paint()..color = color);
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${values[i]}',
          style: const TextStyle(
            color: homeDeepGreen,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(
          points[i].dx.clamp(0, size.width - textPainter.width),
          (points[i].dy - 24).clamp(0, size.height - textPainter.height),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniLineChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.color != color;
}
