import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/usuario.dart';
import '../main.dart';
import '../services/app_analytics.dart';
import '../theme/app_theme.dart';

/// Replaces the entire application navigator when the identity changes.
class AuthShell extends StatelessWidget {
  const AuthShell({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.userChanges(),
    builder: (context, snapshot) {
      final user = snapshot.data;
      if (snapshot.connectionState == ConnectionState.waiting) {
        return MaterialApp(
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
  Future<void> _saveAccount() => FirebaseFirestore.instance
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
          analytics: AppAnalytics.firebase(),
        );
      }
      return MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: snapshot.hasError
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'No se pudo preparar tu cuenta. Comprueba la conexión y la configuración de Firestore.',
                        ),
                        FilledButton(
                          onPressed: () =>
                              setState(() => _ready = _saveAccount()),
                          child: const Text('Reintentar'),
                        ),
                        TextButton(
                          onPressed: () => FirebaseAuth.instance.signOut(),
                          child: const Text('Cerrar sesión'),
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
      final auth = FirebaseAuth.instance;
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
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.navy, AppTheme.blue],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: AutofillGroup(
                    child: Form(
                      key: _form,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.directions_car_rounded,
                            size: 48,
                            color: AppTheme.blue,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _register
                                ? 'Crea tu cuenta'
                                : 'Bienvenido de nuevo',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tus reservas, favoritos y licencias en tu espacio personal.',
                          ),
                          const SizedBox(height: 24),
                          if (_register) ...[
                            TextFormField(
                              controller: _name,
                              enabled: !_busy,
                              autofillHints: const [AutofillHints.name],
                              decoration: const InputDecoration(
                                labelText: 'Nombre',
                              ),
                              validator: (v) => (v?.trim().length ?? 0) < 2
                                  ? 'Introduce tu nombre'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            controller: _email,
                            enabled: !_busy,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'Correo electrónico',
                            ),
                            validator: (v) =>
                                RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                    .hasMatch(v?.trim() ?? '')
                                ? null
                                : 'Introduce un correo válido',
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _password,
                            enabled: !_busy,
                            obscureText: _hidden,
                            autofillHints: [
                              _register
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _hidden = !_hidden),
                                icon: Icon(
                                  _hidden
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (v) =>
                                (v?.length ?? 0) < (_register ? 8 : 1)
                                ? 'Usa al menos ${_register ? 8 : 1} caracteres'
                                : null,
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          if (_message != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(_message!),
                              ),
                            ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: _busy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    _register
                                        ? 'Crear cuenta'
                                        : 'Iniciar sesión',
                                  ),
                          ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _register = !_register;
                                    _message = null;
                                    _password.clear();
                                    _form.currentState?.reset();
                                  }),
                            child: Text(
                              _register
                                  ? 'Ya tengo una cuenta'
                                  : 'Crear una cuenta',
                            ),
                          ),
                          if (!_register)
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => _submit(reset: true),
                              child: const Text('Olvidé mi contraseña'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
