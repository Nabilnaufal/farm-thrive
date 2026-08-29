import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/ui/app_icons.dart';
import '../../../data/auth_session.dart';
import '../../auth/providers/auth_provider.dart';
import '../models/crop_compatibility.dart';
import '../models/home_dashboard_data.dart';
import '../models/measurement_history.dart';
import '../models/soil_parameter.dart';
import '../models/soil_recommendation.dart';

class HomeProvider extends GetConnect {
  HomeProvider() {
    if (_apiBaseUrl.isNotEmpty) {
      httpClient.baseUrl = _apiBaseUrl;
      httpClient.timeout = const Duration(seconds: 15);
    }
  }

  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  bool get isBackendConfigured => _apiBaseUrl.isNotEmpty;

  Future<Map<String, String>> _authenticatedHeaders() async {
    final token = await AuthSession.readAccessToken();
    if (token == null || token.isEmpty) {
      if (!isBackendConfigured) return const {};
      throw StateError('Sesi tidak ditemukan. Silakan masuk kembali.');
    }
    return {'Authorization': 'Bearer $token'};
  }

  Future<Response> _sendAuthenticatedRequest(
    Future<Response> Function(Map<String, String> headers) requestFn,
  ) async {
    var headers = await _authenticatedHeaders();
    var response = await requestFn(headers);
    if (response.statusCode == 401) {
      final refreshed = await AuthProvider().tryRefreshToken();
      if (refreshed) {
        headers = await _authenticatedHeaders();
        response = await requestFn(headers);
      } else {
        await AuthSession.clear();
        throw StateError('Sesi Anda telah berakhir. Silakan masuk kembali.');
      }
    }
    return response;
  }

  Future<int?> createMeasurement({
    required String deviceId,
    required String fieldName,
    required String targetCrop,
    required DateTime measuredAt,
    required double ph,
    required double moisture,
    required double temperature,
    required double nitrogen,
    required double phosphorus,
    required double potassium,
    double? ec,
    double? rainfall,
  }) async {
    if (!isBackendConfigured) {
      if (kReleaseMode) {
        throw StateError(
          'Layanan pengukuran belum tersedia. Silakan coba lagi nanti.',
        );
      }
      return null;
    }

    final response = await _sendAuthenticatedRequest(
      (headers) => post(
        '/api/v1/measurements',
        {
          'device_id': deviceId,
          'field_name': fieldName,
          'target_crop': targetCrop,
          'measured_at': measuredAt.toUtc().toIso8601String(),
          'ph': ph,
          'moisture': moisture,
          'temperature': temperature,
          'nitrogen': nitrogen,
          'phosphorus': phosphorus,
          'potassium': potassium,
          'ec': ec,
          'rainfall': rainfall,
        },
        contentType: 'application/json',
        headers: headers,
      ),
    );
    if (!response.isOk) {
      throw StateError(
        'Pengukuran tidak dapat disimpan. Kode respons: ${response.statusCode ?? '-'}',
      );
    }
    final body = _asMap(response.body);
    final id = body['id'];
    return id is num ? id.toInt() : int.tryParse(id?.toString() ?? '');
  }

  Future<MeasurementHistory> fetchMeasurement(int id) async {
    if (!isBackendConfigured) {
      throw StateError('Detail pengukuran belum tersedia.');
    }
    final response = await _sendAuthenticatedRequest(
      (headers) => get('/api/v1/measurements/$id', headers: headers),
    );
    if (!response.isOk || response.body is! Map) {
      throw StateError('Detail pengukuran tidak dapat dimuat.');
    }
    return _historyFromApi(_asMap(response.body));
  }

  Future<MeasurementHistory> updateMeasurement({
    required int id,
    required String deviceId,
    required String fieldName,
    required String targetCrop,
    required DateTime measuredAt,
    required double ph,
    required double moisture,
    required double temperature,
    required double nitrogen,
    required double phosphorus,
    required double potassium,
    double? ec,
    double? rainfall,
  }) async {
    if (!isBackendConfigured) {
      throw StateError('Pembaruan pengukuran belum tersedia.');
    }
    final response = await _sendAuthenticatedRequest(
      (headers) => patch(
        '/api/v1/measurements/$id',
        {
          'device_id': deviceId,
          'field_name': fieldName,
          'target_crop': targetCrop,
          'measured_at': measuredAt.toUtc().toIso8601String(),
          'ph': ph,
          'moisture': moisture,
          'temperature': temperature,
          'nitrogen': nitrogen,
          'phosphorus': phosphorus,
          'potassium': potassium,
          'ec': ec,
          'rainfall': rainfall,
        },
        contentType: 'application/json',
        headers: headers,
      ),
    );
    if (!response.isOk || response.body is! Map) {
      throw StateError('Pengukuran tidak dapat diperbarui.');
    }
    return _historyFromApi(_asMap(response.body));
  }

