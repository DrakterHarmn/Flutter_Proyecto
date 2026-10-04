# Renta Autos - Flutter + OpenStreetMap

Aplicacion Flutter nativa para alquiler de autos y motos. Incluye inicio y filtros, detalle y cotizacion referencial, mapa de empresas cercanas, solicitudes e historial, favoritos, perfil y tema visual. No incluye notificaciones ni necesita claves de Google.

## Mapa y empresas cercanas

El mapa se muestra con `flutter_map` y teselas de OpenStreetMap. La busqueda por zona se realiza desde el backend de la PC mediante Overpass, usando etiquetas de OpenStreetMap: `amenity=car_rental` para autos y las etiquetas `amenity=motorcycle_rental` o `rental=motorcycle/moped` para motos.

Los resultados dependen de lo que la comunidad haya registrado en cada zona. Algunos puntos no tienen nombre o direccion completa; la aplicacion muestra los negocios que tienen nombre registrado y conserva distancia calculada desde el centro del mapa. Cada vista muestra la atribucion a OpenStreetMap y enlaza a sus terminos de copyright.

La app limita las consultas a un radio elegido por la persona y guarda resultados solo temporalmente en memoria del servicio (2 minutos). Las teselas del mapa usan el cache temporal del sistema Flutter en el dispositivo, limitado a 120 MB, para evitar volver a descargar las mismas imagenes. Favoritos, solicitudes, preferencias y datos de clientes no se guardan en el telefono.

Las instancias publicas de Overpass y las teselas OSM pueden limitar solicitudes o tener interrupciones; son adecuadas para esta exposicion y pruebas de bajo trafico, no son un SLA comercial.

## Datos fuera del telefono

Favoritos, solicitudes pendientes y tema se persisten en `backend/data/renta_autos_data.json`, dentro del proyecto en la PC. Las reservas no se confirman, no comprueban disponibilidad comercial y no cobran.

Para ejecutar solo el backend desde la carpeta del proyecto:

```powershell
$env:RENTAL_BIND_HOST = '0.0.0.0'
dart run backend/server.dart
```

## Ejecutar en un telefono Android

Conecta la PC y el telefono a la misma Wi-Fi, habilita Depuracion USB y ejecuta desde PowerShell:

```powershell
.\run_phone.ps1
```

El script encuentra la IPv4 de la PC, inicia el backend si esta detenido y lanza Flutter con esa URL. Si Windows Firewall pregunta, permite Dart en redes privadas. Si no se detecta el dispositivo, revisa `adb devices` y vuelve a conectar el cable USB. Al ejecutar desde el IDE, el valor inicial apunta a `http://192.168.1.9:8787` para la red actual. Si cambia la IP de la PC, usa `run_phone.ps1` o actualiza `API_BASE_URL`. Para emulador, ejecuta `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8787`.

El backend de demostracion no tiene autenticacion: mantenlo en una red privada de prueba, no lo publiques en Internet ni guardes datos personales reales.

## Ejecucion de escritorio

Para iniciar manualmente desde la carpeta del proyecto:

```powershell
dart run backend/server.dart
flutter run
```
