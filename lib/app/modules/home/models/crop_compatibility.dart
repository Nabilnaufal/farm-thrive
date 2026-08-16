class CropCompatibility {
  const CropCompatibility({
    required this.name,
    required this.score,
    required this.note,
    required this.limitingParameters,
  });

  final String name;
  final int score;
  final String note;
  final List<String> limitingParameters;
}