  Future<void> updateChecklist(int id, Set<int> completed) async {
    if (!isBackendConfigured) return;
    final response = await _sendAuthenticatedRequest(
      (headers) => patch(
        '/api/v1/measurements/$id/checklist',
        {'completed': completed.toList()..sort()},
        contentType: 'application/json',
        headers: headers,
      ),
    );
    if (!response.isOk) {
      throw StateError('Checklist belum dapat disimpan.');
    }
  }

  Future<void> deleteMeasurement(int id) async {
    if (!isBackendConfigured) {
      throw StateError('Penghapusan riwayat belum tersedia.');
    }
    final response = await _sendAuthenticatedRequest(
      (headers) => delete('/api/v1/measurements/$id', headers: headers),
    );
    if (!response.isOk) {
      throw StateError('Riwayat belum dapat dihapus.');
    }
  }

  Future<Map<String, String>> fetchProfile() async {
    if (!isBackendConfigured) return const {};
    final response = await _sendAuthenticatedRequest(
      (headers) => get('/api/v1/profile', headers: headers),
    );
    if (!response.isOk || response.body is! Map) {
      throw StateError('Profil belum dapat dimuat.');
    }
    final profile = _asMap(response.body);
    return {
      for (final key in [
        'name',
        'field_name',
        'field_area',
        'field_location',
        'field_crop',
        'soil_type',
      ])
        key: profile[key]?.toString() ?? '',
    };
  }

  Future<Map<String, String>> updateProfile(Map<String, String> values) async {
    if (!isBackendConfigured) return values;
    final response = await _sendAuthenticatedRequest(
      (headers) => patch(
        '/api/v1/profile',
        values,
        contentType: 'application/json',
        headers: headers,
      ),
    );
    if (!response.isOk || response.body is! Map) {
      throw StateError('Profil belum dapat disimpan.');
    }
    final profile = _asMap(response.body);
    return {
      for (final entry in values.entries)
        entry.key: profile[entry.key]?.toString() ?? entry.value,
    };
  }

