import '../l10n/app_strings.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/usuario.dart';
import '../services/app_firebase.dart';
import '../main.dart';
import '../services/app_analytics.dart';
import '../theme/app_theme.dart';

/// Replaces the entire application navigator when the identity changes.
class AuthShell extends StatelessWidget {
  const AuthShell({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: AppFirebase.auth.userChanges(),
    builder: (context, snapshot) {
      final user = snapshot.data;
      if (snapshot.connectionState == ConnectionState.waiting) {
        return MaterialApp(
          locale: AppStrings.locale.value,
          supportedLocales: const [Locale('es'), Locale('en'), Locale('pt')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.light(),
          home: const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
        );
      }
      if (user != null) {
        return _AccountReady(
          key: ValueKey('${user.uid}:${user.displayName}'),
          user: user,
        );
      }
      return MaterialApp(
        locale: AppStrings.locale.value,
        supportedLocales: const [Locale('es'), Locale('en'), Locale('pt')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const LoginScreen(),
      );
    },
  );
}

class _AccountReady extends StatefulWidget {
  const _AccountReady({super.key, required this.user});
  final User user;
  @override
  State<_AccountReady> createState() => _AccountReadyState();
}

class _AccountReadyState extends State<_AccountReady> {
  late Future<void> _ready = _saveAccount();
  Future<void> _saveAccount() => AppFirebase.firestore
      .collection('users')
      .doc(widget.user.uid)
      .set({
        'uid': widget.user.uid,
        'name': widget.user.displayName ?? '',
        'email': widget.user.email ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true))
      .timeout(const Duration(seconds: 20));

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _ready,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.done &&
          !snapshot.hasError) {
        return RentaApp(
          key: ValueKey(widget.user.uid),
          ownerId: widget.user.uid,
          usuario: Usuario(
            nombre: widget.user.displayName?.trim().isNotEmpty == true
                ? widget.user.displayName!
                : 'Mi cuenta',
            correo: widget.user.email ?? '',
          ),
          analytics: useFirebaseEmulators
              ? AppAnalytics()
              : AppAnalytics.firebase(),
        );
      }
      return MaterialApp(
        locale: AppStrings.locale.value,
        supportedLocales: const [Locale('es'), Locale('en'), Locale('pt')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: snapshot.hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          tr(
                            context,
                            'No se pudo preparar tu cuenta. Comprueba la conexión y la configuración de Firestore.',
                          ),
                        ),
                        FilledButton(
                          onPressed: () =>
                              setState(() => _ready = _saveAccount()),
                          child: Text(tr(context, 'Reintentar')),
                        ),
                        TextButton(
                          onPressed: () => AppFirebase.auth.signOut(),
                          child: Text(tr(context, 'Cerrar sesión')),
                        ),
                      ],
                    )
                  : const CircularProgressIndicator(),
            ),
          ),
        ),
      );
    },
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false, _busy = false, _hidden = true;
  String? _message;

  Future<void> _submit({bool reset = false}) async {
    if (_busy) return;
    if (reset) {
      if (!_email.text.trim().contains('@')) {
        setState(
          () => _message = 'Introduce tu correo para recuperar la contraseña.',
        );
        return;
      }
    } else if (!_form.currentState!.validate()) {
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final auth = AppFirebase.auth;
      if (reset) {
        await auth.sendPasswordResetEmail(email: _email.text.trim());
        if (mounted) {
          setState(
            () => _message =
                'Si existe una cuenta con ese correo, recibirás instrucciones.',
          );
        }
      } else if (_register) {
        final result = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        await result.user!.updateDisplayName(_name.text.trim());
      } else {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(
          () => _message = switch (e.code) {
            'email-already-in-use' =>
              'Ese correo ya está registrado. Inicia sesión.',
            'weak-password' => 'Elige una contraseña más segura.',
            'invalid-email' => 'El correo no es válido.',
            'operation-not-allowed' =>
              'Activa Correo/contraseña en Firebase Authentication.',
            'network-request-failed' => 'Comprueba tu conexión a internet.',
            'too-many-requests' =>
              'Demasiados intentos. Espera y vuelve a intentar.',
            _ => 'No se pudo acceder. Revisa el correo y la contraseña.',
          },
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _message =
              'No se pudo completar la operación. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final form = AutofillGroup(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              tr(context, _register ? 'Crea tu cuenta' : 'Inicia sesión'),
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                context,
                _register
                    ? 'Empieza a planear tu próximo recorrido.'
                    : 'Tus reservas y favoritos te esperan.',
              ),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            if (_register) ...[
              TextFormField(
                key: const ValueKey('auth-name'),
                controller: _name,
                enabled: !_busy,
                autofillHints: const [AutofillHints.name],
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: tr(context, 'Nombre completo'),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) => trNullable(
                  context,
                  (v?.trim().length ?? 0) < 2 ? 'Introduce tu nombre' : null,
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              key: const ValueKey('auth-email'),
              controller: _email,
              enabled: !_busy,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(
                labelText: tr(context, 'Correo electrónico'),
                hintText: tr(context, 'tu@correo.com'),
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (v) => trNullable(
                context,
                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v?.trim() ?? '')
                    ? null
                    : 'Introduce un correo válido',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('auth-password'),
              controller: _password,
              enabled: !_busy,
              obscureText: _hidden,
              autofillHints: [
                _register ? AutofillHints.newPassword : AutofillHints.password,
              ],
              decoration: InputDecoration(
                labelText: tr(context, 'Contraseña'),
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: tr(
                    context,
                    _hidden ? 'Mostrar contraseña' : 'Ocultar contraseña',
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (v) => trNullable(
                context,
                (v?.length ?? 0) < (_register ? 8 : 1)
                    ? 'Usa al menos ${_register ? 8 : 1} caracteres'
                    : null,
              ),
              onFieldSubmitted: (_) => _submit(),
            ),
            if (!_register)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _busy ? null : () => _submit(reset: true),
                  child: Text(tr(context, '¿Olvidaste tu contraseña?')),
                ),
              ),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    tr(context, _message!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              key: const ValueKey('auth-submit'),
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      tr(
                        context,
                        _register ? 'Crear cuenta' : 'Iniciar sesión',
                      ),
                    ),
            ),
            const SizedBox(height: 14),
            TextButton(
              key: const ValueKey('auth-switch'),
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _register = !_register;
                      _message = null;
                      _password.clear();
                      _form.currentState?.reset();
                    }),
              child: Text(
                tr(
                  context,
                  _register
                      ? 'Ya tengo una cuenta · Iniciar sesión'
                      : '¿Aún no tienes cuenta? Crear cuenta',
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      // Sin franja gris bajo el formulario: el fondo continúa la hoja blanca.
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 850;
          Widget hero(double height) => SizedBox(
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/branding/login_keys.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                  errorBuilder: (_, _, _) =>
                      const ColoredBox(color: AppTheme.navy),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xEB0E2236), Color(0x660E2236)],
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.all(wide ? 44 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTheme.amber,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.directions_car_rounded,
                                color: AppTheme.ink,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              tr(context, 'Renta Autos'),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          tr(
                            context,
                            'Autos en Lima y motos en Cusco, en un solo lugar',
                          ),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: wide ? 40 : 28,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tr(
                            context,
                            'Compara precios por día y envía tu solicitud a la empresa.',
                          ),
                          style: TextStyle(
                            color: const Color(0xFFD6DEE8),
                            fontSize: wide ? 18 : 14,
                            height: 1.45,
                          ),
                        ),
                        SizedBox(height: wide ? 24 : 34),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: hero(constraints.maxHeight)),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: form,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          return SingleChildScrollView(
            key: const ValueKey('auth-scroll'),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                hero((constraints.maxHeight * .36).clamp(280, 340)),
                Container(
                  width: double.infinity,
                  transform: Matrix4.translationValues(0, -24, 0),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 30, 24, 22),
                      child: form,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
