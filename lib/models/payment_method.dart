enum PaymentMethod {
  visa('visa', 'Visa', 'Coordina el pago con tarjeta con la empresa.'),
  yape(
    'yape',
    'Yape',
    'Solicita a la empresa su número o QR y verifica al destinatario.',
  ),
  plin(
    'plin',
    'Plin',
    'Solicita a la empresa su número o QR y verifica al destinatario.',
  ),
  cash(
    'cash',
    'Efectivo',
    'Coordina el pago y el comprobante al recoger el vehículo.',
  );

  const PaymentMethod(this.id, this.label, this.instructions);
  final String id, label, instructions;

  static PaymentMethod? fromId(String? value) {
    if (value == null) return null;
    return values.firstWhere(
      (method) => method.id == value,
      orElse: () => throw FormatException('Método de pago desconocido: $value'),
    );
  }
}
