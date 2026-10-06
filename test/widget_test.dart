import 'package:flutter_test/flutter_test.dart';
import 'package:alquiler_vehiculos/repositories/rental_repository.dart';

void main() {
  test('insurance and service fee are stored as integer cents', () {
    const pricing = RentalPricing(insuranceCents: 350, serviceFeeCents: 225);

    expect(pricing.insurance, 3.5);
    expect(pricing.serviceFee, 2.25);
  });
}
