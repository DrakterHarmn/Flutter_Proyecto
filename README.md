# Renta Autos

Aplicacion Flutter nativa para alquilar autos y motos. Incluye catalogo, filtros, detalle, fechas, solicitud local, favoritos, perfil, tarifas de demostracion, mapa de Google y busqueda de locales de OpenStreetMap. No incluye cuentas, pagos ni notificaciones.

## Datos en el telefono

La app guarda catalogo, favoritos, solicitudes, perfil (solo si el usuario elige recordarlo), tema, cargos de demostracion y ultimas busquedas de locales en una base SQLite privada de Android. No escribe archivos en la carpeta publica del telefono ni sincroniza datos con la PC u otros dispositivos. Android tiene desactivadas las copias automaticas de los datos de esta app.

Los datos sobreviven al cierre y reinicio de la app. Desinstalarla o borrar su almacenamiento elimina la base local. Exporta o respalda manualmente los datos antes de desinstalar si necesitas conservarlos. Las solicitudes son registros de demostracion guardados localmente: no se envian a las empresas, no confirman disponibilidad y no procesan pagos.

El archivo anterior backend/data/renta_autos_data.json permanece en la PC y no se borra ni se importa automaticamente a esta version local. Los datos guardados ahi siguen separados de los nuevos datos del telefono.

## Google Maps y empresas cercanas

El mapa base requiere Internet y una clave restringida de Android con Maps SDK for Android habilitado. Agrega MAPS_API_KEY=TU_CLAVE al archivo ignorado android/local.properties y recompila.

Cuando el telefono tiene Internet, la busqueda de empresas consulta Overpass/OpenStreetMap directamente desde el telefono. La app guarda las ultimas busquedas en SQLite y puede mostrarlas sin Internet si la ubicacion actual esta cerca del area consultada. La cobertura depende de los datos colaborativos de OpenStreetMap. El mapa base de Google puede quedar vacio sin Internet aunque la lista cacheada siga disponible.

## Ejecutar en el Xiaomi por USB

Conecta el telefono, activa Depuracion USB y acepta la autorizacion que muestra Android. Desde PowerShell, en D:\Exposicion\alquiler_vehiculos ejecuta flutter devices y luego .\run_phone.cmd.

El lanzador no inicia un backend en la PC. Para iniciar el backend antiguo por separado, ejecuta dart run backend/server.dart. Esa API y su JSON no forman parte del almacenamiento de la app local.

## Pruebas y APK de uso personal

Desde la carpeta del proyecto ejecuta, en orden:
- flutter pub get
- flutter analyze
- flutter test
- flutter build apk --release
- adb install -r .\build\app\outputs\flutter-apk\app-release.apk

El proyecto firma el APK release con la clave debug para pruebas personales. No uses esa firma para publicar en Google Play. Si mas adelante cambias a una clave release, agrega su SHA-1 a las restricciones de la clave de Maps. No subas android/local.properties a Git.

## Probar el modo sin conexion

Busca locales una vez con Internet para llenar la cache. Despues activa modo avion y reabre la app. El catalogo, favoritos, reservas, perfil y tema deben estar disponibles. Las busquedas muestran resultados cacheados de ubicaciones cercanas si existen. No se puede hacer una busqueda nueva ni cargar teselas de Google Maps sin Internet.
