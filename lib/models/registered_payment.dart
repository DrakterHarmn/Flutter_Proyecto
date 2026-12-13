import 'payment_method.dart';

/// Local reference for coordination; not a tokenized or chargeable payment instrument.
class RegisteredPayment {
  const RegisteredPayment({
    required this.method,
    this.holder = '',
    this.last4 = '',
    this.expiryMonth,
    this.expiryYear,
    this.phone = '',
  });
  final PaymentMethod method;
  final String holder, last4, phone;
  final int? expiryMonth, expiryYear;
  String get maskedPhone => phone.length == 9
      ? '${phone.substring(0, 3)} *** ${phone.substring(6)}'
      : '';
  String get description => switch (method) {
    PaymentMethod.visa =>
      'Visa •••• $last4 · ${expiryMonth?.toString().padLeft(2, '0')}/$expiryYear',
    PaymentMethod.yape ||
    PaymentMethod.plin => '${method.label} · $maskedPhone',
    PaymentMethod.cash => 'Efectivo al recoger',
  };

  String? validationError({DateTime? now}) {
    final date = now ?? DateTime.now();
    if (method == PaymentMethod.visa) {
      if (holder.trim().length < 2 || holder.length > 100) {
        return 'Escribe el nombre del titular.';
      }
      if (!RegExp(r'^\d{4}$').hasMatch(last4)) {
        return 'Introduce solo los últimos 4 dígitos.';
      }
      if (expiryMonth == null ||
          expiryMonth! < 1 ||
          expiryMonth! > 12 ||
          expiryYear == null ||
          expiryYear! > date.year + 25 ||
          expiryYear! < date.year ||
          expiryYear == date.year && expiryMonth! < date.month) {
        return 'La tarjeta está vencida o la fecha no es válida.';
      }
      if (phone.isNotEmpty) return 'Datos de tarjeta inválidos.';
    } else if (method == PaymentMethod.yape || method == PaymentMethod.plin) {
      if (!RegExp(r'^9\d{8}$').hasMatch(phone)) {
        return 'El celular debe tener 9 dígitos y comenzar con 9.';
      }
      if (holder.isNotEmpty ||
          last4.isNotEmpty ||
          expiryMonth != null ||
          expiryYear != null) {
        return 'Datos de billetera inválidos.';
      }
    } else if (holder.isNotEmpty ||
        last4.isNotEmpty ||
        phone.isNotEmpty ||
        expiryMonth != null ||
        expiryYear != null) {
      return 'Efectivo no requiere datos de cuenta.';
    }
    return null;
  }

  Map<String, Object?> toJson() => {
    'method': method.id,
    'holder': holder,
    'last4': last4,
    'expiryMonth': expiryMonth,
    'expiryYear': expiryYear,
    'phone': phone,
  };
  factory RegisteredPayment.fromJson(Map<String, dynamic> value) =>
      RegisteredPayment(
        method: PaymentMethod.fromId(value['method'] as String)!,
        holder: value['holder'] as String? ?? '',
        last4: value['last4'] as String? ?? '',
        phone: value['phone'] as String? ?? '',
        expiryMonth: value['expiryMonth'] as int?,
        expiryYear: value['expiryYear'] as int?,
      );
}
