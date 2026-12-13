import 'package:flutter/material.dart';
import 'package:alquiler_vehiculos/database/database.dart';

/// Check only the new connection, without touching the old sqflite database.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  String result;
  try {
    await database.customSelect('SELECT 1 AS connection_check').getSingle();
    result = 'Drift disponible. Esquema ${database.schemaVersion}.';
  } catch (error) {
    result = 'No se pudo abrir Drift: $error';
  } finally {
    await database.close();
  }
  runApp(
    MaterialApp(
      home: Scaffold(body: Center(child: Text(result))),
    ),
  );
}
