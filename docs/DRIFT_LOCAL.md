# Drift: ejecutar, migrar y comprobar

Proyecto: `D:\Exposicion\alquiler_vehiculos`.

## Integración terminada

`AppController` utiliza `DriftRentalRepository`. Las pantallas guardan y leen
vehículos, favoritos, reservas, perfil, licencia, soporte, tema, tarifas y caché
con Drift. El repositorio viejo de sqflite se conserva como referencia.

Hay un selector de Visa, Yape, Plin o efectivo en las solicitudes y una
preferencia en Perfil → Métodos de pago. Cada reserva conserva su forma de pago,
tarifa, seguro, tasa, total, factura y empresa de recojo, aunque luego cambien
las preferencias o tarifas. Las antiguas sin método muestran «Por coordinar».
La app no cobra, no pide datos de tarjeta ni envía solicitudes a las empresas.

## 1. Preparar el proyecto

Abre la carpeta completa en Android Studio o VS Code. Desde su terminal:

```powershell
cd D:\Exposicion\alquiler_vehiculos
flutter pub get
```

Los archivos generados están incluidos. Si editas las tablas, ejecutar
`dart run build_runner build`. No editar `database.g.dart` a mano.

## 2. Ejecutar en Android

```powershell
flutter devices
flutter run -d ID_DEL_DISPOSITIVO
```

Sustituye el ID por el real. En Android Studio también puedes seleccionar el
teléfono y ejecutar `lib/main.dart` con Run.

**No desinstales ni borres los datos antes de migrar.** Ejecuta sobre la misma
instalación. Se conserva el identificador de Android y el canal de Keystore.
Perder la instalación o su clave puede impedir recuperar los datos cifrados.

La primera apertura busca `renta_autos.db`, con esquema 1, 2 o 3, y lo lee en
modo de solo lectura. Importa a `alquiler_drift.sqlite`, en el directorio de
soporte de la app, mediante una transacción. Mantiene IDs, facturas, estados,
fechas, empresas y referencias a fotos. Convierte soles a céntimos enteros y
separa el perfil y la licencia conservando cifrado.

La marca `sqflite-to-drift:guest:v1` se guarda en `local_migrations` dentro de
la misma transacción. Al reiniciar no vuelve a importar ni duplica datos. Si
no hay base anterior, se crea el catálogo inicial. No se importan el JSON del
backend de la PC ni datos de otros equipos.

Si encuentra importes, fechas o referencias incoherentes, revierte la
importación completa y muestra un error de inicio con opción de reintentar.
No recalcula el historial ni muestra datos simulados para ocultar el fallo.
No borres bases para resolverlo: revisa el error y el registro afectado.

El archivo original queda conservado, pero no recibe cambios nuevos. Borrar
el perfil en Drift tampoco borra esa copia antigua. No regreses al repositorio
viejo esperando encontrar las solicitudes creadas después de migrar.

La configuración Android existente ya incluye `kotlin.incremental=false`.
No se cambiaron Java, Gradle, la firma ni la clave de Google Maps.

## 3. Comprobar los datos

1. Revisa favoritos, historial, tema y tarifas anteriores.
2. Crea una solicitud con fechas, empresa y forma de pago.
3. Revisa el pago en la reserva y su comprobante.
4. Cierra completamente y vuelve a abrir: debe mantenerse sin duplicaciones.
5. Cambia el pago preferido o las tarifas: la reserva anterior debe conservar los suyos.
6. Busca empresas con Internet y después comprueba la lista guardada sin conexión.

El catálogo y los datos guardados funcionan localmente. Buscar empresas nuevas
y cargar el mapa necesitan Internet. OpenStreetMap no confirma inventario o
disponibilidad de vehículos.

## 4. Ejecutar en navegador con un origen estable

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=7357
```

Abre manualmente `http://localhost:7357` en tu Chrome o Edge habitual. Usa el
mismo navegador, perfil, hostname y puerto para recuperar los datos. Otro puerto
es otro origen, con almacenamiento distinto. El Chrome temporal de
`flutter run -d chrome` puede usar un perfil de depuración diferente entre
sesiones; el comando anterior es mejor para comprobar persistencia.

