import '../l10n/app_strings.dart';

import 'package:flutter/services.dart';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/solicitud_reserva.dart';

class ReceiptPdf {
  static String date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  static Future<Uint8List> generate(
    SolicitudReserva r, {
    String languageCode = 'es',
  }) async {
    String local(String value) => AppStrings.translate(languageCode, value);
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Lato-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Lato-Bold.ttf'),
    );
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: regular, bold: bold),
      title: 'Comprobante ${r.facturaId}',
      author: 'Vehículo Gestor Alquiler',
    );
    const navy = PdfColor.fromInt(0xff102c41);
    String money(double n) =>
        '${r.currency == 'USD' ? 'USD' : 'S/'} ${n.toStringAsFixed(2)}';
    final rows = <List<String>>[
      ['Cliente', r.cliente],
      ['País', r.pais],
      ['Vehículo', r.vehiculoNombre],
      ['Empresa', r.empresaNombre ?? 'Por coordinar'],
      ['Sede', r.empresaDireccion ?? 'Por coordinar'],
      ['Periodo', '${date(r.inicio)} al ${date(r.fin)} (${r.dias} días)'],
      ['Tarifa por día', money(r.tarifaDiaria)],
      ['Seguro', r.baseOnly ? 'Por confirmar; no incluido' : money(r.seguro)],
      [
        'Tasa de servicio',
        r.baseOnly ? 'Por confirmar; no incluida' : money(r.tasaServicio),
      ],
      [
        'Forma de pago',
        r.registeredPayment?.description.replaceAll('•', '*') ??
            r.paymentMethod?.label ??
            'Por coordinar',
      ],
      ['Pago', 'Sin cobro verificado por esta constancia'],
      [
        'Estado de la solicitud',
        r.estado == 'cancelled'
            ? 'Cancelada por el cliente'
            : r.estado == 'completed'
            ? 'Finalizada: vehículo devuelto'
            : 'Registrada por el cliente',
      ],
    ];
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        footer: (context) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              local('Constancia interna - no tributaria'),
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
            pw.Text(
              '${context.pageNumber}/${context.pagesCount}',
              style: const pw.TextStyle(fontSize: 9),
            ),
          ],
        ),
        build: (_) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(20),
            color: navy,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  local('COMPROBANTE DE SOLICITUD'),
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 21,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  r.facturaId,
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          for (final row in rows)
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 5),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.SizedBox(
                    width: 125,
                    child: pw.Text(
                      local(row[0]),
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Text(
                      const [
                            'País',
                            'Periodo',
                            'Seguro',
                            'Tasa de servicio',
                            'Forma de pago',
                            'Pago',
                            'Estado de la solicitud',
                          ].contains(row[0])
                          ? local(row[1])
                          : row[1],
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          pw.SizedBox(height: 16),
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            color: PdfColors.blue50,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  local(r.baseOnly ? 'TOTAL BASE ESTIMADO' : 'TOTAL ESTIMADO'),
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  money(r.total),
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 18),
          pw.Text(
            local('ACEPTACIÓN DEL CLIENTE'),
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            local(
              r.approval == null
                  ? 'Sin constancia de aceptación registrada.'
                  : 'Datos, condiciones e importe aceptados el ${r.approval!.acceptedAt.toUtc().toIso8601String()} (UTC). Importe aceptado: ${money(r.approval!.totalCents / 100)}. Versión: ${r.approval!.termsVersion}.${r.approval!.verifiedByDevice ? ' Confirmada con la huella o el PIN del dispositivo.' : ''}',
            ),
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            local(
              'Esta constancia no acredita pago ni sustituye la confirmación empresarial o una factura tributaria. Consulta el estado actualizado en la app. Los adicionales indicados por confirmar requieren una nueva aceptación si modifican el total.',
            ),
            style: const pw.TextStyle(fontSize: 10),
          ),
        ],
      ),
    );
    return doc.save();
  }

  static Future<void> share(
    SolicitudReserva r, {
    String languageCode = 'es',
  }) async {
    await Printing.sharePdf(
      bytes: await generate(r, languageCode: languageCode),
      filename:
          'comprobante_${r.id.replaceAll(RegExp(r"[^a-zA-Z0-9_-]"), "_")}.pdf',
    );
  }
}
