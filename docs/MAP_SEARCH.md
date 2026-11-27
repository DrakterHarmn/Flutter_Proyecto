# Mapas y búsqueda de empresas

La app usa OpenStreetMap en Android y web. La búsqueda predeterminada es el catálogo
propio guardado por usuario en este dispositivo. No necesita Google Places ni una
cuenta de facturación de Google Maps. Consulta [Catálogo de empresas](COMPANY_CATALOG.md).

## Catálogo propio

«Registrar empresa» guarda un local real con dirección, coordenadas, tipo de vehículo
y contacto opcional. «Buscar aquí» filtra por radio y distancia. «Mi catálogo» permite
buscar todos los locales guardados, editarlos, eliminarlos y seleccionarlos.
No se incluyen empresas ficticias ni se anuncia verificación externa.

## Explorar OpenStreetMap (opcional)

«Explorar OSM» consulta Overpass, separado del servicio que dibuja las calles.
Incluye alquileres y venta (`shop=car`, `shop=motorcycle`), y distingue venta de alquiler.
Un local de venta requiere confirmar el servicio de alquiler antes de seleccionarlo.

La búsqueda externa espera como máximo 8 segundos por servidor, con un único respaldo,
aproximadamente 16 segundos de red en total. El límite incluye recibir el cuerpo.
Se abortan peticiones al agotar el tiempo y no se reintenta automáticamente un error 429.
Los resultados se reutilizan 15 minutos y los vacíos 2 minutos. Solo se reutiliza una zona
mayor si cubre la consultada y se filtra la distancia real. Prefijo de caché: vehicle-locals-v2.
Los fallos se muestran en el panel; el catálogo permanece independiente y utilizable.

No se abren búsquedas de Google Maps desde este selector. Los enlaces históricos
de direcciones no equivalen a consultas de Google Places.

## Web

Para conservar el mismo almacenamiento local al desarrollar:

```powershell
flutter run -d web-server --web-hostname=localhost --web-port=7357
```

Abre http://localhost:7357. Para actualizar un sitio publicado se debe compilar y
desplegar el nuevo build/web; modificar el código local no actualiza Hosting.

Referencias: [política de mapas](https://operations.osmfoundation.org/policies/tiles/)
y [Overpass](https://wiki.openstreetmap.org/wiki/Overpass_API).
