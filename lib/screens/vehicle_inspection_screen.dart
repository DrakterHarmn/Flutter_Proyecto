import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_strings.dart';
import '../models/solicitud_reserva.dart';
import '../models/vehicle_inspection.dart';
import '../services/device_auth.dart';
import '../services/secure_photo_store.dart';
import '../services/vehicle_inspection_store.dart';

/// Toma la foto del vehículo. Se puede reemplazar en las pruebas.
typedef PhotoCapture = Future<Uint8List?> Function();

/// Obtiene la ubicación actual ya con los permisos resueltos.
typedef PositionReader = Future<Position> Function();

/// Acta de entrega y devolución del vehículo.
///
/// Un solo botón encadena: 1) huella/PIN, 2) foto, 3) ubicación y hora,
/// 4) registro. Si cualquier paso se cancela o falla, no se guarda nada.
class VehicleInspectionScreen extends StatefulWidget {
  const VehicleInspectionScreen({
    super.key,
    required this.reservation,
    required this.store,
    this.capturePhoto,
    this.readPosition,
    this.onReturned,
  });

  final SolicitudReserva reservation;
  final VehicleInspectionStore store;
  final PhotoCapture? capturePhoto;
  final PositionReader? readPosition;

  /// Se llama tras guardar la devolución para cerrar el alquiler (la
  /// reserva pasa a "Finalizada" y se mueve al historial).
  final Future<void> Function()? onReturned;

  @override
  State<VehicleInspectionScreen> createState() =>
      _VehicleInspectionScreenState();
}

class InspectionAbort implements Exception {
  const InspectionAbort(this.message, {this.openSettings = false});
  final String message;
  final bool openSettings;
  @override
  String toString() => message;
}

/// Pide la foto a la cámara del sistema y la deja por debajo de 1 MB.
Future<Uint8List?> captureVehiclePhoto() async {
  final photo = await ImagePicker().pickImage(
    source: ImageSource.camera,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 70,
  );
  if (photo == null) return null;
  return shrinkPhoto(await photo.readAsBytes());
}

/// Reduce la foto hasta que entre en el almacén cifrado (máximo 1 MB).
Uint8List shrinkPhoto(Uint8List bytes) {
  if (bytes.lengthInBytes <= SecurePhotoStore.maxBytes) return bytes;
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const InspectionAbort('No se pudo leer la foto tomada.');
  }
  var width = decoded.width > 1280 ? 1280 : decoded.width;
  var quality = 70;
  while (true) {
    final resized = img.copyResize(decoded, width: width);
    final out = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    if (out.lengthInBytes <= SecurePhotoStore.maxBytes) return out;
    if (quality > 40) {
      quality -= 15;
    } else if (width > 480) {
      width = (width * 0.75).round();
    } else {
      throw const InspectionAbort('La foto es demasiado pesada.');
    }
  }
}

/// Revisa el GPS y el permiso, como en el reto de ubicación.
Future<Position> readCurrentPosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const InspectionAbort(
      'Activa la ubicación (GPS) del teléfono para registrar el acta.',
    );
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    throw const InspectionAbort(
      'El permiso de ubicación está bloqueado. Habilítalo en Ajustes.',
      openSettings: true,
    );
  }
  if (permission == LocationPermission.denied) {
    throw const InspectionAbort(
      'Sin permiso de ubicación no se puede registrar el acta.',
    );
  }
  return Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 25),
    ),
  );
}

class _VehicleInspectionScreenState extends State<VehicleInspectionScreen> {
  List<VehicleInspection> _items = const [];
  bool _loading = true;
  String? _error;

