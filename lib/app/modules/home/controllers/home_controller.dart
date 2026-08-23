import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/auth_session.dart';
import '../../../core/ui/app_icons.dart';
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
  final analysisContext = ''.obs;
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
  final isSavingProfile = false.obs;
  final selectedHistoryId = RxnInt();
  final updatingMeasurementId = RxnInt();
  final historyTitle = ''.obs;
  final fieldName = 'Lahan Saya'.obs;
  final fieldArea = 'Belum diatur'.obs;
  final fieldLocation = 'Belum diatur'.obs;
  final fieldCrop = 'Belum dipilih'.obs;
  final soilType = 'Belum diatur'.obs;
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
    try {
      final profile = await provider.fetchProfile();
      if (profile.isEmpty) return;
      _applyProfile(profile);
      if (profile['name'] case final name? when name.isNotEmpty) {
        userName.value = name;
        await AuthSession.saveUserName(name);
      }
    } catch (_) {
      // Profile data is optional; the dashboard remains usable when unavailable.
    }
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    final data = await provider.fetchDashboard();
    soilScore.value = data.soilScore;
    soilStatus.value = data.soilStatus;
    soilDescription.value = data.soilDescription;
    analysisSummary.value = data.analysisSummary;
    analysisContext.value = data.analysisContext;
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
    if (updatingMeasurementId.value == null &&
        _isSupportedCrop(fieldCrop.value)) {
      selectedCrop.value = fieldCrop.value;
    }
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
    selectedHistoryId.value = null;
    updatingMeasurementId.value = null;
    historyTitle.value = '';
    measurementStage.value = MeasurementStage.prepare;
  }

  Future<bool> saveCurrentMeasurement() async {
    if (_currentMeasurementSaved) return true;

    isSavingMeasurement.value = true;
    try {
      final field = fieldNameInputController.text.trim().isEmpty
          ? 'Tanah Lahan A'
          : fieldNameInputController.text.trim();
      final measuredAt = measurementAt.value ?? DateTime.now();
      final updateId = updatingMeasurementId.value;
      MeasurementHistory? updatedHistory;
      final int? id;
      if (updateId == null) {
        id = await provider.createMeasurement(
          deviceId: 'SOIL-001',
          fieldName: field,
          targetCrop: selectedCrop.value,
          measuredAt: measuredAt,
          ph: _requiredValue(phInputController),
          moisture: _requiredValue(moistureInputController),
          temperature: _requiredValue(temperatureInputController),
          nitrogen: _requiredValue(nitrogenInputController),
          phosphorus: _requiredValue(phosphorusInputController),
          potassium: _requiredValue(potassiumInputController),
          ec: _optionalValue(ecInputController),
          rainfall: _optionalValue(rainfallInputController),
        );
      } else {
        updatedHistory = await provider.updateMeasurement(
          id: updateId,
          deviceId: 'SOIL-001',
          fieldName: field,
          targetCrop: selectedCrop.value,
          measuredAt: measuredAt,
          ph: _requiredValue(phInputController),
          moisture: _requiredValue(moistureInputController),
          temperature: _requiredValue(temperatureInputController),
          nitrogen: _requiredValue(nitrogenInputController),
          phosphorus: _requiredValue(phosphorusInputController),
          potassium: _requiredValue(potassiumInputController),
          ec: _optionalValue(ecInputController),
          rainfall: _optionalValue(rainfallInputController),
        );
        id = updatedHistory.id;
      }
      _currentMeasurementSaved = true;
      selectedHistoryId.value = id;
      await loadDashboard();
      final savedHistory = updatedHistory ?? _historyById(id);
      if (savedHistory != null) _applyHistory(savedHistory);
      showAppSnackbar(
        updateId == null ? 'Pengukuran tersimpan' : 'Pengukuran diperbarui',
        updateId == null
            ? 'Data lahan berhasil disimpan. Hasil analisis siap ditinjau.'
            : 'Data sensor dan rekomendasi terbaru sudah diperbarui.',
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

  Future<void> openHistory(MeasurementHistory history) async {
    var detail = history;
    if (!history.hasDetails && history.id != null) {
      try {
        detail = await provider.fetchMeasurement(history.id!);
      } catch (_) {
        showAppSnackbar(
          'Riwayat belum dapat dibuka',
          'Periksa koneksi internet, lalu coba lagi.',
          tone: AppSnackbarTone.error,
        );
        return;
      }
    }
    _applyHistory(detail);
    updatingMeasurementId.value = null;
    selectedHistoryId.value = detail.id;
    historyTitle.value = detail.fieldName;
    changeTab(2);
  }

  Future<void> remeasureHistory(MeasurementHistory history) async {
    if (history.id == null) {
      showAppSnackbar(
        'Pengukuran tidak dapat diperbarui',
        'Riwayat contoh tidak memiliki ID data di server.',
        tone: AppSnackbarTone.info,
      );
      return;
    }
    var detail = history;
    if (!history.hasDetails) {
      try {
        detail = await provider.fetchMeasurement(history.id!);
      } catch (_) {
        showAppSnackbar(
          'Data pengukuran belum dimuat',
          'Periksa koneksi internet, lalu coba lagi.',
          tone: AppSnackbarTone.error,
        );
        return;
      }
    }
    _applyHistory(detail);
    _fillMeasurementInputs(detail);
    _currentMeasurementSaved = false;
    draftParameters.clear();
    measurementAt.value = null;
    updatingMeasurementId.value = detail.id;
    selectedHistoryId.value = detail.id;
    historyTitle.value = detail.fieldName;
    measurementStage.value = MeasurementStage.prepare;
    changeTab(1);
    showAppSnackbar(
      'Ukur ulang ${detail.fieldName}',
      'Nilai sebelumnya telah diisi. Ubah dengan hasil pembacaan terbaru.',
      tone: AppSnackbarTone.info,
    );
  }

  Future<void> deleteHistory(MeasurementHistory history) async {
    if (history.id == null) {
      showAppSnackbar(
        'Riwayat tidak dapat dihapus',
        'Riwayat contoh hanya tersedia untuk tampilan aplikasi.',
        tone: AppSnackbarTone.info,
      );
      return;
    }
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Hapus riwayat?'),
        content: Text(
          'Hasil pengukuran ${history.fieldName} akan dihapus permanen dari akun Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD86C50),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await provider.deleteMeasurement(history.id!);
      histories.removeWhere((item) => item.id == history.id);
      if (selectedHistoryId.value == history.id) {
        selectedHistoryId.value = null;
        historyTitle.value = '';
        changeTab(3);
      }
      showAppSnackbar(
        'Riwayat dihapus',
        'Data pengukuran telah dihapus dari akun Anda.',
        tone: AppSnackbarTone.success,
      );
    } catch (_) {
      showAppSnackbar(
        'Riwayat belum terhapus',
        'Periksa koneksi internet, lalu coba lagi.',
        tone: AppSnackbarTone.error,
      );
    }
  }

  Future<void> saveProfile(Map<String, String> values) async {
    isSavingProfile.value = true;
    try {
      final profile = await provider.updateProfile(values);
      _applyProfile(profile);
      if (profile['name'] case final name? when name.isNotEmpty) {
        userName.value = name;
        await AuthSession.saveUserName(name);
      }
      showAppSnackbar(
        'Profil diperbarui',
        'Informasi akun dan lahan berhasil disimpan.',
        tone: AppSnackbarTone.success,
      );
    } catch (_) {
      showAppSnackbar(
        'Profil belum tersimpan',
        'Periksa koneksi internet, lalu coba lagi.',
        tone: AppSnackbarTone.error,
      );
    } finally {
      isSavingProfile.value = false;
    }
  }

  CropCompatibility? get selectedCropCompatibility {
    for (final crop in cropCompatibility) {
      if (crop.name == selectedCrop.value) return crop;
    }
    return null;
  }

  void togglePreparation(int index) {
    final previous = Set<int>.from(checkedPreparation);
    final next = Set<int>.from(checkedPreparation);
    if (next.contains(index)) {
      next.remove(index);
    } else {
      next.add(index);
    }
    checkedPreparation.assignAll(next);
    final measurementId = selectedHistoryId.value;
    if (measurementId == null) return;
    provider.updateChecklist(measurementId, next).catchError((_) {
      checkedPreparation.assignAll(previous);
      showAppSnackbar(
        'Checklist belum tersimpan',
        'Perubahan tetap bisa dicoba lagi setelah koneksi pulih.',
        tone: AppSnackbarTone.error,
      );
    });
  }

  void _applyHistory(MeasurementHistory history) {
    soilScore.value = history.score;
    soilStatus.value = history.status;
    soilDescription.value = history.description;
    analysisSummary.value = history.analysisSummary;
    analysisContext.value = history.analysisContext;
    selectedCrop.value = history.targetCrop;
    if (history.parameters.isNotEmpty) parameters.assignAll(history.parameters);
    if (history.recommendations.isNotEmpty) {
      recommendations.assignAll(history.recommendations);
    }
    if (history.cropCompatibility.isNotEmpty) {
      cropCompatibility.assignAll(history.cropCompatibility);
    }
    mlCropRecommendation.value = history.mlCropRecommendation;
    checkedPreparation.assignAll(history.checklist);
    measurementAt.value = history.measuredAt;
    fieldNameInputController.text = history.fieldName;
  }

  MeasurementHistory? _historyById(int? id) {
    if (id == null) return null;
    for (final history in histories) {
      if (history.id == id) return history;
    }
    return null;
  }

  void _fillMeasurementInputs(MeasurementHistory history) {
    void setValue(TextEditingController controller, String value) {
      if (value.isNotEmpty && value != '-') controller.text = value;
    }

    setValue(phInputController, history.ph);
    setValue(moistureInputController, history.moisture);
    setValue(temperatureInputController, history.temperature);
    setValue(nitrogenInputController, history.nitrogen);
    setValue(phosphorusInputController, history.phosphorus);
    setValue(potassiumInputController, history.potassium);
    setValue(ecInputController, history.ec);
    setValue(rainfallInputController, history.rainfall);
  }

  void _applyProfile(Map<String, String> profile) {
    fieldName.value = profile['field_name']?.isNotEmpty == true
        ? profile['field_name']!
        : fieldName.value;
    fieldArea.value = profile['field_area']?.isNotEmpty == true
        ? profile['field_area']!
        : fieldArea.value;
    fieldLocation.value = profile['field_location']?.isNotEmpty == true
        ? profile['field_location']!
        : fieldLocation.value;
    fieldCrop.value = profile['field_crop']?.isNotEmpty == true
        ? profile['field_crop']!
        : fieldCrop.value;
    soilType.value = profile['soil_type']?.isNotEmpty == true
        ? profile['soil_type']!
        : soilType.value;
    fieldNameInputController.text = fieldName.value;
  }

  static bool _isSupportedCrop(String crop) =>
      const {'Padi', 'Jagung', 'Tomat'}.contains(crop);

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
        AppIcons.science_outlined,
        status('ph', values['ph']!),
        '5.5–6.5',
      ),
      item(
        'Moisture',
        'moisture',
        _format(values['moisture']!),
        '%',
        AppIcons.water_drop_outlined,
        status('moisture', values['moisture']!),
        '30–60%',
      ),
      item(
        'Nitrogen',
        'nitrogen',
        _format(values['nitrogen']!),
        'mg/kg',
        AppIcons.grass_outlined,
        status('nitrogen', values['nitrogen']!),
        '40–60 mg/kg',
      ),
      item(
        'Phosphorus',
        'phosphorus',
        _format(values['phosphorus']!),
        'mg/kg',
        AppIcons.spa_outlined,
        status('phosphorus', values['phosphorus']!),
        '20–40 mg/kg',
      ),
      item(
        'Potassium',
        'potassium',
        _format(values['potassium']!),
        'mg/kg',
        AppIcons.eco_outlined,
        status('potassium', values['potassium']!),
        '30–50 mg/kg',
      ),
      item(
        'Temperature',
        'temperature',
        _format(values['temperature']!),
        '°C',
        AppIcons.thermostat_outlined,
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
