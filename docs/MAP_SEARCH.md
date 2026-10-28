# Búsqueda de empresas y tiempos de espera

La reserva consulta empresas registradas en OpenStreetMap mediante Overpass.
El mapa web se dibuja con flutter_map; que el mapa se vea no garantiza que el
servicio independiente de búsqueda responda o tenga locales en esa zona.

La consulta anterior podía consumir 24 segundos por servidor, hasta 48 segundos.
Ahora se esperan como máximo 8 segundos por servidor, con un único respaldo:
aproximadamente 16 segundos de red en total. El límite incluye recibir el cuerpo
de la respuesta. Al agotarse, se aborta la petición real del navegador.
No se reintenta automáticamente un error 429 de saturación del servicio.

Los resultados con empresas se reutilizan durante 15 minutos; los vacíos durante
2 minutos. Una búsqueda anterior más amplia solo sustituye otra más pequeña si
cubre completamente su área. Los resultados se filtran por la distancia real al
punto actual, incluso en el respaldo sin conexión. Son locales encontrados, no
una confirmación de inventario ni de disponibilidad para alquilar.

Al repetir la misma consulta se conservan los resultados visibles mientras carga.
El panel muestra un mensaje durante la espera y los avisos sobre búsquedas
anteriores. Consultas distintas no muestran resultados de otra ubicación o tipo.
El controlador también impide enviar dos búsquedas simultáneas.

Para probar en web, detén la ejecución anterior y conserva el mismo origen:

```powershell
cd D:\Exposicion\alquiler_vehiculos
flutter run -d web-server --web-hostname=localhost --web-port=7357
```

Abre o recarga `http://localhost:7357`. Si usas un sitio publicado, debes volver
a publicar el contenido de `build/web` para que otras personas reciban el cambio.
Consulta [Analytics y Hosting](ANALYTICS_HOSTING.md) para actualizar el sitio.

Prueba con radio de 3 km y «Buscar aquí». Si el servicio no responde, la espera
termina con un aviso y permite reintentar. Que no haya locales registrados no
impide registrar la licencia, pero no permite elegir una empresa inexistente.

Pruebas: conexiones bloqueadas, cuerpo de respuesta bloqueado, aborto de ambas
peticiones, caché, radios y búsquedas simultáneas en
`test/company_search_latency_test.dart`.

Fuentes: [Overpass API](https://wiki.openstreetmap.org/wiki/Overpass_API),
[peticiones cancelables de Dart HTTP](https://pub.dev/documentation/http/latest/http/AbortableRequest-class.html).