  Future<HomeDashboardData> fetchDashboard() async {
    if (_apiBaseUrl.isNotEmpty) {
      final response = await _sendAuthenticatedRequest(
        (headers) => get('/api/v1/dashboard', headers: headers),
      );
      if (response.isOk && response.body is Map) {
        final dashboard = _asMap(response.body);
        return _fromDashboard(dashboard);
      }
    } else if (kReleaseMode) {
      throw StateError(
        'Layanan dashboard belum tersedia. Silakan coba lagi nanti.',
      );
    }

    // Useful while the API is not started, and for Flutter widget tests.
    return const HomeDashboardData(
      soilScore: 62,
      soilStatus: 'Perlu Perbaikan',
      soilDescription:
          'Beberapa parameter tanah masih membutuhkan perhatian sebelum digunakan untuk penanaman.',
      analysisSummary: 'Analisis berbasis aturan ahli tervalidasi',
      targetCrop: 'Jagung',
      parameters: [
        SoilParameter(
          name: 'pH',
          value: '5.4',
          unit: '',
          status: 'Rendah',
          icon: AppIcons.science_outlined,
          color: Color(0xFFE2A400),
          recommendedRange: '5.5-6.5',
        ),
        SoilParameter(
          name: 'Moisture',
          value: '48',
          unit: '%',
          status: 'Optimal',
          icon: AppIcons.water_drop_outlined,
          color: Color(0xFF1F9D72),
          recommendedRange: '30-60%',
        ),
        SoilParameter(
          name: 'Nitrogen',
          value: '24',
          unit: 'mg/kg',
          status: 'Rendah',
          icon: AppIcons.grass_outlined,
          color: Color(0xFFD86C50),
          recommendedRange: '40-60 mg/kg',
        ),
        SoilParameter(
          name: 'Phosphorus',
          value: '32',
          unit: 'mg/kg',
          status: 'Sedang',
          icon: AppIcons.spa_outlined,
          color: Color(0xFFE2A400),
          recommendedRange: '20-40 mg/kg',
        ),
        SoilParameter(
          name: 'Potassium',
          value: '41',
          unit: 'mg/kg',
          status: 'Optimal',
          icon: AppIcons.eco_outlined,
          color: Color(0xFF1F9D72),
          recommendedRange: '30-50 mg/kg',
        ),
        SoilParameter(
          name: 'Temperature',
          value: '29',
          unit: 'C',
          status: 'Normal',
          icon: AppIcons.thermostat_outlined,
          color: Color(0xFF2F80ED),
          recommendedRange: '24-32 C',
        ),
      ],
      recommendations: [
        SoilRecommendation(
          priority: 'Prioritas Tinggi',
          title: 'Perbaiki kondisi pH tanah',
          reason:
              'Nilai pH tanah berada di bawah rentang yang direkomendasikan.',
          action:
              'Pertimbangkan bahan pembenah tanah sesuai rekomendasi ahli dan kondisi lahan.',
          color: Color(0xFFD86C50),
          icon: AppIcons.priority_high_rounded,
        ),
        SoilRecommendation(
          priority: 'Prioritas Tinggi',
          title: 'Tingkatkan kandungan Nitrogen',
          reason: 'Kandungan nitrogen terdeteksi berada pada kategori rendah.',
          action:
              'Gunakan sumber nitrogen sesuai dosis dan jenis tanaman yang akan dibudidayakan.',
          color: Color(0xFFD86C50),
          icon: AppIcons.grass_outlined,
        ),
        SoilRecommendation(
          priority: 'Prioritas Sedang',
          title: 'Pantau kebutuhan Kalium',
          reason:
              'Kalium masih perlu dipantau agar stabil pada rentang optimal.',
          action:
              'Lakukan pemupukan kalium bertahap sesuai kebutuhan tanaman dan rekomendasi ahli.',
          color: Color(0xFFE2A400),
          icon: AppIcons.eco_outlined,
        ),
      ],
      histories: [
        MeasurementHistory(
          date: '14 Agustus 2026',
          fieldName: 'Tanah Lahan A',
          score: 62,
          status: 'Perlu Perbaikan',
          ph: '5.4',
          nitrogen: '24',
          phosphorus: '32',
          potassium: '18',
        ),
        MeasurementHistory(
          date: '13 Agustus 2026',
          fieldName: 'Tanah Lahan A',
          score: 54,
          status: 'Perlu Perbaikan',
          ph: '5.1',
          nitrogen: '20',
          phosphorus: '29',
          potassium: '16',
        ),
        MeasurementHistory(
          date: '10 Agustus 2026',
          fieldName: 'Tanah Sawah 01',
          score: 71,
          status: 'Cukup Siap',
          ph: '5.8',
          nitrogen: '38',
          phosphorus: '35',
          potassium: '31',
        ),
      ],
      cropCompatibility: [
        CropCompatibility(
          name: 'Padi',
          score: 72,
          note:
              'Kondisi tanah cukup sesuai setelah pH dan nitrogen diperbaiki.',
          limitingParameters: ['pH', 'Nitrogen'],
        ),
        CropCompatibility(
          name: 'Jagung',
          score: 78,
          note: 'Kondisi tanah cukup sesuai dengan beberapa perbaikan awal.',
          limitingParameters: ['pH', 'Nitrogen'],
        ),
        CropCompatibility(
          name: 'Tomat',
          score: 68,
          note: 'Perbaiki parameter pembatas sebelum penanaman.',
          limitingParameters: ['pH', 'Nitrogen', 'Kalium'],
        ),
      ],
    );
  }

