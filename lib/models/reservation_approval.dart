/// Explicit acceptance of the displayed request, conditions and amount.
/// The record is local evidence, not approval by a rental company or a payment.
class ReservationApproval {
  const ReservationApproval({
    required this.acceptedAt,
    required this.totalCents,
    this.termsVersion = currentTermsVersion,
  });

  static const currentTermsVersion = 'request-review-v2';
  static const requestTerms =
      'Acepto los datos, fechas, importe estimado y forma de pago de esta solicitud. '
      'Entiendo que queda pendiente de confirmación de la empresa y que no se realizará un cobro desde la app.';
  static const amountTerms =
      'He revisado y acepto el importe estimado mostrado. Los conceptos indicados como por confirmar no están incluidos y requerirán mi aceptación si cambian el total.';

  String get acceptedAmountTerms => termsVersion == 'request-review-v1'
      ? 'He revisado y acepto el importe estimado, incluidos la tarifa, el seguro y la tasa de servicio mostrados.'
      : amountTerms;
  final DateTime acceptedAt;
  final int totalCents;
  final String termsVersion;

  void validate({required int expectedTotalCents}) {
    if (termsVersion != currentTermsVersion ||
        totalCents != expectedTotalCents ||
        totalCents < 0 ||
        acceptedAt.isAfter(DateTime.now().add(const Duration(minutes: 1)))) {
      throw StateError(
        'Los datos de la solicitud cambiaron. Revisa y acepta nuevamente el resumen.',
      );
    }
  }

  Map<String, Object> toJson() => {
    'acceptedAt': acceptedAt.toUtc().toIso8601String(),
    'totalCents': totalCents,
    'termsVersion': termsVersion,
  };

  factory ReservationApproval.fromJson(Map<String, dynamic> json) =>
      ReservationApproval(
        acceptedAt: DateTime.parse(json['acceptedAt'] as String),
        totalCents: json['totalCents'] as int,
        termsVersion: json['termsVersion'] as String,
      );
}
