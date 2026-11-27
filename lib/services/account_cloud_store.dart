import 'dart:convert';

import 'app_firebase.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

class AccountCopy {
  const AccountCopy(this.revision, this.data);
  final int revision;
  final Map<String, dynamic> data;
}

abstract interface class AccountCloudStore {
  Future<AccountCopy?> read();
  Future<void> write(Map<String, dynamic> data, int expectedRevision);
}

class AccountConflict implements Exception {
  @override
  String toString() =>
      'La cuenta cambió en otro equipo. Actualiza los datos y vuelve a realizar la operación.';
}

class FirestoreAccountStore implements AccountCloudStore {
  FirestoreAccountStore(String uid, {FirebaseFirestore? firestore})
    : _db = firestore ?? AppFirebase.firestore,
      _uid = uid;
  final FirebaseFirestore _db;
  final String _uid;
  DocumentReference<Map<String, dynamic>> get _ref =>
      _db.collection('account_data').doc(_uid);
  @override
  Future<AccountCopy?> read() async {
    final doc = await _ref
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    if (!doc.exists) return null;
    final data = doc.data()!;
    return AccountCopy(
      data['revision'] as int,
      Map<String, dynamic>.from(jsonDecode(data['payload'] as String) as Map),
    );
  }

  @override
  Future<void> write(Map<String, dynamic> data, int expectedRevision) async {
    final payload = jsonEncode(data);
    if (utf8.encode(payload).length > 750000) {
      throw StateError(
        'Tu historial supera el tamaño de sincronización. No se ha guardado el cambio; contacta con soporte.',
      );
    }
    await _db.runTransaction((tx) async {
      final current = await tx.get(_ref);
      if ((current.data()?['revision'] ?? 0) != expectedRevision) {
        throw AccountConflict();
      }
      tx.set(_ref, {
        'payload': payload,
        'revision': expectedRevision + 1,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
