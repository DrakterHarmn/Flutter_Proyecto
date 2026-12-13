> Actualización: Gestión de empresa y el envío/seguimiento empresarial se retiraron de la aplicación por ahora. Se mantienen la sincronización de cuenta, la aceptación del cliente y el PDF. La documentación del módulo empresarial que aparece más abajo es una referencia futura, no una funcionalidad disponible.

# Renta Autos

[![CI](https://github.com/DrakterHarmn/Flutter_Proyecto/actions/workflows/ci.yml/badge.svg)](https://github.com/DrakterHarmn/Flutter_Proyecto/actions/workflows/ci.yml)

Aplicación Flutter para Android y web con catálogo de vehículos, solicitudes de
alquiler, favoritos, perfil, licencias de conducir, formas de pago y búsqueda de
empresas de recojo.

Incluye registro e inicio de sesión con Firebase y aceptación explícita del cliente
antes de guardar una solicitud y generar su comprobante.

## Diseño de la aplicación

Interfaz adaptable con barra inferior animada: azul y blanco en modo claro, y coral sobre oscuro en modo oscuro. Inicio de sesión con fondo de llaves de auto, catálogo compacto, favoritos con fotografías, reservas y perfil renovados. El perfil permite editar nombre, país, celular y foto opcional, conservando los demás datos de la cuenta. Consulta [los detalles del diseño](docs/VISUAL_REFRESH.md).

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
- Registro en Perfil de una referencia Visa (titular, últimos cuatro dígitos y vencimiento),
  celulares de Yape/Plin y habilitación de efectivo. Solo los métodos registrados y
  vigentes aparecen al reservar; se conservan cifrados por usuario.
- Flujo de pago por pasos con resumen real, selección visual e instrucciones para
  coordinar cada método; la preferencia se guarda al confirmar la selección.
- Revisión del resumen y aceptación de condiciones e importe antes de confirmar.
- Constancia de aceptación cifrada con fecha, importe en céntimos y versión de
  condiciones; visible en el comprobante y en las solicitudes.
- Analytics para pantallas y acciones seleccionadas, y configuración de Hosting.
- Confirmación de la solicitud con la huella o el PIN del teléfono; el comprobante
  y el PDF indican cuando la aceptación quedó verificada por el dispositivo.
- Métodos de pago como zona protegida: Perfil → Métodos de pago pide huella o PIN.
- Acta de entrega y devolución por reserva: huella → foto → ubicación y hora →
  registro. Si se cancela un paso no se guarda nada.
- «Cómo llegar en vivo»: seguimiento de la posición hacia la sede de recojo, con
  aviso de batería baja leído desde Kotlin.

## Capacidades nativas

| Función | Paquete o canal | Archivo principal |
| --- | --- | --- |
| Huella / PIN | `local_auth` 3.x | `lib/services/device_auth.dart` |
| Acta con foto, ubicación y hora | `image_picker`, `geolocator` | `lib/screens/vehicle_inspection_screen.dart` |
| Seguimiento en vivo | `geolocator` (`getPositionStream`), `flutter_map` | `lib/screens/pickup_route_screen.dart` |
| Batería | Canal propio `renta/device` (`getBatteryLevel`) | `MainActivity.kt`, `lib/services/device_battery.dart` |

- `MainActivity` extiende `FlutterFragmentActivity` (el diálogo de huella usa
  fragmentos) y `LaunchTheme` usa `Theme.AppCompat.DayNight.NoActionBar`.
- El Manifest declara `USE_BIOMETRIC` además de los permisos de ubicación.
- Las actas se guardan solo en el dispositivo: la lista cifrada con el Android
  Keystore en `vehicle_inspections/<uid>.enc` y cada foto cifrada aparte.
- En la web no hay huella: la solicitud se envía sin la marca de verificación y
  el acta no se muestra.
- Para probar en el emulador: configurar PIN, registrar una huella
  (⋯ → Fingerprint), fijar una ubicación o reproducir una ruta (⋯ → Location) y
  cambiar el nivel de batería (⋯ → Battery). Después de cambiar Kotlin o el
  Manifest, detener y volver a ejecutar `flutter run`.

## Asistente Renta Bot

Chat con Gemini (botón del robot en Inicio y Reservas) con respuesta en streaming,
memoria de la conversación y sugerencias rápidas.

- Busca vehículos en el catálogo real (agrupado por tipo y transmisión, ordenado
  por precio) y muestra botones que abren el detalle para reservar.
- Compara precios entre empresas y estima totales (precio por día × días).
- Resume las reservas y su estado de pago. La app no cobra: el pago se coordina
  con la empresa tras su confirmación.
- Privacidad: no envía nombre, licencias, celulares ni datos de tarjetas.
- Código en `lib/chatbot/` (HTTP + SSE, sin SDK); pruebas en `test/chatbot_test.dart`.

Configuración:

1. Crear una clave en [Google AI Studio](https://aistudio.google.com/api-keys).
2. Copiar `gemini.env.example` como `gemini.env` y pegar la clave
   (`gemini.env` está en `.gitignore`).
3. Ejecutar con `--dart-define-from-file=gemini.env` (ya incluido en
   `.vscode/launch.json` y en `run_phone.ps1`).

El modelo predeterminado es `gemini-flash-lite-latest` (respuesta en ~1 s); se puede
cambiar con `GEMINI_MODEL` en `gemini.env`. La clave queda dentro de la app
compilada: es adecuado para la demostración académica, pero **no se debe publicar
en Firebase Hosting una build web compilada con la clave**. Para producción, la
llamada debe pasar por Firebase AI Logic o una Cloud Function.

## CI/CD con GitHub Actions

| Workflow | Cuándo corre | Qué hace |
| --- | --- | --- |
| `.github/workflows/ci.yml` | Push a `main`, cada Pull Request o manual | `flutter analyze` → `flutter test` → APK de depuración (artefacto `apk-debug`). El build solo corre si las pruebas pasan. |
| `.github/workflows/release.yml` | Tag `v*` (por ejemplo `v1.0.0`) | Pruebas → keystore desde Secrets → AAB y APK firmados y ofuscados → GitHub Release. |

Ambos usan Flutter 3.47.6 (la misma versión local) y Java 17.

Firma: `android/app/build.gradle.kts` lee `android/key.properties` si existe; si no,
el build de release usa la firma de depuración. `key.properties` y `*.jks` están
en `android/.gitignore`. El keystore se guarda fuera del proyecto.

Secrets del repositorio (Settings → Secrets and variables → Actions):

| Secret | Obligatorio | Valor |
| --- | --- | --- |
| `KEYSTORE_BASE64` | Sí | Keystore convertido a base64 (una sola línea) |
| `KEYSTORE_PASSWORD` | Sí | Contraseña del keystore |
| `KEY_PASSWORD` | Sí | La misma contraseña (formato PKCS12) |
| `KEY_ALIAS` | Sí | `upload` |
| `MAPS_API_KEY` | No | Clave de Google Maps |
| `GEMINI_API_KEY` | No | Activa Renta Bot en el APK publicado (la clave queda dentro del APK) |

Publicar una versión:

```powershell
git tag v1.0.0
git push origin v1.0.0
```

El identificador `com.example.alquiler_vehiculos` sirve para instalar el APK, pero
Play Store no acepta `com.example`: para publicar allí hay que cambiar el
`applicationId` y registrar la nueva app Android en Firebase.

## Datos locales y servicios de Firebase

El proyecto de Firebase utilizado es **`vehiculogestoralquiler`**. El identificador
Android se mantiene en **`com.example.alquiler_vehiculos`**.

| Componente | Responsabilidad |
| --- | --- |
| Firebase Core | Inicializa la configuración de Android o web. |
| Firebase Authentication | Administra las cuentas y las sesiones. |
| Cloud Firestore | Guarda la cuenta, su copia sincronizada y las solicitudes empresariales. |
| Firebase Analytics | Registra visitas a pantallas y determinadas acciones. |
| Firebase Hosting | Sirve los archivos de la aplicación web mediante HTTPS. |
| Drift / SQLite | Guarda las solicitudes, aceptaciones, favoritos, perfil local, licencias y preferencias. |

Drift utiliza un archivo local con separación lógica por propietario (`ownerId`).
No se crea un servidor ni un archivo de base de datos diferente por persona.
Las reglas de Firestore aíslan `users/{uid}` y `account_data/{uid}` y conservan la colección histórica `rental_users`.

Las cuentas autenticadas sincronizan sus datos mediante `account_data/{uid}`, con revisión transaccional y una copia local cifrada. Se necesita conexión al entrar y al guardar. Perfil → Sincronizar cuenta recupera cambios de otros equipos. Las reglas nuevas se publicaron el 30/10/2026 en `vehiculogestoralquiler`; la nueva web todavía requiere publicación.

Consulta [sincronización y configuración](docs/CLOUD_AND_BUSINESS.md) y [prueba con tus dos cuentas](docs/ACCEPTANCE_TWO_ACCOUNTS.md). Se conservan la aceptación del cliente y la exportación del comprobante a PDF. La gestión empresarial se ha retirado por ahora. El cliente coordina disponibilidad y pago directamente con la empresa.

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
flutter run -d chrome --web-port=7357 --dart-define-from-file=gemini.env
```

`--dart-define-from-file=gemini.env` activa Renta Bot (ver [Asistente Renta Bot](#asistente-renta-bot)).
En VS Code, la configuración «Renta Autos · Web (Chrome)» de `.vscode/launch.json` ya lo incluye.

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

Android y web utilizan **OpenStreetMap** con `flutter_map`, sin una clave de
Google Maps ni activar facturación de Places. El catálogo propio permite registrar,
editar, eliminar y buscar empresas reales por tipo de vehículo y distancia.
Se abre desde **Perfil → Catálogo de empresas** o **Mapa → Mi catálogo**.

El catálogo incluye 20 modelos públicos (12 autos y 8 motos) vinculados con dos empresas y sus sedes, además de los locales propios del usuario. [Fuentes y tarifas](docs/PUBLISHED_FLEET.md). Los datos se guardan
por identidad y se sincronizan con Firestore en las cuentas autenticadas.
Las calles requieren Internet para cargar; el listado propio puede consultarse sin
conexión. «Explorar OSM» es una búsqueda externa opcional con cobertura y disponibilidad
variables. [Guía del catálogo](docs/COMPANY_CATALOG.md).

## Flujo de solicitud y aceptación

1. El cliente selecciona vehículo y fechas.
2. Selecciona una licencia existente compatible y completa sus datos.
3. Elige empresa de recojo y forma de pago.
4. Revisa el resumen con tarifa, días, seguro, tasa de servicio y total estimado.
5. Marca las dos casillas de aceptación, inicialmente sin marcar.
6. Pulsa **Aceptar y generar comprobante**.

El controlador exige aceptación. Drift comprueba que el importe aceptado coincida
con el que se guardará; si cambia, se requiere otra revisión. La solicitud y su
aceptación se conservan por usuario y se sincronizan en las cuentas autenticadas. Cancelar conserva la constancia
histórica; las solicitudes antiguas no reciben una aceptación retroactiva.

La solicitud permanece pendiente de confirmación de la empresa. El documento generado
es un **comprobante de solicitud**, sin emisión de factura tributaria ni cobro real.
Visa, Yape, Plin y efectivo registran la coordinación; no se solicitan credenciales de tarjeta.
El flujo actual tampoco envía las solicitudes a las empresas.

Consulta [el detalle de la aceptación del cliente](docs/RESERVATION_APPROVAL.md).

## Base local y migraciones

El esquema actual de Drift es **versión 7**. La última migración agrega las relaciones de empresas/sedes y conserva la moneda y fuente de las cotizaciones, sin borrar perfiles, pagos, licencias ni solicitudes anteriores. Los cambios futuros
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
el acceso real, sigue la prueba documentada con tus dos cuentas propias.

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

Publicar Hosting permite abrir la app desde otras redes. Esta versión sincroniza la cuenta cuando se publican las nuevas reglas de Firestore. El panel empresarial requiere también las funciones desplegadas.

## Documentación y componentes anteriores

- [Firebase: configuración Android y web](docs/FIREBASE.md).
- [Authentication y datos por cuenta](docs/AUTHENTICATION.md).
- [Analytics y Hosting](docs/ANALYTICS_HOSTING.md).
- [Drift, migración y pruebas](docs/DRIFT_LOCAL.md).
- [Licencias de conducir sin fotografías](docs/DRIVER_LICENSES.md).
- [Aceptación del cliente](docs/RESERVATION_APPROVAL.md).
- [Flujo de métodos de pago](docs/PAYMENT_FLOW.md).
- [Métodos registrados en Perfil](docs/WALLET.md).
- [Búsqueda de empresas y mapas](docs/MAP_SEARCH.md).

`run_phone.cmd` sigue disponible como lanzador USB. El backend anterior se inicia
por separado con `dart run backend/server.dart` y no participa del almacenamiento
activo. El APK release conserva la firma debug de pruebas del proyecto; la publicación
en Google Play requiere configurar la firma de distribución.
