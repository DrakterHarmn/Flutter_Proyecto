import 'dart:convert';

import 'package:alquiler_vehiculos/chatbot/assistant_context.dart';
import 'package:alquiler_vehiculos/chatbot/chat_sheet.dart';
import 'package:alquiler_vehiculos/chatbot/gemini_service.dart';
import 'package:alquiler_vehiculos/models/payment_method.dart';
import 'package:alquiler_vehiculos/models/solicitud_reserva.dart';
import 'package:alquiler_vehiculos/models/vehiculo.dart';
import 'package:alquiler_vehiculos/state/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String sse(List<String> chunks) => chunks
    .map(
      (c) =>
          'data: ${jsonEncode({
            'candidates': [
              {
                'content': {
                  'parts': [
                    {'text': c},
                  ],
                  'role': 'model',
                },
              },
            ],
          })}\n\n',
    )
    .join();

final Vehiculo car = AppController.catalogoDemo.first;

final reservation = SolicitudReserva(
  id: 'r1',
  vehiculoId: car.id,
  vehiculoNombre: car.nombre,
  tipo: car.tipo,
  inicio: DateTime(2026, 12, 20),
  fin: DateTime(2026, 12, 23),
  dias: 3,
  tarifaDiaria: 100,
  total: 300,
  lugarId: 'x',
  empresaNombre: 'Renta Cusco',
  empresaDireccion: 'Av. Sol',
  estado: 'request_pending',
  facturaId: 'FAC-1',
  pais: 'Perú',
  cliente: 'Cliente Secreto Pérez',
  paymentMethod: PaymentMethod.cash,
);

void main() {
  group('marcas de vehículos en la respuesta', () {
    test('quita las marcas y devuelve los ids sin repetir', () {
      final r = extractVehicleRefs(
        'Te recomiendo el **Kia** [[v:kia-1]]\nY el Yaris [[v:yaris]] [[v:kia-1]]',
      );
      expect(r.vehicleIds, ['kia-1', 'yaris']);
      expect(r.text, 'Te recomiendo el Kia\nY el Yaris');
    });

    test('oculta una marca que todavía está llegando por el stream', () {
      expect(extractVehicleRefs('Prueba el Kia [[v:ki').text, 'Prueba el Kia');
    });
  });

  group('contexto del asistente', () {
    final prompt = AssistantContext(
      vehicles: AppController.catalogoDemo,
      reservations: [reservation],
      now: DateTime(2026, 12, 10),
    ).build();

    test('incluye el catálogo con id, precio y empresa', () {
      expect(prompt, contains('id=${car.id}'));
      expect(prompt, contains('por día'));
      expect(prompt, contains('AUTOS AUTOMÁTICOS'));
      expect(prompt, contains('transmisión: manual'));
      expect(
        prompt,
        contains('CATÁLOGO (${AppController.catalogoDemo.length}'),
      );
    });

    test('resume las reservas y su pago sin datos personales', () {
      expect(prompt, contains('Renta Cusco'));
      expect(prompt, contains('pendiente'));
      expect(prompt, contains(PaymentMethod.cash.label));
      expect(prompt, isNot(contains('Cliente Secreto')));
    });
  });

  group('GeminiService', () {
    test('lee el streaming SSE y reenvía el historial', () async {
      final bodies = <Map<String, dynamic>>[];
      final client = MockClient((request) async {
        expect(request.headers['x-goog-api-key'], 'clave-test');
        expect(request.url.queryParameters['alt'], 'sse');
        bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
        return http.Response(sse(['Hola, ', 'te ayudo.']), 200);
      });
      final service = GeminiService(
        systemPrompt: () => 'PROMPT',
        client: client,
        apiKey: 'clave-test',
        model: 'modelo-test',
      );

      expect(await service.sendMessageStream('uno').toList(), [
        'Hola, ',
        'te ayudo.',
      ]);
      await service.sendMessageStream('dos').toList();

      expect(bodies.first['systemInstruction']['parts'][0]['text'], 'PROMPT');
      final contents = bodies.last['contents'] as List;
      expect(contents.map((c) => c['role']), ['user', 'model', 'user']);
      expect(contents[1]['parts'][0]['text'], 'Hola, te ayudo.');
    });

    test(
      'un error 429 da un mensaje claro y no se guarda en el historial',
      () async {
        var calls = 0;
        final service = GeminiService(
          systemPrompt: () => '',
          apiKey: 'k',
          client: MockClient((request) async {
            calls++;
            if (calls == 1) return http.Response('quota', 429);
            final contents = jsonDecode(request.body)['contents'] as List;
            expect(contents, hasLength(1));
            return http.Response(sse(['ok']), 200);
          }),
        );
        await expectLater(
          service.sendMessageStream('hola').toList(),
          throwsA(
            isA<GeminiException>().having(
              (e) => e.message,
              'message',
              contains('límite'),
            ),
          ),
        );
        expect(await service.sendMessageStream('otra vez').toList(), ['ok']);
      },
    );

    test('sin clave no hace ninguna petición', () async {
      final service = GeminiService(
        systemPrompt: () => '',
        apiKey: '',
        client: MockClient((_) async => fail('no debía llamar')),
      );
      await expectLater(
        service.sendMessageStream('hola').toList(),
        throwsA(isA<GeminiException>()),
      );
    });
  });

  group('ChatSheet', () {
    Widget sheet({
      required http.Client client,
      bool configured = true,
      void Function(Vehiculo)? onOpen,
    }) => MaterialApp(
      home: Scaffold(
        body: ChatSheet(
          vehicles: AppController.catalogoDemo,
          systemPrompt: () => '',
          onOpenVehicle: onOpen ?? (_) {},
          configured: configured,
          service: GeminiService(
            systemPrompt: () => '',
            apiKey: 'k',
            client: client,
          ),
        ),
      ),
    );

    testWidgets('una sugerencia envía la pregunta y el vehículo es un botón', (
      tester,
    ) async {
      Vehiculo? opened;
      await tester.pumpWidget(
        sheet(
          client: MockClient(
            (_) async => http.Response(
              sse(['Te conviene el ${car.nombre} ', '[[v:${car.id}]]']),
              200,
            ),
          ),
          onOpen: (v) => opened = v,
        ),
      );
      await tester.tap(find.text(ChatSheet.suggestions.first));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Te conviene el ${car.nombre}'),
        findsOneWidget,
      );
      expect(find.textContaining('[[v:'), findsNothing);
      await tester.tap(find.byType(ActionChip).last);
      expect(opened?.id, car.id);
    });

    testWidgets('sin clave avisa y bloquea el envío', (tester) async {
      await tester.pumpWidget(
        sheet(
          configured: false,
          client: MockClient((_) async => fail('no debía llamar')),
        ),
      );
      expect(find.textContaining('GEMINI_API_KEY'), findsOneWidget);
      final send = tester.widget<IconButton>(find.byType(IconButton).last);
      expect(send.onPressed, isNull);
    });
  });
}
