# Renta Autos

Aplicación Flutter para Android y web con catálogo, solicitudes de alquiler,
favoritos, tarifas, soporte y búsqueda de empresas de recojo. Usa Drift/SQLite
local. No incluye cuentas reales, sincronización, cobros ni envío de solicitudes
a las empresas.

Consulta la [guía de ejecución, migración y pruebas](docs/DRIFT_LOCAL.md) y el
[módulo de licencias sin fotografías](docs/DRIVER_LICENSES.md).

```powershell
flutter pub get
flutter devices
flutter run -d ID_DEL_DISPOSITIVO
```

En Android se importa automáticamente la base anterior de sqflite al abrir,
conservando el origen. No desinstales ni borres los datos antes de migrar.
El JSON de `backend/data/renta_autos_data.json` permanece separado y no se importa.

Para web, abre el enlace en un navegador habitual y conserva el mismo origen:

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=7357
```

Visita `http://localhost:7357`. Para publicar, compila con `flutter build web` y
sirve `build/web` completo mediante HTTPS. Cada navegador conserva sus propios
datos. Firebase Core está configurado para Android y web en
`vehiculogestoralquiler`; consulta la [guía de Firebase](docs/FIREBASE.md).
Analytics registra visitas y acciones. El sitio de Hosting es
[vehiculogestoralquiler.web.app](https://vehiculogestoralquiler.web.app).
Consulta la [guía de Analytics y publicación](docs/ANALYTICS_HOSTING.md).
La sincronización de los datos personales con la nube sigue pendiente.

Visa, Yape, Plin y efectivo se eligen al guardar una solicitud. La preferencia
está en Perfil → Métodos de pago. Solo se registra la coordinación; no se cobra
ni se piden credenciales de tarjeta.

Android conserva Google Maps, con `MAPS_API_KEY` en el archivo ignorado
`android/local.properties`. No subirlo a Git. En web se usa OpenStreetMap sin
clave de Google Maps. La búsqueda de empresas usa Overpass/OpenStreetMap y
guarda una caché de búsquedas anteriores. Mapa y búsquedas nuevas necesitan Internet.

Los datos privados y fotos usan Android Keystore en Android y Web Crypto con
IndexedDB en web. Borrar datos de la aplicación/sitio puede perder la base y su clave.

```powershell
dart run build_runner build
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

No editar `database.g.dart`. El esquema de Drift es versión 3; sus cambios futuros
requieren migraciones probadas. `run_phone.cmd` sigue disponible como lanzador USB.
El backend antiguo se inicia por separado con `dart run backend/server.dart` y
no participa del almacenamiento activo. El APK release sigue usando la firma
debug del proyecto para pruebas, que debe sustituirse para publicar en Google Play.
