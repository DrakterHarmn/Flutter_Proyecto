import '../models/solicitud_reserva.dart';
import '../models/vehiculo.dart';

/// Arma el prompt de sistema con los datos actuales de la app.
///
/// Privacidad: solo se envían datos del catálogo y un resumen de las
/// reservas (vehículo, fechas, importe, estado y forma de pago). Nunca el
/// nombre del cliente, su licencia, su celular ni los datos de sus tarjetas.
class AssistantContext {
  const AssistantContext({
    required this.vehicles,
    required this.reservations,
    this.now,
  });

  final List<Vehiculo> vehicles;
  final List<SolicitudReserva> reservations;
  final DateTime? now;

  /// Para no exceder el tamaño del prompt si el catálogo crece mucho.
  static const maxVehicles = 80;

  static const _rules = '''
Eres "Renta Bot", el asistente de la app Renta Autos (Perú), que conecta a clientes con empresas de alquiler de autos y motos.

Cómo está organizada la app:
- Inicio: catálogo de autos y motos con buscador, filtros por categoría, lugar de recojo y fechas. Al tocar un vehículo se ve el detalle y el botón para reservar.
- Mapa: empresas de recojo cercanas.
- Reservas: solicitudes próximas e historial; cada una tiene comprobante (PDF), "Cómo llegar en vivo" y "Entrega y devolución" (acta con huella, foto, ubicación y hora).
- Perfil: datos del cliente, licencias de conducir, métodos de pago (Visa, Yape, Plin, efectivo), idioma y tema.

Cómo funcionan las reservas y los pagos:
- El cliente envía una SOLICITUD y la confirma con su huella o PIN. Queda "pendiente" hasta que la empresa confirma disponibilidad.
- La app NO cobra ni procesa pagos. El pago se coordina directamente con la empresa con el método elegido, solo después de que la empresa confirme. Recomienda no pagar antes de la confirmación.
- Para reservar se necesita una licencia vigente compatible (auto o moto) registrada en Perfil y un método de pago registrado.

Reglas de respuesta:
- Responde en español, claro y breve (máximo 5 frases o una lista corta). Texto plano, sin Markdown ni asteriscos.
- Usa SOLO los vehículos y precios del CATÁLOGO de abajo. Nunca inventes vehículos, empresas, precios ni disponibilidad. Si no hay nada que cumpla lo pedido, dilo y sugiere la alternativa más cercana del catálogo.
- Antes de recomendar, revisa en el catálogo que el vehículo cumpla TODOS los requisitos pedidos (tipo, transmisión, asientos, precio, empresa). Si ninguno los cumple todos, dilo claramente y ofrece el más parecido explicando qué requisito no cumple.
- Cuando recomiendes un vehículo, escribe la marca [[v:ID]] (con su id exacto) al final de la línea donde lo mencionas, sin repetir el nombre. Máximo 3 por respuesta. La app convierte esa marca en un botón.
- El total estimado de un alquiler es precio por día × días (sin seguros ni cargos extra, que la empresa confirma).
- Para comparar empresas, compara precios por día de vehículos similares y cuántas opciones tiene cada una.
- Si preguntan algo ajeno al alquiler de vehículos o a la app, di amablemente que solo puedes ayudar con eso.
- No pidas ni aceptes números de tarjeta, contraseñas ni documentos en el chat.''';

  /// Traduce los valores del catálogo (a veces en inglés) para que el
  /// modelo no se confunda al filtrar.
  static String _es(String value) => switch (value.trim().toLowerCase()) {
    'automatic' || 'automático' || 'automatico' => 'automática',
    'manual' => 'manual',
    'gasoline' || 'gasolina' => 'gasolina',
    'electric' || 'eléctrico' || 'electrico' => 'eléctrico',
    'diesel' || 'diésel' => 'diésel',
    'hybrid' || 'híbrido' => 'híbrido',
    _ => value,
  };

  String _vehicleLine(Vehiculo v) {
    final parts = <String>[
      'id=${v.id}',
      'nombre: ${v.nombre}',
      'tipo: ${v.tipo == 'motorcycle' ? 'moto' : 'auto'}',
      'categoría: ${v.categoria}',
      'precio: ${v.currencySymbol} ${v.precioDiario.toStringAsFixed(0)} por día',
      'transmisión: ${_es(v.transmision)}',
      'asientos: ${v.asientos}',
      if (v.cilindradaCc != null) 'cilindrada: ${v.cilindradaCc} cc',
      'combustible: ${_es(v.combustible)}',
      'empresa: ${v.companyName ?? 'sin empresa'}'
          '${v.branchName == null ? '' : ' (${v.branchName})'}',
    ];
    return '- ${parts.join(' | ')}';
  }

