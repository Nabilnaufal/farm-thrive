import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/auth_session.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../routes/app_pages.dart';
import '../models/measurement_history.dart';
import '../models/crop_compatibility.dart';
import '../models/home_dashboard_data.dart';
import '../models/soil_parameter.dart';
import '../models/soil_recommendation.dart';
import '../providers/home_provider.dart';

enum MeasurementStage { prepare, measuring, result }

enum DeviceConnection { disconnected, connecting, connected }

class HomeController extends GetxController {
  HomeController({required this.provider});

  static const manualSensorInputEnabled = bool.fromEnvironment(
    'MANUAL_SENSOR_INPUT',
    defaultValue: true,
  );

  final HomeProvider provider;

  final selectedIndex = 0.obs;
  final measurementStage = MeasurementStage.prepare.obs;
  final selectedCrop = 'Jagung'.obs;
  final soilScore = 0.obs;
  final soilStatus = ''.obs;
  final soilDescription = ''.obs;
  final analysisSummary = ''.obs;
  final userName = 'Pengguna Farm Thrive'.obs;
  final deviceConnection = DeviceConnection.connected.obs;
  final checkedPreparation = <int>{2, 3}.obs;
  final parameters = <SoilParameter>[].obs;
  final recommendations = <SoilRecommendation>[].obs;
  final histories = <MeasurementHistory>[].obs;
  final crops = <String>[].obs;
  final cropCompatibility = <CropCompatibility>[].obs;
  final mlCropRecommendation = Rxn<MlCropRecommendation>();
  final draftParameters = <SoilParameter>[].obs;
  final measurementAt = Rxn<DateTime>();
  final isLoading = true.obs;
  final isSavingMeasurement = false.obs;
  final isAnalyzingMeasurement = false.obs;
  var _currentMeasurementSaved = false;

  final phInputController = TextEditingController(text: '5.42');
  final moistureInputController = TextEditingController(text: '38');
  final temperatureInputController = TextEditingController(text: '29.4');
  final nitrogenInputController = TextEditingController(text: '24');
  final phosphorusInputController = TextEditingController(text: '12');
  final potassiumInputController = TextEditingController(text: '18');
  final ecInputController = TextEditingController(text: '0.8');
  final rainfallInputController = TextEditingController(text: '100');
  final fieldNameInputController = TextEditingController(text: 'Tanah Lahan A');

  @override
  void onInit() {
    super.onInit();
    loadUserProfile();
    loadDashboard();
  }

  Future<void> loadUserProfile() async {
    final savedName = await AuthSession.readUserName();
    if (savedName != null && savedName.isNotEmpty) userName.value = savedName;
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    final data = await provider.fetchDashboard();
    soilScore.value = data.soilScore;
    soilStatus.value = data.soilStatus;
    soilDescription.value = data.soilDescription;
    analysisSummary.value = data.analysisSummary;
    selectedCrop.value = data.targetCrop;
    parameters.assignAll(data.parameters);
    recommendations.assignAll(data.recommendations);
    histories.assignAll(data.histories);
    cropCompatibility.assignAll(data.cropCompatibility);
    mlCropRecommendation.value = data.mlCropRecommendation;
    crops.assignAll(data.cropCompatibility.map((item) => item.name));
    isLoading.value = false;
  }

  void changeTab(int index) => selectedIndex.value = index;

  Future<void> connectDevice() async {
    if (deviceConnection.value == DeviceConnection.connecting) return;
    deviceConnection.value = DeviceConnection.connecting;
    await Future<void>.delayed(const Duration(milliseconds: 900));
    deviceConnection.value = DeviceConnection.connected;
    showAppSnackbar(
      'Perangkat terhubung',
      'SOIL-001 siap digunakan untuk pengukuran.',
      tone: AppSnackbarTone.success,
    );
  }

