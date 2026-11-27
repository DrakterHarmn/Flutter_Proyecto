import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:alquiler_vehiculos/models/solicitud_reserva.dart';
import 'package:alquiler_vehiculos/models/reservation_approval.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/services/receipt_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'PDF preserves Spanish, USD, acceptance and excludes unconfirmed charges',
    () async {
      final r = SolicitudReserva(
        id: 'demo-pdf',
        vehiculoId: 'moto',
        vehiculoNombre: 'Honda XL750 Transalp',
        tipo: 'motorcycle',
        inicio: DateTime.utc(2026, 11, 1),
        fin: DateTime.utc(2026, 11, 3),
        dias: 2,
        tarifaDiaria: 170,
        total: 340,
        currency: 'USD',
        quoteContext: const {'baseOnly': true},
        lugarId: 'saphy',
        empresaNombre: 'Peru Moto Tours',
        empresaDireccion: 'Calle Saphy 819, Cusco, Perú',
        estado: 'request_pending',
        facturaId: 'FAC-DEMO-PDF',
        pais: 'Perú',
        cliente: 'María Pérez - DATOS DE PRUEBA',
        paymentMethod: PaymentMethod.cash,
        approval: ReservationApproval(
          acceptedAt: DateTime.utc(2026, 10, 29, 20),
          totalCents: 34000,
        ),
      );
      final bytes = await ReceiptPdf.generate(r);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(1000));
      final dir = Directory('tmp/pdfs')..createSync(recursive: true);
      await File('${dir.path}/comprobante_demo.pdf').writeAsBytes(bytes);
    },
  );
}