  static String _date(DateTime d) {
    final l = d.toLocal();
    return '${l.day.toString().padLeft(2, '0')}/${l.month.toString().padLeft(2, '0')}/${l.year}';
  }

  String _statusLabel(SolicitudReserva r, DateTime now) {
    if (r.estado == 'cancelled') return 'cancelada';
    if (r.estado == 'completed') return 'finalizada: vehículo devuelto';
    if (!r.fin.isAfter(now)) return 'finalizada';
    if (r.estado == 'request_pending') {
      return 'pendiente: la empresa aún no confirma; no se ha pagado nada';
    }
    return r.estado;
  }

  String _reservationLine(SolicitudReserva r, DateTime now) {
    final pay = r.paymentMethod?.label ?? 'por coordinar';
    return '- ${r.vehiculoNombre} con ${r.empresaNombre ?? 'empresa sin nombre'} · '
        '${_date(r.inicio)} a ${_date(r.fin)} (${r.dias} día(s)) · '
        'total estimado ${r.currencySymbol} ${r.total.toStringAsFixed(2)} · '
        'pago con $pay (se paga a la empresa, no verificado por la app) · '
        'estado: ${_statusLabel(r, now)}'
        '${r.approval?.verifiedByDevice == true ? ' · confirmada con huella' : ''}';
  }

  String build() {
    final now = this.now ?? DateTime.now();
    final shown = vehicles.take(maxVehicles).toList();
    final b = StringBuffer(_rules)
      ..writeln()
      ..writeln()
      ..writeln('Fecha de hoy: ${_date(now)}.')
      ..writeln()
      ..writeln('CATÁLOGO (${shown.length} vehículos):');
    if (shown.isEmpty) {
      b.writeln('- (vacío: todavía no hay empresas con flota registrada)');
    }
    // Agrupado y ordenado por precio: los modelos ligeros filtran mucho
    // mejor una lista ya separada por tipo y transmisión.
    final groups = <String, List<Vehiculo>>{};
    for (final v in shown) {
      final moto = v.tipo == 'motorcycle';
      final gear = _es(v.transmision);
      final label = switch (gear) {
        'automática' => moto ? 'MOTOS AUTOMÁTICAS' : 'AUTOS AUTOMÁTICOS',
        'manual' => moto ? 'MOTOS MANUALES' : 'AUTOS MANUALES',
        _ => moto ? 'MOTOS (otra transmisión)' : 'AUTOS (otra transmisión)',
      };
      groups.putIfAbsent(label, () => []).add(v);
    }
    for (final entry in groups.entries) {
      entry.value.sort((a, c) => a.precioDiario.compareTo(c.precioDiario));
      b
        ..writeln()
        ..writeln('${entry.key} (de menor a mayor precio):');
      for (final v in entry.value) {
        b.writeln(_vehicleLine(v));
      }
    }
    b
      ..writeln()
      ..writeln('RESERVAS DEL CLIENTE (${reservations.length}):');
    if (reservations.isEmpty) b.writeln('- (no tiene reservas)');
    for (final r in reservations) {
      b.writeln(_reservationLine(r, now));
    }
    return b.toString();
  }
}

/// Separa las marcas [[v:ID]] del texto que se muestra.
({String text, List<String> vehicleIds}) extractVehicleRefs(String raw) {
  final ids = <String>[];
  final pattern = RegExp(r'\[\[v:([^\]\s]+)\]\]');
  for (final m in pattern.allMatches(raw)) {
    final id = m.group(1)!;
    if (!ids.contains(id)) ids.add(id);
  }
  final text = raw
      .replaceAll(pattern, '')
      // Marca a medio llegar durante el streaming: "[[v:ab".
      .replaceAll(RegExp(r'\[\[[^\]]*$'), '')
      // Por si el modelo usa Markdown a pesar de la instrucción.
      .replaceAll('**', '')
      .replaceAll(RegExp(r'[ \t]+\n'), '\n')
      .trimRight();
  return (text: text, vehicleIds: ids);
}
