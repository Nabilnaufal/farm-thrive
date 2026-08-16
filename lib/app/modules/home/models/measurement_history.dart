class MeasurementHistory {
  const MeasurementHistory({
    required this.date,
    required this.fieldName,
    required this.score,
    required this.status,
    required this.ph,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
  });

  final String date;
  final String fieldName;
  final int score;
  final String status;
  final String ph;
  final String nitrogen;
  final String phosphorus;
  final String potassium;
}
