import 'dart:js_interop';

@JS('rentaPrivate.encrypt')
external JSPromise<JSString> _encrypt(JSString value);
@JS('rentaPrivate.decrypt')
external JSPromise<JSString> _decrypt(JSString value);
@JS('rentaPrivate.savePhoto')
external JSPromise<JSString> _savePhoto(JSString value);
@JS('rentaPrivate.readPhoto')
external JSPromise<JSAny?> _readPhoto(JSString value);
@JS('rentaPrivate.deletePhoto')
external JSPromise<JSAny?> _deletePhoto(JSString value);

Future<String> encrypt(String value) async =>
    (await _encrypt(value.toJS).toDart).toDart;
Future<String> decrypt(String value) async =>
    (await _decrypt(value.toJS).toDart).toDart;
Future<String> savePhoto(String value) async =>
    (await _savePhoto(value.toJS).toDart).toDart;
Future<String?> readPhoto(String value) async =>
    (await _readPhoto(value.toJS).toDart as JSString?)?.toDart;
Future<void> deletePhoto(String value) async {
  await _deletePhoto(value.toJS).toDart;
}
