import 'package:flutter_test/flutter_test.dart';
import 'package:alquiler_vehiculos/models/support_faq.dart';

void main() {
  const items = [
    SupportFaq('Entrega', 'Devolver vehículo', 'EJEMPLO de devolución'),
    SupportFaq('Seguro', 'Reportar siniestro', 'EJEMPLO de seguro'),
  ];

  test('filters FAQ by case-insensitive question and answer text', () {
    expect(SupportFaq.filter(items, query: 'SINIESTRO'), hasLength(1));
    expect(SupportFaq.filter(items, query: 'ejemplo de'), hasLength(2));
    expect(SupportFaq.filter(items, query: 'ninguno'), isEmpty);
  });

  test('filters FAQ by group', () {
    expect(
      SupportFaq.filter(items, group: 'Seguro').single.question,
      'Reportar siniestro',
    );
  });
}
