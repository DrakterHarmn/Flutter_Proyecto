part of '../main.dart';

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);
  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    if (scope == null || scope.notifier == null) {
      throw FlutterError(
        'No se encontró el estado global de Renta Autos. '
        'Comprueba que la ruta se abra dentro de RentaApp.',
      );
    }
    return scope.notifier!;
  }
}

class AppGate extends StatelessWidget {
  const AppGate({super.key});
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    if (app.cargando && app.vehiculos.isEmpty) {
      return const Scaffold(body: _StartupSkeleton());
    }
    if (app.vehiculos.isEmpty) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'No se pudieron cargar los datos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  app.error ??
                      'Cierra y vuelve a abrir la aplicacion para reintentar.',
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: app.inicializar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Volver a intentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return const InicioScreen();
  }
}