  HomeDashboardData _fromDashboard(Map<String, dynamic> dashboard) {
    final latest = _asMap(dashboard['latest_measurement']);
    final analysis = _asMap(latest['analysis']);
    final history = _asMapList(dashboard['history']);

    return HomeDashboardData(
      soilScore: _asInt(analysis['soil_score']),
      soilStatus: _asMap(analysis['condition'])['label']?.toString() ?? '-',
      soilDescription:
          _asMap(analysis['condition'])['description']?.toString() ?? '',
      analysisSummary:
          analysis['analysis_method'] == 'training_data_reference_ranges_v1'
          ? 'Analisis berbasis data pelatihan tanaman'
          : 'Hasil analisis tanah',
      analysisContext: _fieldContextText(analysis['field_context']),
      targetCrop: analysis['target_crop']?.toString() ?? 'Jagung',
      parameters: _asMapList(
        analysis['parameters'],
      ).map(_parameterFromApi).toList(),
      recommendations: _asMapList(
        analysis['recommendations'],
      ).map(_recommendationFromApi).toList(),
      histories: history.map(_historyFromApi).toList(),
      cropCompatibility: _asMapList(
        analysis['crop_compatibility'],
      ).map(_cropCompatibilityFromApi).toList(),
      mlCropRecommendation: _mlCropRecommendationFromApi(
        analysis['ml_crop_recommendation'],
      ),
    );
  }

  SoilParameter _parameterFromApi(Map<String, dynamic> item) {
    final name = item['name']?.toString() ?? 'Parameter';
    final status = item['status']?.toString() ?? 'Tidak diketahui';
    final value = item['value'];
    final color = switch (status) {
      'Optimal' => const Color(0xFF1F9D72),
      'Rendah' when name == 'pH' => const Color(0xFFE2A400),
      'Rendah' || 'Tinggi' => const Color(0xFFD86C50),
      _ => const Color(0xFF66736C),
    };

    return SoilParameter(
      name: name,
      value: _formatValue(value),
      unit: item['unit']?.toString() ?? '',
      status: status,
      icon: _parameterIcon(item['key']?.toString()),
      color: color,
      recommendedRange: item['recommended_range']?.toString() ?? '-',
    );
  }

  SoilRecommendation _recommendationFromApi(Map<String, dynamic> item) {
    final priority = item['priority']?.toString() ?? 'Sedang';
    final basis = _asMap(item['basis']);
    final parameter = basis['parameter']?.toString();
    final isHigh = priority == 'Tinggi';
    return SoilRecommendation(
      priority: 'Prioritas $priority',
      title: item['title']?.toString() ?? 'Rekomendasi perbaikan',
      reason: item['reason']?.toString() ?? '',
      action: item['action']?.toString() ?? '',
      color: isHigh ? const Color(0xFFD86C50) : const Color(0xFFE2A400),
      icon: _parameterIconForName(parameter),
      basis: RecommendationBasis(
        parameter: parameter ?? 'Parameter tanah',
        actualValue: _formatValue(basis['actual_value']),
        targetRange: basis['target_range']?.toString() ?? '-',
        rule: basis['rule']?.toString() ?? '',
      ),
    );
  }

  CropCompatibility _cropCompatibilityFromApi(Map<String, dynamic> item) =>
      CropCompatibility(
        name: item['name']?.toString() ?? 'Tanaman',
        score: _asInt(item['suitability_score']),
        note: item['note']?.toString() ?? 'Hasil kesesuaian belum tersedia.',
        limitingParameters: (item['limiting_parameters'] as List? ?? const [])
            .map((value) => value.toString())
            .toList(),
      );

  MlCropRecommendation? _mlCropRecommendationFromApi(dynamic value) {
    final item = _asMap(value);
    if (item['status'] != 'ready' || item['predicted_crop'] == null) {
      return null;
    }
    return MlCropRecommendation(
      crop: item['predicted_crop'].toString(),
      confidence: (item['confidence'] as num?)?.toDouble() ?? 0,
      modelVersion: item['model_version']?.toString() ?? '-',
    );
  }

