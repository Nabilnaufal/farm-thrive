import 'crop_compatibility.dart';
import 'measurement_history.dart';
import 'soil_parameter.dart';
import 'soil_recommendation.dart';

class HomeDashboardData {
  const HomeDashboardData({
    required this.soilScore,
    required this.soilStatus,
    required this.soilDescription,
    required this.analysisSummary,
    this.analysisContext = '',
    required this.targetCrop,
    required this.parameters,
    required this.recommendations,
    required this.histories,
    required this.cropCompatibility,
    this.mlCropRecommendation,
  });

  final int soilScore;
  final String soilStatus;
  final String soilDescription;
  final String analysisSummary;
  final String analysisContext;
  final String targetCrop;
  final List<SoilParameter> parameters;
  final List<SoilRecommendation> recommendations;
  final List<MeasurementHistory> histories;
  final List<CropCompatibility> cropCompatibility;
  final MlCropRecommendation? mlCropRecommendation;
}

class MlCropRecommendation {
  const MlCropRecommendation({
    required this.crop,
    required this.confidence,
    required this.modelVersion,
  });

  final String crop;
  final double confidence;
  final String modelVersion;
}