  /// Paso en curso: 0 = ninguno, 1 huella, 2 foto, 3 ubicación, 4 registro.
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.store.forReservation(widget.reservation.id);
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
        _error = null;
      });
      // Devolución registrada antes de que existiera el cierre automático:
      // se cierra la reserva al abrir sus actas.
      if (widget.reservation.estado != 'completed' &&
          widget.reservation.estado != 'cancelled' &&
          items.any((i) => i.kind == InspectionKind.dropoff)) {
        await widget.onReturned?.call();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'No se pudieron leer las actas guardadas.';
      });
    }
  }

  bool get _hasPickup => _items.any((i) => i.kind == InspectionKind.pickup);
  bool get _returned =>
      widget.reservation.estado == 'completed' ||
      _items.any((i) => i.kind == InspectionKind.dropoff);

  void _notify(String message, {bool openSettings = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(context, message)),
        action: openSettings
            ? SnackBarAction(
                label: tr(context, 'Ajustes'),
                onPressed: Geolocator.openAppSettings,
              )
            : null,
      ),
    );
  }

  Future<void> _register(InspectionKind kind) async {
    if (_step != 0) return;
    try {
      // 1. Huella: ¿eres tú?
      setState(() => _step = 1);
      final auth = await DeviceAuth.instance.verify(
        'Confirma tu identidad para registrar la ${kind.label.toLowerCase()} del vehículo',
      );
      if (!auth.verified) {
        throw InspectionAbort(auth.message ?? 'Verificación no completada.');
      }

      // 2. Foto: evidencia del estado del vehículo.
      if (!mounted) return;
      setState(() => _step = 2);
      final photo = await (widget.capturePhoto ?? captureVehiclePhoto)();
      if (photo == null) {
        throw const InspectionAbort(
          'No se tomó ninguna foto. No se guardó nada.',
        );
      }

      // 3. Ubicación y hora: dónde y cuándo.
      if (!mounted) return;
      setState(() => _step = 3);
      final position = await (widget.readPosition ?? readCurrentPosition)();
      final takenAt = DateTime.now();

      // 4. Registro: se agrega a la lista.
      if (!mounted) return;
      setState(() => _step = 4);
      final record = await widget.store.add(
        reservationId: widget.reservation.id,
        kind: kind,
        photo: photo,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracyMeters: position.accuracy,
        takenAt: takenAt,
        verifiedByDevice: true,
      );
      if (!mounted) return;
      setState(() => _items = [record, ..._items]);
      if (kind == InspectionKind.dropoff) {
        // El acta ya quedó guardada; si cerrar la reserva falla se avisa,
        // pero la evidencia no se pierde.
        try {
          await widget.onReturned?.call();
          _notify(
            'Devolución registrada. El alquiler quedó finalizado y su comprobante pasó al Historial.',
          );
        } catch (error) {
          _notify(
            'Devolución registrada, pero no se pudo cerrar la reserva: $error',
          );
        }
      } else {
        _notify('${kind.label} registrada con foto, ubicación y hora.');
      }
    } on InspectionAbort catch (abort) {
      _notify(abort.message, openSettings: abort.openSettings);
    } on StateError catch (error) {
      _notify(error.message);
    } catch (error) {
      _notify('No se pudo registrar el acta: $error');
    } finally {
      if (mounted) setState(() => _step = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final r = widget.reservation;
    final busy = _step != 0;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Entrega y devolución'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            tr(context, r.vehiculoNombre),
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (r.empresaNombre != null)
            Text(
              tr(context, r.empresaNombre!),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          const SizedBox(height: 12),
          Text(
            tr(
              context,
              'Al recoger y al devolver el vehículo, registra su estado. Cada acta guarda una foto, la ubicación y la hora, y se confirma con tu huella o PIN. Te sirve como evidencia ante cualquier reclamo por daños.',
            ),
            style: text.bodySmall?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 16),
          if (_returned && !_loading)
            Card(
              color: scheme.secondaryContainer,
              child: ListTile(
                leading: const Icon(Icons.task_alt),
                title: Text(tr(context, 'Alquiler finalizado')),
                subtitle: Text(
                  tr(
                    context,
                    'El vehículo ya fue devuelto. Las actas quedan como evidencia y el comprobante está en el Historial.',
                  ),
                ),
              ),
            )
          else ...[
            _StepsIndicator(current: _step),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () => _register(InspectionKind.pickup),
                    icon: const Icon(Icons.key_rounded),
                    label: Text(tr(context, 'Registrar entrega')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy || !_hasPickup
                        ? null
                        : () => _register(InspectionKind.dropoff),
                    icon: const Icon(Icons.assignment_return_outlined),
                    label: Text(tr(context, 'Registrar devolución')),
                  ),
                ),
              ],
            ),
            if (!_hasPickup && !_loading)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  tr(
                    context,
                    'La devolución se habilita después de la entrega.',
                  ),
                  style: text.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
          const SizedBox(height: 20),
          Text(
            tr(context, 'Actas registradas'),
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Text(tr(context, _error!))
          else if (_items.isEmpty)
            Text(
              tr(context, 'Todavía no hay actas para esta reserva.'),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          else
            for (final item in _items)
              _InspectionTile(item: item, photos: widget.store.photos),
        ],
      ),
    );
  }
}

class _StepsIndicator extends StatelessWidget {
  const _StepsIndicator({required this.current});
  final int current;

  static const _steps = [
    (Icons.fingerprint, 'Huella'),
    (Icons.photo_camera_outlined, 'Foto'),
    (Icons.place_outlined, 'Ubicación y hora'),
    (Icons.playlist_add_check, 'Registro'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < _steps.length; i++)
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: current == i + 1
                      ? scheme.primary
                      : scheme.surfaceContainerHigh,
                  foregroundColor: current == i + 1
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                  child: current == i + 1
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_steps[i].$1, size: 20),
                ),
                const SizedBox(height: 4),
                Text(
                  tr(context, _steps[i].$2),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

String _two(int value) => value.toString().padLeft(2, '0');

String formatInspectionDate(DateTime value) {
  final local = value.toLocal();
  return '${_two(local.day)}/${_two(local.month)}/${local.year} '
      '${_two(local.hour)}:${_two(local.minute)}:${_two(local.second)}';
}

class _InspectionTile extends StatelessWidget {
  const _InspectionTile({required this.item, required this.photos});
  final VehicleInspection item;
  final SecurePhotoStore photos;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final coords =
        '${item.latitude.toStringAsFixed(6)}, ${item.longitude.toStringAsFixed(6)}';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 86,
                height: 86,
                child: FutureBuilder<Uint8List?>(
                  future: photos.read(item.photoName),
                  builder: (context, snapshot) {
                    final bytes = snapshot.data;
                    if (bytes == null) {
                      return ColoredBox(
                        color: scheme.surfaceContainer,
                        child: Icon(
                          Icons.photo_outlined,
                          color: scheme.onSurfaceVariant,
                        ),
                      );
                    }
                    return GestureDetector(
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => Dialog(
                          child: InteractiveViewer(child: Image.memory(bytes)),
                        ),
                      ),
                      child: Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: scheme.surfaceContainer,
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(context, item.kind.label),
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatInspectionDate(item.takenAt),
                    style: text.bodySmall,
                  ),
                  Text(
                    '$coords · ±${item.accuracyMeters.round()} m',
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (item.verifiedByDevice)
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user,
                          size: 14,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            tr(context, 'Confirmada con huella o PIN'),
                            style: text.labelSmall?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => launchUrl(
                      Uri.https('www.google.com', '/maps/search/', {
                        'api': '1',
                        'query': '${item.latitude},${item.longitude}',
                      }),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.map_outlined, size: 16),
                    label: Text(tr(context, 'Ver en el mapa')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
