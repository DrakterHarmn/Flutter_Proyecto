Never _unsupported() =>
    throw UnsupportedError('Este almacenamiento requiere un navegador.');
Future<String> encrypt(String value) async => _unsupported();
Future<String> decrypt(String value) async => _unsupported();
Future<String> savePhoto(String value) async => _unsupported();
Future<String?> readPhoto(String value) async => _unsupported();
Future<void> deletePhoto(String value) async => _unsupported();
