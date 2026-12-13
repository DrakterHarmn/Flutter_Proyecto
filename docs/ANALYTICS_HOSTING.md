# Analytics y publicación web

Sitio: https://vehiculogestoralquiler.web.app
Proyecto: `vehiculogestoralquiler`.
Aplicación web: `1:97446371992:web:5493a1529dcb0ff140a6ed`.
Medición de Analytics: `G-TT6EZ4XBR2`.

## Qué se registra

`lib/services/app_analytics.dart` envía nombres de pantallas y parámetros
seleccionados. `lib/widgets/analytics_screen.dart` detecta la ruta visible,
los cambios entre pestañas y el regreso desde una pantalla de detalle.
Las pantallas que permanecen ocultas en el IndexedStack no generan visitas.

Pantallas: Inicio, Mapa, Reservas, Favoritos, Perfil, detalle de vehículo,
empresa de recojo, comprobante, listado y edición de licencias.

| Evento | Información enviada |
| --- | --- |
| `screen_view` | Nombre fijo de pantalla y clase Flutter |
| `vehicle_view` | ID del vehículo y tipo |
| `favorite_added`, `favorite_removed` | ID del vehículo |
| `reservation_request_saved` | Tipo de vehículo y duración en días |
| `reservation_request_cancelled` | Sin datos de la reserva |
| `company_search_completed` | Tipo, radio en km y cantidad de resultados |

Los eventos de favoritos y solicitudes se envían después de guardar
correctamente. No significan una compra ni una reserva confirmada por la empresa.
Un error de Analytics no interrumpe las operaciones de la aplicación.

El código de estos eventos no envía nombres, correos, teléfonos, documentos,
números o restricciones de licencia, fechas de alquiler, coordenadas GPS,
direcciones, mensajes de soporte, fotos ni datos de pago. El SDK también genera
sus estadísticas técnicas y de sesión habituales.

En Android se desactivó el seguimiento automático de pantallas nativas para
medir las pantallas Flutter de forma explícita.

## Consultar los resultados

En la consola del proyecto, abre Analytics → Realtime. Abre el sitio publicado,
navega entre Inicio y Perfil y deja la aplicación visible unos segundos.
El procesamiento del panel puede demorar; la prueba de red verifica el envío,
pero no garantiza una actualización instantánea del contador.

Para DebugView en web, ejecuta una compilación de diagnóstico:

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=7357 --dart-define=ANALYTICS_DEBUG=true
```

Para Android puedes activar el modo de depuración desde adb:

```powershell
adb shell setprop debug.firebase.analytics.app com.example.alquiler_vehiculos
```

Al terminar:

```powershell
adb shell setprop debug.firebase.analytics.app .none.
```

Las compilaciones públicas se realizan sin `ANALYTICS_DEBUG=true`.
Las pruebas automatizadas usan un receptor simulado y no envían estadísticas.

## Actualizar Hosting

Desde `D:\Exposicion\alquiler_vehiculos`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build web
firebase.cmd deploy --only hosting --project vehiculogestoralquiler
```

`firebase.json` conserva la configuración de FlutterFire y añade Hosting con
`build/web`, reescritura SPA y Content-Type correcto para SQLite WebAssembly.
Los archivos de entrada y main.dart.js se revalidan para recibir actualizaciones.
Si ves la versión anterior después de publicar, recarga con Ctrl+F5.
No sobrescribas web/index.html con la página de bienvenida de Firebase.

## Alcance de esta publicación

Hosting permite abrir la app desde otras redes y equipos. Analytics mide su uso.
Las reservas y datos personales siguen guardándose localmente en Drift/SQLite;
esta publicación no añade cuentas ni sincronización con Firestore.
Los datos guardados bajo localhost no se trasladan automáticamente al dominio
web.app, porque son orígenes distintos.

Fuentes: [Analytics](https://firebase.google.com/docs/analytics/get-started),
[pantallas](https://firebase.google.com/docs/analytics/screenviews),
[Hosting](https://firebase.google.com/docs/hosting/full-config).
