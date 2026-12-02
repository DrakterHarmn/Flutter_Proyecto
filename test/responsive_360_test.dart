import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alquiler_vehiculos/main.dart';

void main() {
  testWidgets(
    'las pantallas de soporte y ayuda caben en un celular de 360 px',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: SoporteScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const MaterialApp(home: CentroAyudaScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
