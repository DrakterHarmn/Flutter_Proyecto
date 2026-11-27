import 'profile_photo.dart';
import '../repositories/rental_repository.dart';

Map<String, Object?> profileToJson(RentalProfile v) => {
  'name': v.name.trim(),
  'avatarData': v.avatarData,
  'country': v.country.trim(),
  'documentType': v.documentType,
  'documentNumber': v.documentNumber.trim(),
  'phone': v.phone.trim(),
  'email': v.email.trim(),
  'address': v.address.trim(),
  'licenseNumber': v.licenseNumber.trim(),
  'licenseCategory': v.licenseCategory.trim(),
  'licenseRestrictions': v.licenseRestrictions.trim(),
  'licenseIssuedAt': v.licenseIssuedAt?.toIso8601String(),
  'licenseExpiresAt': v.licenseExpiresAt?.toIso8601String(),
  'licenseFrontPath': v.licenseFrontPath,
  'licenseBackPath': v.licenseBackPath,
};

RentalProfile profileFromJson(Map<String, dynamic> json) => RentalProfile(
  name: json['name'] as String? ?? '',
  avatarData: json['avatarData'] as String? ?? '',
  country: json['country'] as String? ?? '',
  documentType: json['documentType'] as String? ?? 'DNI',
  documentNumber: json['documentNumber'] as String? ?? '',
  phone: json['phone'] as String? ?? '',
  email: json['email'] as String? ?? '',
  address: json['address'] as String? ?? '',
  licenseNumber: json['licenseNumber'] as String? ?? '',
  licenseCategory: json['licenseCategory'] as String? ?? '',
  licenseRestrictions: json['licenseRestrictions'] as String? ?? '',
  licenseIssuedAt: DateTime.tryParse(json['licenseIssuedAt'] as String? ?? ''),
  licenseExpiresAt: DateTime.tryParse(
    json['licenseExpiresAt'] as String? ?? '',
  ),
  licenseFrontPath: json['licenseFrontPath'] as String?,
  licenseBackPath: json['licenseBackPath'] as String?,
);

void validateProfile(RentalProfile profile) {
  if (profile.avatarData.isNotEmpty &&
      ProfilePhoto.bytes(profile.avatarData) == null) {
    throw ArgumentError('La foto de perfil no es válida.');
  }

  if (profile.name.trim().length < 2 ||
      profile.name.trim().length > 100 ||
      profile.country.trim().isEmpty) {
    throw ArgumentError('Escribe un nombre y país válidos.');
  }
  final document = profile.documentNumber.trim();
  if (document.isNotEmpty &&
      !(profile.documentType == 'DNI'
          ? RegExp(r'^\d{8}$').hasMatch(document)
          : RegExp(r'^[a-zA-Z0-9]{6,12}$').hasMatch(document))) {
    throw ArgumentError('Revisa el formato del documento.');
  }
  if (profile.email.isNotEmpty &&
      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(profile.email.trim())) {
    throw ArgumentError('Escribe un correo válido.');
  }
  if (profile.licenseIssuedAt != null &&
      profile.licenseExpiresAt != null &&
      !profile.licenseExpiresAt!.isAfter(profile.licenseIssuedAt!)) {
    throw ArgumentError('El vencimiento debe ser posterior a la emisión.');
  }
}
