import 'package:flutter/material.dart';

class SoilRecommendation {
  const SoilRecommendation({
    required this.priority,
    required this.title,
    required this.reason,
    required this.action,
    required this.color,
    required this.icon,
    this.basis,
  });

  final String priority;
  final String title;
  final String reason;
  final String action;
  final Color color;
  final IconData icon;
  final RecommendationBasis? basis;
}

class RecommendationBasis {
  const RecommendationBasis({
    required this.parameter,
    required this.actualValue,
    required this.targetRange,
    required this.rule,
  });

  final String parameter;
  final String actualValue;
  final String targetRange;
  final String rule;
}
