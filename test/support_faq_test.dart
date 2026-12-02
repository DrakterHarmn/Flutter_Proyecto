import 'package:flutter_test/flutter_test.dart';
import 'package:alquiler_vehiculos/models/support_faq.dart';

void main() {
  const items = [
    SupportFaq('Entrega', 'Devolver vehículo', 'EJEMPLO de devolución'),
    SupportFaq('Seguro', 'Reportar siniestro', 'EJEMPLO de seguro'),
  ];

  test('filtra las preguntas frecuentes por texto de pregunta y respuesta sin importar mayúsculas', () {
    expect(SupportFaq.filter(items, query: 'SINIESTRO'), hasLength(1));
    expect(SupportFaq.filter(items, query: 'ejemplo de'), hasLength(2));
    expect(SupportFaq.filter(items, query: 'ninguno'), isEmpty);
  });

  test('filtra las preguntas frecuentes por grupo', () {
    expect(
      SupportFaq.filter(items, group: 'Seguro').single.question,
      'Reportar siniestro',
    );
  });
}