  void disconnectDevice() {
    deviceConnection.value = DeviceConnection.disconnected;
    resetMeasurement();
    showAppSnackbar(
      'Perangkat dilepas',
      'Hubungkan kembali perangkat jika ingin mengukur lagi.',
      tone: AppSnackbarTone.info,
    );
  }

  void testSensor() => showAppSnackbar(
    'Sensor siap digunakan',
    'Perangkat merespons dengan baik.',
    tone: AppSnackbarTone.success,
  );

  void calibrateSensor() => showAppSnackbar(
    'Kalibrasi dimulai',
    'Ikuti petunjuk pada perangkat untuk menyelesaikan kalibrasi.',
    tone: AppSnackbarTone.info,
  );

  void showFeatureInfo(String feature) => showAppSnackbar(
    'Segera hadir',
    '$feature sedang kami siapkan untuk Anda.',
    tone: AppSnackbarTone.info,
  );

  Future<void> signOut() async {
    await AuthSession.clear();
    Get.offAllNamed(Routes.auth);
  }

  void startMeasurement() {
    if (deviceConnection.value != DeviceConnection.connected) {
      showAppSnackbar(
        'Perangkat belum siap',
        'Hubungkan perangkat terlebih dahulu untuk memulai.',
        tone: AppSnackbarTone.info,
      );
      return;
    }
    if (!manualSensorInputEnabled) {
      showAppSnackbar(
        'Menunggu perangkat',
        'Pengukuran akan dimulai setelah data sensor tersedia.',
        tone: AppSnackbarTone.info,
      );
      return;
    }
    final values = _readMeasurementValues();
    if (values == null) {
      showAppSnackbar(
        'Data belum lengkap',
        'Lengkapi nilai sensor dengan angka yang valid sebelum melanjutkan.',
        tone: AppSnackbarTone.error,
      );
      return;
    }
    draftParameters.assignAll(_draftParameterResults(values));
    measurementAt.value = DateTime.now();
    measurementStage.value = MeasurementStage.measuring;
  }

  void finishMeasurement() {
    _currentMeasurementSaved = false;
    measurementAt.value ??= DateTime.now();
    measurementStage.value = MeasurementStage.result;
  }

  void resetMeasurement() {
    _currentMeasurementSaved = false;
    measurementStage.value = MeasurementStage.prepare;
  }

  Future<bool> saveCurrentMeasurement() async {
    if (_currentMeasurementSaved) return true;

    isSavingMeasurement.value = true;
    try {
      await provider.createMeasurement(
        deviceId: 'SOIL-001',
        fieldName: fieldNameInputController.text.trim().isEmpty
            ? 'Tanah Lahan A'
            : fieldNameInputController.text.trim(),
        targetCrop: selectedCrop.value,
        measuredAt: DateTime.now(),
        ph: _requiredValue(phInputController),
        moisture: _requiredValue(moistureInputController),
        temperature: _requiredValue(temperatureInputController),
        nitrogen: _requiredValue(nitrogenInputController),
        phosphorus: _requiredValue(phosphorusInputController),
        potassium: _requiredValue(potassiumInputController),
        ec: _optionalValue(ecInputController),
        rainfall: _optionalValue(rainfallInputController),
      );
      _currentMeasurementSaved = true;
      await loadDashboard();
      showAppSnackbar(
        'Pengukuran tersimpan',
        'Data lahan berhasil disimpan. Hasil analisis siap ditinjau.',
        tone: AppSnackbarTone.success,
      );
      return true;
    } catch (_) {
      showAppSnackbar(
        'Pengukuran belum tersimpan',
        'Periksa koneksi internet, lalu coba lagi.',
        tone: AppSnackbarTone.error,
      );
      return false;
    } finally {
      isSavingMeasurement.value = false;
    }
  }

  Future<void> analyzeCurrentMeasurement() async {
    isAnalyzingMeasurement.value = true;
    try {
      if (await saveCurrentMeasurement()) changeTab(2);
    } finally {
      isAnalyzingMeasurement.value = false;
    }
  }

  void selectCrop(String crop) => selectedCrop.value = crop;

