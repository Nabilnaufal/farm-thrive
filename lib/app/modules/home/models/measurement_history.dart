import 'home_dashboard_data.dart';
import 'crop_compatibility.dart';
import 'soil_parameter.dart';
import 'soil_recommendation.dart';

class MeasurementHistory {
  const MeasurementHistory({
    this.id,
    this.measuredAt,
    required this.date,
    required this.fieldName,
    required this.score,
    required this.status,
    required this.ph,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    this.moisture = '',
    this.temperature = '',
    this.ec = '',
    this.rainfall = '',
    this.description = '',
    this.analysisSummary = '',
    this.analysisContext = '',
    this.targetCrop = 'Jagung',
    this.parameters = const [],
    this.recommendations = const [],
    this.cropCompatibility = const [],
    this.mlCropRecommendation,
    this.checklist = const {2, 3},
  });

  final int? id;
  final DateTime? measuredAt;
  final String date;
  final String fieldName;
  final int score;
  final String status;
  final String ph;
  final String nitrogen;
  final String phosphorus;
  final String potassium;
  final String moisture;
  final String temperature;
  final String ec;
  final String rainfall;
  final String description;
  final String analysisSummary;
  final String analysisContext;
  final String targetCrop;
  final List<SoilParameter> parameters;
  final List<SoilRecommendation> recommendations;
  final List<CropCompatibility> cropCompatibility;
  final MlCropRecommendation? mlCropRecommendation;
  final Set<int> checklist;

  bool get hasDetails => parameters.isNotEmpty || recommendations.isNotEmpty;

  MeasurementHistory copyWith({Set<int>? checklist}) => MeasurementHistory(
    id: id,
    measuredAt: measuredAt,
    date: date,
    fieldName: fieldName,
    score: score,
    status: status,
    ph: ph,
    nitrogen: nitrogen,
    phosphorus: phosphorus,
    potassium: potassium,
    moisture: moisture,
    temperature: temperature,
    ec: ec,
    rainfall: rainfall,
    description: description,
    analysisSummary: analysisSummary,
    analysisContext: analysisContext,
    targetCrop: targetCrop,
    parameters: parameters,
    recommendations: recommendations,
    cropCompatibility: cropCompatibility,
    mlCropRecommendation: mlCropRecommendation,
    checklist: checklist ?? this.checklist,
  );
}
