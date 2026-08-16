import 'package:farm_sense/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:farm_sense/app/modules/home/models/soil_parameter.dart';
import 'package:farm_sense/app/modules/home/widgets/home_shared_widgets.dart';

void main() {
  testWidgets('moves from onboarding to the SoilSense dashboard', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Kenali Kondisi Tanah'), findsOneWidget);
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(find.text('SoilSense'), findsOneWidget);
    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('KONDISI TANAH'), findsOneWidget);
  });

  testWidgets('keeps dashboard parameter cards within a phone viewport', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const parameters = [
      SoilParameter(
        name: 'Phosphorus',
        value: '32',
        unit: 'mg/kg',
        status: 'Sedang',
        icon: Icons.spa_outlined,
        color: Color(0xFFE2A400),
        recommendedRange: '20-40 mg/kg',
      ),
      SoilParameter(
        name: 'Temperature',
        value: '29',
        unit: 'C',
        status: 'Normal',
        icon: Icons.thermostat_outlined,
        color: Color(0xFF2F80ED),
        recommendedRange: '24-32 C',
      ),
    ];

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HomeParameterGrid(parameters: parameters),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