  CropCompatibility? get selectedCropCompatibility {
    for (final crop in cropCompatibility) {
      if (crop.name == selectedCrop.value) return crop;
    }
    return null;
  }

  void togglePreparation(int index) {
    final next = Set<int>.from(checkedPreparation);
    if (next.contains(index)) {
      next.remove(index);
    } else {
      next.add(index);
    }
    checkedPreparation.assignAll(next);
  }

  Map<String, double>? _readMeasurementValues() {
    final required = {
      'ph': _requiredValue(phInputController),
      'moisture': _requiredValue(moistureInputController),
      'temperature': _requiredValue(temperatureInputController),
      'nitrogen': _requiredValue(nitrogenInputController),
      'phosphorus': _requiredValue(phosphorusInputController),
      'potassium': _requiredValue(potassiumInputController),
    };
    if (required.values.any((value) => !value.isFinite)) return null;
    final ec = _optionalValue(ecInputController);
    final rainfall = _optionalValue(rainfallInputController);
    final values = <String, double>{...required};
    if (ec != null) values['ec'] = ec;
    if (rainfall != null) values['rainfall'] = rainfall;
    return values;
  }

  List<SoilParameter> _draftParameterResults(Map<String, double> values) {
    SoilParameter item(
      String name,
      String key,
      String value,
      String unit,
      IconData icon,
      Color color,
      String range,
    ) => SoilParameter(
      name: name,
      value: value,
      unit: unit,
      status: color == const Color(0xFF1F9D72) ? 'Optimal' : 'Perlu Perbaikan',
      icon: icon,
      color: color,
      recommendedRange: range,
    );
    Color status(String key, double value) {
      final target = <String, (double, double)>{
        'ph': (5.5, 6.5),
        'moisture': (30, 60),
        'temperature': (24, 32),
        'nitrogen': (40, 60),
        'phosphorus': (20, 40),
        'potassium': (30, 50),
      }[key]!;
      return value >= target.$1 && value <= target.$2
          ? const Color(0xFF1F9D72)
          : const Color(0xFFD86C50);
    }

    return [
      item(
        'pH',
        'ph',
        _format(values['ph']!),
        '',
        Icons.science_outlined,
        status('ph', values['ph']!),
        '5.5–6.5',
      ),
      item(
        'Moisture',
        'moisture',
        _format(values['moisture']!),
        '%',
        Icons.water_drop_outlined,
        status('moisture', values['moisture']!),
        '30–60%',
      ),
      item(
        'Nitrogen',
        'nitrogen',
        _format(values['nitrogen']!),
        'mg/kg',
        Icons.grass_outlined,
        status('nitrogen', values['nitrogen']!),
        '40–60 mg/kg',
      ),
      item(
        'Phosphorus',
        'phosphorus',
        _format(values['phosphorus']!),
        'mg/kg',
        Icons.spa_outlined,
        status('phosphorus', values['phosphorus']!),
        '20–40 mg/kg',
      ),
      item(
        'Potassium',
        'potassium',
        _format(values['potassium']!),
        'mg/kg',
        Icons.eco_outlined,
        status('potassium', values['potassium']!),
        '30–50 mg/kg',
      ),
      item(
        'Temperature',
        'temperature',
        _format(values['temperature']!),
        '°C',
        Icons.thermostat_outlined,
        status('temperature', values['temperature']!),
        '24–32 °C',
      ),
    ];
  }

  static double _requiredValue(TextEditingController controller) =>
      double.tryParse(controller.text.trim()) ?? double.nan;

  static double? _optionalValue(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : double.tryParse(text);
  }

  static String _format(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(2);

  @override
  void onClose() {
    for (final field in [
      phInputController,
      moistureInputController,
      temperatureInputController,
      nitrogenInputController,
      phosphorusInputController,
      potassiumInputController,
      ecInputController,
      rainfallInputController,
      fieldNameInputController,
    ]) {
      field.dispose();
    }
    super.onClose();
  }
}
