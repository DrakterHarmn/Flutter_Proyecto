# Firebase: Android y web

Proyecto local: `D:\Exposicion\alquiler_vehiculos`.
Proyecto Firebase: `vehiculogestoralquiler`.

Firebase Core se inicializa en `lib/main.dart`, antes de ejecutar la aplicación,
con `DefaultFirebaseOptions.currentPlatform`. FlutterFire generó las opciones
específicas de Android y web. No se necesita `npm install firebase` ni copiar
el SDK JavaScript en `web/index.html`.

## Aplicaciones registradas

| Plataforma | Identificador |
| --- | --- |
| Android: paquete conservado | `com.example.alquiler_vehiculos` |
| Android: Firebase App ID | `1:97446371992:android:5a3afaa9724cd28440a6ed` |
| Web: aplicación existente reutilizada | `1:97446371992:web:5493a1529dcb0ff140a6ed` |

La aplicación Android anterior, `com.example.flutter_application_1`, permanece
registrada en Firebase, pero su archivo de configuración no corresponde a este
proyecto. No se cambió el identificador de Android, para conservar su identidad
y los datos locales de instalaciones anteriores.

## Archivos

- `lib/firebase_options.dart`: configuración generada para cada plataforma.
- `android/app/google-services.json`: aplicación Android correcta.
- `android/settings.gradle.kts` y `android/app/build.gradle.kts`: complemento
  Google Services configurado por FlutterFire.
- `firebase.json`: relación de las aplicaciones y archivos generados.
- `pubspec.yaml`: dependencia `firebase_core`.

No se incluyeron credenciales de administrador ni claves de cuentas de servicio.
Estos archivos de cliente identifican la aplicación; no autorizan acceso a datos
privados. Los permisos de los futuros servicios deberán configurarse al integrarlos.

## Ejecutar

Detén la ejecución anterior; este cambio requiere volver a compilar.

```powershell
cd D:\Exposicion\alquiler_vehiculos
flutter pub get
flutter devices
flutter run -d ID_DEL_DISPOSITIVO
```

Para web, conserva el origen usado para recuperar la base local:

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=7357
```

Abre `http://localhost:7357`. La primera carga del SDK web de Firebase necesita
conexión a Internet. Para distribuir un sitio público se debe configurar y
publicar el hosting. La configuración está en `firebase.json`; consulta
[Analytics y Hosting](ANALYTICS_HOSTING.md).

## Reconfigurar en el futuro

Con Firebase CLI y FlutterFire CLI instalados y tu sesión iniciada:

```powershell
firebase.cmd login
flutterfire configure --project=vehiculogestoralquiler --platforms=android,web --android-package-name=com.example.alquiler_vehiculos --web-app-id=1:97446371992:web:5493a1529dcb0ff140a6ed
```

Si `flutterfire` no está en PATH:

```powershell
dart pub global run flutterfire_cli:flutterfire configure --project=vehiculogestoralquiler --platforms=android,web --android-package-name=com.example.alquiler_vehiculos --web-app-id=1:97446371992:web:5493a1529dcb0ff140a6ed
```

## Alcance

Esta integración registra e inicializa Firebase. Los perfiles, licencias,
favoritos y reservas siguen guardándose en Drift/SQLite. No se subieron datos
personales ni se crearon colecciones o reglas de Firestore. Tampoco se añadieron
cuentas, autenticación, cobros o sincronización entre dispositivos.
Analytics registra pantallas y acciones seleccionadas, sin enviar el contenido
de las reservas o licencias. Hosting publica los archivos de la aplicación.

El siguiente paso para datos compartidos es acordar el inicio de sesión y qué
datos pasarán a Cloud Firestore, con reglas por usuario y migración explícita.

Guía oficial: [Firebase para Flutter](https://firebase.google.com/docs/flutter/setup).
