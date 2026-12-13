# Renta Autos

Aplicación Flutter para Android y web con catálogo de vehículos, solicitudes de
alquiler, favoritos, perfil, licencias de conducir, formas de pago y búsqueda de
empresas de recojo.

Incluye registro e inicio de sesión con Firebase y aceptación explícita del cliente
antes de guardar una solicitud y generar su comprobante.

## Funcionalidades implementadas

- Registro con nombre, correo y contraseña; inicio de sesión, recuperación de
  contraseña y cierre de sesión desde Perfil.
- Documento de cuenta en Firestore: `users/{uid}`, con nombre, correo y fecha de
  actualización. Las contraseñas las administra Firebase Authentication.
- Reservas, favoritos, licencias y preferencias locales separados por el UID de
  cada cuenta. Los datos anteriores de invitado se conservan sin asignarlos
  automáticamente a un usuario nuevo.
- Licencias para auto, moto y mototaxi, sin fotografías del frente ni reverso.
  Al reservar se selecciona una compatible y vigente durante todo el alquiler.
- Elección de Visa, Yape, Plin o efectivo para coordinar el pago con el negocio.
- Revisión del resumen y aceptación de condiciones e importe antes de confirmar.
- Constancia de aceptación cifrada con fecha, importe en céntimos y versión de
  condiciones; visible en el comprobante y en las solicitudes.
- Analytics para pantallas y acciones seleccionadas, y configuración de Hosting.

## Datos locales y servicios de Firebase

El proyecto de Firebase utilizado es **`vehiculogestoralquiler`**. El identificador
Android se mantiene en **`com.example.alquiler_vehiculos`**.

| Componente | Responsabilidad |
| --- | --- |
| Firebase Core | Inicializa la configuración de Android o web. |
| Firebase Authentication | Administra las cuentas y las sesiones. |
| Cloud Firestore | Guarda el documento básico de cada cuenta en `users/{uid}`. |
| Firebase Analytics | Registra visitas a pantallas y determinadas acciones. |
| Firebase Hosting | Sirve los archivos de la aplicación web mediante HTTPS. |
| Drift / SQLite | Guarda las solicitudes, aceptaciones, favoritos, perfil local, licencias y preferencias. |

Drift utiliza un archivo local con separación lógica por propietario (`ownerId`).
No se crea un servidor ni un archivo de base de datos diferente por persona.
Las reglas de Firestore permiten a cada cuenta acceder únicamente a su documento
`users/{uid}` y conservan las reglas anteriores de la colección `rental_users`.

**Las reservas y demás datos locales todavía no se sincronizan entre dispositivos.**
Iniciar sesión con la misma cuenta en otra computadora no recupera los registros
guardados en el teléfono. En web, cada navegador y origen conserva su almacenamiento:
`localhost` y el dominio de Hosting tienen bases distintas.

## Ejecutar en otra máquina

### Requisitos

- Git y Flutter en el `PATH`, con un SDK de Dart compatible con `pubspec.yaml`
  (actualmente `^3.13.5`). Ejecutar `flutter doctor` para comprobar el entorno.
- Chrome para web.
- Android Studio, SDK de Android y un emulador o teléfono con depuración USB para Android.

Node.js y Firebase CLI se necesitan para publicar desde esa máquina; no son
necesarios para ejecutar el proyecto Flutter ya configurado.

### Descargar y preparar

Clona el repositorio y entra en la carpeta que contiene `pubspec.yaml`:

```powershell
git clone URL_DE_TU_REPOSITORIO
cd alquiler_vehiculos
flutter doctor
flutter pub get
```

Si el proyecto está dentro de una subcarpeta del repositorio, entra allí antes de
ejecutar Flutter. En Windows, si aparece el aviso de enlaces simbólicos, activa el
Modo de desarrollador desde Configuración:

```powershell
start ms-settings:developers
```

Comprueba que estén disponibles los archivos de configuración y recursos:

```text
lib/firebase_options.dart
lib/database/database.g.dart
android/app/google-services.json
web/sqlite3.wasm
web/drift_worker.dart.js
```

`database.g.dart` se genera con Drift; no se escribe manualmente. Si falta o cambian
las tablas, ejecuta:

```powershell
dart run build_runner build
```

Si faltan las configuraciones de Firebase, sigue [la guía de Firebase](docs/FIREBASE.md)
para obtener las correspondientes al mismo proyecto y al identificador Android actual.
Los archivos SQLite/WASM de web deben ser compatibles con las dependencias instaladas;
consulta [la guía de Drift](docs/DRIFT_LOCAL.md).

### Habilitar el acceso en Firebase

Esta configuración se realiza una vez por proyecto, no por cada máquina:

1. Abrir `vehiculogestoralquiler` en la consola de Firebase.
2. Entrar en **Authentication → Comenzar → Método de acceso**.
3. Habilitar **Correo electrónico/contraseña** y guardar. El enlace sin contraseña
   no es necesario para este flujo.
4. Comprobar los dominios autorizados para Hosting y agregar `localhost` si falta
   para las pruebas web.
5. Comprobar la base Firestore `(default)` y las reglas de `firestore.rules`.

