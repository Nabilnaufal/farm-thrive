import 'package:flutter/material.dart';

class SoilParameter {
  const SoilParameter({
    required this.name,
    required this.value,
    required this.unit,
    required this.status,
    required this.icon,
    required this.color,
    required this.recommendedRange,
  });

  final String name;
  final String value;
  final String unit;
  final String status;
  final IconData icon;
  final Color color;
  final String recommendedRange;
}