  MeasurementHistory _historyFromApi(Map<String, dynamic> item) {
    final analysis = _asMap(item['analysis']);
    final measurement = _asMap(item['measurement']);
    final condition = _asMap(analysis['condition']);
    final rawChecklist = item['checklist'];
    final checklist = rawChecklist is List
        ? rawChecklist
              .whereType<num>()
              .map((value) => value.toInt())
              .where((value) => value >= 0 && value <= 4)
              .toSet()
        : const {2, 3};
    return MeasurementHistory(
      id: _asIntOrNull(item['id']),
      measuredAt: _parseMeasurementAt(item['measured_at']),
      date: _formatMeasurementDate(item['measured_at']),
      fieldName: item['field_name']?.toString() ?? 'Lahan tanpa nama',
      score: _asInt(analysis['soil_score']),
      status: condition['label']?.toString() ?? '-',
      ph: _formatValue(measurement['ph']),
      nitrogen: _formatValue(measurement['nitrogen']),
      phosphorus: _formatValue(measurement['phosphorus']),
      potassium: _formatValue(measurement['potassium']),
      moisture: _formatValue(measurement['moisture']),
      temperature: _formatValue(measurement['temperature']),
      ec: _formatValue(measurement['ec']),
      rainfall: _formatValue(measurement['rainfall']),
      description: condition['description']?.toString() ?? '',
      analysisSummary:
          analysis['analysis_method'] == 'training_data_reference_ranges_v1'
          ? 'Analisis berbasis data pelatihan tanaman'
          : 'Hasil analisis tanah',
      analysisContext: _fieldContextText(analysis['field_context']),
      targetCrop: analysis['target_crop']?.toString() ?? 'Jagung',
      parameters: _asMapList(
        analysis['parameters'],
      ).map(_parameterFromApi).toList(),
      recommendations: _asMapList(
        analysis['recommendations'],
      ).map(_recommendationFromApi).toList(),
      cropCompatibility: _asMapList(
        analysis['crop_compatibility'],
      ).map(_cropCompatibilityFromApi).toList(),
      mlCropRecommendation: _mlCropRecommendationFromApi(
        analysis['ml_crop_recommendation'],
      ),
      checklist: checklist,
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) => value is Map
      ? value.map((key, value) => MapEntry(key.toString(), value))
      : const {};

  static List<Map<String, dynamic>> _asMapList(dynamic value) =>
      value is List ? value.whereType<Map>().map(_asMap).toList() : const [];

  static int _asInt(dynamic value) =>
      value is num ? value.round() : int.tryParse(value?.toString() ?? '') ?? 0;

  static int? _asIntOrNull(dynamic value) =>
      value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');

  static String _formatValue(dynamic value) {
    if (value is num && value % 1 == 0) return value.toInt().toString();
    return value?.toString() ?? '-';
  }

  static String _formatMeasurementDate(dynamic value) {
    final date = _parseMeasurementAt(value)?.add(const Duration(hours: 7));
    if (date == null) return value?.toString() ?? '-';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year} • $hour.$minute WIB';
  }

  static DateTime? _parseMeasurementAt(dynamic value) =>
      DateTime.tryParse(value?.toString() ?? '')?.toUtc();

  static String _fieldContextText(dynamic value) {
    final context = _asMap(value);
    final crop = context['field_crop']?.toString();
    final soilType = context['soil_type']?.toString();
    if ((crop == null || crop.isEmpty) &&
        (soilType == null || soilType.isEmpty)) {
      return '';
    }
    final parts = [
      if (crop != null && crop.isNotEmpty && crop != 'Belum dipilih')
        'target tanaman $crop',
      if (soilType != null && soilType.isNotEmpty && soilType != 'Belum diatur')
        'jenis tanah $soilType',
    ];
    return parts.isEmpty
        ? ''
        : 'Konteks lahan: ${parts.join(' • ')}. Rentang analisis mengikuti target tanaman yang dipilih.';
  }

  static IconData _parameterIcon(String? key) => switch (key) {
    'ph' => AppIcons.science_outlined,
    'moisture' => AppIcons.water_drop_outlined,
    'temperature' => AppIcons.thermostat_outlined,
    'nitrogen' => AppIcons.grass_outlined,
    'phosphorus' => AppIcons.spa_outlined,
    'potassium' => AppIcons.eco_outlined,
    'ec' => AppIcons.bolt_outlined,
    _ => AppIcons.analytics_outlined,
  };

  static IconData _parameterIconForName(String? name) => switch (name) {
    'pH' => AppIcons.science_outlined,
    'Kelembapan' => AppIcons.water_drop_outlined,
    'Suhu' => AppIcons.thermostat_outlined,
    'Nitrogen' => AppIcons.grass_outlined,
    'Fosfor' => AppIcons.spa_outlined,
    'Kalium' => AppIcons.eco_outlined,
    'EC' => AppIcons.bolt_outlined,
    _ => AppIcons.priority_high_rounded,
  };
}
