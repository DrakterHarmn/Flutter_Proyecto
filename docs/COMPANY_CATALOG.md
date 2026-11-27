# Catálogo de empresas y OpenStreetMap

## Uso

1. Reinicia la app tras actualizar el código; la base local migra automáticamente a versión 7.
2. Abre Mapa y mueve el mapa al local, usa GPS o escribe sus coordenadas.
3. Pulsa «Registrar empresa». Completa nombre, dirección, teléfono opcional y autos/motos.
4. Comprueba las coordenadas y confirma que consultaste el servicio de alquiler con el negocio.
5. Guarda. El local aparecerá en el mapa y la lista del catálogo cerca de la ubicación guardada.
6. «Buscar aquí» filtra las empresas propias por tipo y radio (3, 8 o 15 km), ordenadas por distancia.
7. «Mi catálogo» muestra todos los locales compatibles, incluso fuera del radio; permite buscarlos por nombre/dirección, editarlos, eliminarlos o seleccionarlos para el recojo.
8. También se administra desde Perfil → Catálogo de empresas.

El catálogo ahora incluye dos sedes publicadas ligadas a 20 modelos. Consulta [fuentes y alcance](PUBLISHED_FLEET.md). Las sedes publicadas son de solo lectura; puedes seguir registrando y administrando tus locales propios.

No se incluyen negocios inventados ni se consideran verificados por OpenStreetMap.
Cada registro es un local/sede; el mismo negocio puede registrar sedes diferentes.
Se impiden duplicados con el mismo nombre, dirección y punto aproximado.
El registro del local no confirma disponibilidad, inventario ni una reserva comercial.

## Mapa y búsqueda externa

Android y web renderizan OpenStreetMap mediante flutter_map; no se instancia
GoogleMap ni se consulta Places. No hace falta pagar el prepago de Google para este flujo.
Las calles se cargan desde tile.openstreetmap.org respetando atribución y condiciones.
No se precargan mapas masivos ni se promete disponibilidad de ese servicio público.

«Explorar OSM» conserva como opción la búsqueda Overpass de locales de venta/alquiler.
Sus resultados se identifican como externos y no se agregan al catálogo automáticamente.
Puede fallar o no tener cobertura; «Usar catálogo» vuelve al listado local sin depender de Overpass.
Se mantiene la confirmación para un local que solo figura como venta al seleccionarlo para alquilar.

## Persistencia

Drift v6 agrega catalog_companies con clave compuesta (owner_id, id), referencia a
profiles y datos cifrados por LocalDataCipher. CRUD y duplicados se limitan a la identidad
actual. Los registros no se reutilizan entre usuarios ni dispositivos.
El catálogo se conserva al cerrar la app o editar el perfil; no depende de la caché Overpass.
Los comprobantes mantienen el nombre y dirección guardados con la reserva aunque
posteriormente se edite o elimine el local.
Al borrar los datos del sitio web o desinstalar la app se pueden perder los datos locales.
No se agregó sincronización a Firestore ni un directorio público administrado por el negocio.

## Verificación

`flutter test test/company_catalog_test.dart` comprueba validación, separación por usuario,
cifrado, duplicados, edición, distancia/tipo, ausencia de llamadas Overpass en búsqueda local,
migración desde v5, reapertura y registro/selección desde la interfaz.

Referencias: https://operations.osmfoundation.org/policies/tiles/
y https://wiki.openstreetmap.org/wiki/Overpass_API.

## Locales en el mapa

La pestaña Mapa abre los locales del catálogo del tipo seleccionado, con etiquetas de empresa y sede. Todo el catálogo encuadra sus ubicaciones aunque estén fuera del radio. Buscar aquí y los radios de 3, 8 y 15 km vuelven a la búsqueda cercana. La reserva conserva la restricción a la sede vinculada al vehículo.