La base Firestore y las reglas para las cuentas se prepararon durante la integración.
La activación del proveedor y la prueba de registro real deben comprobarse en la consola.
Antes de entrar, la app intenta guardar el documento de cuenta en Firestore; si falla,
ofrece reintentar o cerrar sesión. Este paso requiere conexión.

Consulta [la guía de autenticación y separación por usuario](docs/AUTHENTICATION.md).

### Web

```powershell
flutter run -d chrome --web-port=7357
```

Conserva el mismo origen y puerto para volver a usar los datos locales. Como alternativa:

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=7357
```

En ese caso, abre `http://localhost:7357` en el navegador.

### Android

Abre un emulador o conecta un teléfono y ejecuta:

```powershell
flutter devices
flutter run -d ID_DEL_DISPOSITIVO
```

Android utiliza Google Maps. Configura tu clave `MAPS_API_KEY` en
`android/local.properties`, que es un archivo local ignorado por Git. No copies las
rutas de SDK de otra computadora. En web se utiliza OpenStreetMap sin clave de Google Maps.
El mapa y las búsquedas nuevas de empresas requieren Internet; las búsquedas usan
Overpass/OpenStreetMap y conservan una caché local.

## Flujo de solicitud y aceptación

1. El cliente selecciona vehículo y fechas.
2. Selecciona una licencia existente compatible y completa sus datos.
3. Elige empresa de recojo y forma de pago.
4. Revisa el resumen con tarifa, días, seguro, tasa de servicio y total estimado.
5. Marca las dos casillas de aceptación, inicialmente sin marcar.
6. Pulsa **Aceptar y generar comprobante**.

El controlador exige aceptación. Drift comprueba que el importe aceptado coincida
con el que se guardará; si cambia, se requiere otra revisión. La solicitud y su
aceptación se conservan localmente por usuario. Cancelar conserva la constancia
histórica; las solicitudes antiguas no reciben una aceptación retroactiva.

La solicitud permanece pendiente de confirmación de la empresa. El documento generado
es un **comprobante de solicitud**, sin emisión de factura tributaria ni cobro real.
Visa, Yape, Plin y efectivo registran la coordinación; no se solicitan credenciales de tarjeta.
El flujo actual tampoco envía las solicitudes a las empresas.

Consulta [el detalle de la aceptación del cliente](docs/RESERVATION_APPROVAL.md).

## Base local y migraciones

El esquema actual de Drift es **versión 4**. La última migración agrega el registro
cifrado de aceptación y conserva las solicitudes anteriores. Los cambios futuros
de estructura requieren su migración y verificación.

En Android, la importación de la base anterior de sqflite conserva el archivo de
origen y corresponde a la identidad de invitado. No desinstales ni borres los datos
antes de migrar. El JSON de `backend/data/renta_autos_data.json` no se importa.

Los datos privados utilizan Android Keystore en Android y Web Crypto con IndexedDB
en web. Borrar los datos de la aplicación o del sitio puede eliminar la base y su clave.

## Verificación

Desde la raíz del proyecto:

```powershell
flutter analyze
flutter test
flutter build web
flutter build apk --debug
```

Las pruebas cubren persistencia, separación por propietario, licencias, pagos,
Analytics, aceptación explícita, cambios de importe y migraciones. Para comprobar
el acceso real, crea dos cuentas de prueba y verifica que sus datos estén separados.

## Publicación web

El sitio configurado es [vehiculogestoralquiler.web.app](https://vehiculogestoralquiler.web.app).
Su versión pública puede ser anterior a los últimos cambios del código local.

Con Node.js y Firebase CLI instalados y una cuenta con acceso al proyecto:

```powershell
firebase.cmd login
flutter build web
firebase.cmd deploy --only hosting --project vehiculogestoralquiler
```

`firebase.json` ya configura `build/web` como directorio público y la reescritura
a `index.html`; no hace falta repetir `firebase init hosting` en cada máquina.
Para publicar cambios de reglas de Firestore:

```powershell
firebase.cmd deploy --only firestore:rules --project vehiculogestoralquiler
```

Publicar Hosting permite abrir la app desde otras redes. La sincronización de las
reservas con la nube requiere una implementación adicional.

## Documentación y componentes anteriores

- [Firebase: configuración Android y web](docs/FIREBASE.md).
- [Authentication y datos por cuenta](docs/AUTHENTICATION.md).
- [Analytics y Hosting](docs/ANALYTICS_HOSTING.md).
- [Drift, migración y pruebas](docs/DRIFT_LOCAL.md).
- [Licencias de conducir sin fotografías](docs/DRIVER_LICENSES.md).
- [Aceptación del cliente](docs/RESERVATION_APPROVAL.md).
- [Búsqueda de empresas y mapas](docs/MAP_SEARCH.md).

`run_phone.cmd` sigue disponible como lanzador USB. El backend anterior se inicia
por separado con `dart run backend/server.dart` y no participa del almacenamiento
activo. El APK release conserva la firma debug de pruebas del proyecto; la publicación
en Google Play requiere configurar la firma de distribución.
