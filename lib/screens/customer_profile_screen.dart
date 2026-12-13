import '../l10n/app_strings.dart';
import '../widgets/country_picker_field.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../repositories/rental_repository.dart';
import '../state/app_controller.dart';
import '../data/usuario.dart';
import '../widgets/user_avatar.dart';
import '../services/profile_photo.dart';
import '../services/app_firebase.dart';

class CustomerProfileScreen extends StatefulWidget {
  const CustomerProfileScreen({
    super.key,
    required this.controller,
    this.forBooking = false,
  });
  final AppController controller;
  final bool forBooking;
  @override
  State<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _original =
      widget.controller.perfil ??
      RentalProfile(
        name: widget.controller.usuario.nombre,
        country: '',
        email: widget.controller.usuario.correo,
      );
  late final _name = TextEditingController(text: _original.name);
  late final _country = TextEditingController(text: _original.country);
  late final _phone = TextEditingController(text: _original.phone);
  late String _photo = _original.avatarData;
  bool _saving = false, _picking = false, _allowPop = false;
  String? _error;
  bool get _dirty =>
      _name.text.trim() != _original.name ||
      _country.text.trim() != _original.country ||
      _phone.text.trim() != _original.phone ||
      _photo != _original.avatarData;
  @override
  void dispose() {
    _name.dispose();
    _country.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    setState(() {
      _picking = true;
      _error = null;
    });
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file != null) {
        final photo = await ProfilePhoto.prepare(await file.readAsBytes());
        if (mounted) setState(() => _photo = photo);
      }
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo abrir la foto. Comprueba el permiso de cámara o elige otra imagen.',
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.controller.saveProfile(
        _original.copyWith(
          name: _name.text.trim(),
          country: _country.text.trim(),
          phone: _phone.text.trim(),
          avatarData: _photo,
        ),
      );
      if (mounted) {
        setState(() => _allowPop = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.pop(context, true);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No se pudo guardar. Revisa la conexión y vuelve a intentarlo.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _leave() async {
    if (_saving || _picking) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr(context, '¿Salir sin guardar?')),
        content: Text(
          tr(
            context,
            'Tienes cambios en tu perfil que aún no se han guardado.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr(context, 'Seguir editando')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr(context, 'Descartar')),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: _allowPop || (!_saving && !_picking && !_dirty),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            tr(
              context,
              widget.forBooking ? 'Completa tu perfil' : 'Editar perfil',
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            child: FilledButton.icon(
              key: const ValueKey('save-customer-profile'),
              onPressed:
                  _saving ||
                      _picking ||
                      (!_dirty &&
                          !widget.forBooking &&
                          widget.controller.perfil != null)
                  ? null
                  : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(
                tr(
                  context,
                  _saving
                      ? 'Guardando…'
                      : (widget.forBooking || widget.controller.perfil == null)
                      ? 'Guardar perfil'
                      : 'Guardar cambios',
                ),
              ),
            ),
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: Stack(
                      children: [
                        UserAvatar(
                          usuario: Usuario(
                            nombre: _name.text,
                            correo: _original.email,
                            fotoPath: _photo,
                          ),
                          size: 108,
                          selected: true,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: IconButton.filled(
                            tooltip: tr(context, 'Cambiar foto'),
                            onPressed: _saving || _picking
                                ? null
                                : () => _pick(ImageSource.gallery),
                            icon: const Icon(
                              Icons.camera_alt_outlined,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      tr(context, 'Elige una imagen que te represente'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    children: [
                      if (!kIsWeb)
                        OutlinedButton.icon(
                          onPressed: _saving || _picking
                              ? null
                              : () => _pick(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: Text(tr(context, 'Cámara')),
                        ),
                      OutlinedButton.icon(
                        onPressed: _saving || _picking
                            ? null
                            : () => _pick(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(tr(context, 'Galería')),
                      ),
                      if (_photo.isNotEmpty)
                        TextButton(
                          onPressed: _saving || _picking
                              ? null
                              : () => setState(() => _photo = ''),
                          child: Text(tr(context, 'Eliminar foto')),
                        ),
                    ],
                  ),
                  if (_picking)
                    const Padding(
                      padding: EdgeInsets.all(10),
                      child: LinearProgressIndicator(),
                    ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(context, 'Datos personales'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            key: const ValueKey('profile-name'),
                            controller: _name,
                            enabled: !_saving,
                            maxLength: 100,
                            onChanged: (_) => setState(() {}),
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            decoration: InputDecoration(
                              labelText: tr(context, 'Nombre completo'),
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) => trNullable(
                              context,
                              (v?.trim().length ?? 0) < 2
                                  ? 'Escribe tu nombre completo.'
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 12),
                          CountryPickerField(
                            key: const ValueKey('profile-country'),
                            value: _country.text,
                            enabled: !_saving,
                            onSelected: (country) =>
                                setState(() => _country.text = country),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: const ValueKey('profile-phone'),
                            controller: _phone,
                            enabled: !_saving,
                            maxLength: 24,
                            onChanged: (_) => setState(() {}),
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumber,
                            ],
                            decoration: InputDecoration(
                              labelText: tr(context, 'Celular (opcional)'),
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            validator: (v) => trNullable(
                              context,
                              (v?.trim().isNotEmpty ?? false) &&
                                      !RegExp(r'^\+?[0-9 ()-]{6,24}$')
                                          .hasMatch(v!.trim())
                                  ? 'Revisa el número de celular.'
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(context, 'Tu cuenta'),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.lock_outline),
                            title: Text(
                              widget.controller.usuario.correo.isEmpty
                                  ? 'Cuenta local'
                                  : widget.controller.usuario.correo,
                            ),
                            subtitle: Text(tr(context, 'Correo de acceso')),
                          ),
                          if (widget.controller.signOut != null)
                            TextButton.icon(
                              onPressed: _saving
                                  ? null
                                  : () async {
                                      try {
                                        await AppFirebase.auth
                                            .sendPasswordResetEmail(
                                              email: widget
                                                  .controller
                                                  .usuario
                                                  .correo,
                                            );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    tr(
                                                      context,
                                                      'Te enviamos instrucciones para cambiar tu contraseña.',
                                                    ),
                                                  ),
                                                ),
                                              );
                                        }
                                      } catch (_) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    tr(
                                                      context,
                                                      'No se pudo enviar el correo. Revisa tu conexión.',
                                                    ),
                                                  ),
                                                ),
                                              );
                                        }
                                      }
                                    },
                              icon: const Icon(Icons.key_outlined),
                              label: Text(tr(context, 'Cambiar contraseña')),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tr(
                      context,
                      'Tu nombre y país aparecerán en tus comprobantes. La foto es opcional.',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          tr(context, _error!),
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