En web, Drift utiliza OPFS o IndexedDB según el navegador. Si solo puede usar
memoria, la app muestra un error y no promete guardar. Perfil, licencia,
datos del cliente, reportes y fotos se cifran con AES-GCM y una clave no
extraíble guardada en IndexedDB del mismo origen. Este cifrado protege datos
guardados; no protege frente a código malicioso con acceso al mismo sitio.

El mapa web usa OpenStreetMap mediante `flutter_map`, sin clave de Google Maps.
Android mantiene Google Maps. GPS solicita permiso al navegador. Si configuras
`WEB_PORTAL_URL`, el portal se abre en una pestaña nueva en web.

Usa HTTPS al publicar; localhost sirve para desarrollo. No abras index.html
como archivo ni uses una IP por HTTP para el cifrado. Limpiar los datos del
sitio o perder la clave puede perder la información. Las claves y los datos de
Android y web son independientes.

## 5. Compilar para publicar

```powershell
flutter build web
```

Publica `build/web` completo mediante HTTPS, incluyendo `sqlite3.wasm`,
`drift_worker.dart.js` y `local_storage_crypto.js`. El servidor debe servir
`.wasm` como `application/wasm`. [Firebase Core](FIREBASE.md) está configurado
para Android y web. [Hosting y Analytics](ANALYTICS_HOSTING.md) permiten publicar
el sitio y medir su uso; los datos personales todavía no se sincronizan.
Después de publicarlo se podrá entrar desde otras laptops; **cada navegador
tendrá sus propios datos locales**. Hosting no sincroniza reservas o perfiles:
eso requeriría un backend o una base en la nube después.

## Esquema y alcance

Las tablas están en `lib/database/tables`: vehicles, reservations, favorites,
profiles, driver_licenses, support_records, company_searches, cached_companies
y local_migrations. El repositorio filtra los datos personales por `ownerId`.
La identidad actual es `guest`; no se agregó autenticación ni cuentas reales.

Drift usa `schemaVersion = 3`. Desde la versión 1 se añade el registro de
importaciones; desde la 2 se conservan las licencias cifradas existentes, se
permite registrar varios documentos por identidad y se añade una copia de la
licencia a cada nueva solicitud. Hay pruebas con ambos esquemas anteriores.
Esta versión es independiente de la versión 3 del archivo antiguo de sqflite.

El [módulo de licencias](DRIVER_LICENSES.md) está en Perfil → Licencia de conducir.
Los nuevos registros incluyen número, categoría, entidad emisora, fechas y
restricciones opcionales, sin fotografías. Los datos privados se cifran por
campo; la base completa no es SQLCipher. Las fotografías de soporte siguen
siendo una funcionalidad independiente.

Versiones de pubspec.lock: Drift 2.35.3, drift_flutter 0.3.1, drift_dev 2.35.2.
Recursos de la publicación oficial `drift-2.35.3`, con hashes verificados:

| Archivo | SHA-256 |
| --- | --- |
| sqlite3.wasm | efd308be92a34f3aa15f289a37f213b0230fd80888a1364326ee29579d892d37 |
| drift_worker.dart.js | a54b81412d4c4ab56653bb9e4c02912b0820bb37e2bba00722DDEF4D78083D4A |

## Pruebas y diagnóstico

```powershell
flutter analyze
flutter test
```

Las pruebas cubren importación de un archivo sqflite real, conservación del
origen, rollback y reintento, importación única, aislamiento de identidades,
precios/pagos históricos, caché y el selector de pagos.

Para comprobar únicamente la conexión, sin importar datos anteriores:

```powershell
flutter run -d ID_DEL_DISPOSITIVO -t tool/check_local_database.dart
```

Para comprobar web con datos de diagnóstico separados:

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=7358 -t tool/check_web_storage.dart
```

Abre `http://localhost:7358`: muestra `written` la primera vez y `persisted`
al recargar o cerrar y reabrir el mismo navegador. Comprueba cifrado, rechazo de
datos alterados, fotos, favoritos, perfil, licencia, reserva e importes.

Fuentes: [Drift](https://drift.simonbinder.eu/setup/),
[migraciones](https://drift.simonbinder.eu/migrations/),
[web](https://drift.simonbinder.eu/platforms/web/),
[recursos](https://github.com/simolus3/drift/releases/tag/drift-2.35.3),
[flutter_map](https://docs.fleaflet.dev/),
[Web Crypto](https://developer.mozilla.org/en-US/docs/Web/API/SubtleCrypto/encrypt).
