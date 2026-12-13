# Catálogo publicado: 20 modelos

Consulta de fuentes: 29 de octubre de 2026. Se registran modelos ofrecidos en
catálogos públicos, no unidades con placa, stock comprobado ni un convenio comercial.
No se inventaron tarifas, matrículas, años o empresas de alquiler de mototaxis.

## Empresas y sedes

- **Rental Car Perú**: domicilio publicado Av. Nicolás Arriola 314, Santa Catalina,
  La Victoria, Lima. Teléfono publicado +51 994622773. El proveedor indica entrega
  coordinada; el domicilio fiscal no se presenta como un punto de recojo confirmado.
  Coordenadas aproximadas de la dirección: -12.0878, -77.0159.
  Fuente del negocio: https://rentalcarperu.com/nosotros
  Fuente del punto aproximado: https://www.dirijasehistorial.com/PE/nicolas-arriola-314-la-victoria-15034-peru
- **Peru Moto Tours**: Calle Saphy 819, Cusco. Teléfono publicado +51 984684014.
  Coordenadas del enlace de ubicación del proveedor: -13.5113017, -71.9847586.
  Fuente: https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/
  Ubicación enlazada: https://goo.gl/maps/6rrEEfEQkxjijZ7x6

## Autos: Rental Car Perú, oficina publicada en La Victoria

La tarifa observada en soles es promocional/referencial, no una confirmación para
las fechas elegidas. Fuente: https://rentalcarperu.com/catalogo?categoria=all

| Modelo | Base diaria observada |
|---|---:|
| Kia Picanto | S/ 89.00 |
| Toyota Yaris | S/ 99.00 |
| Mazda 3 | S/ 99.00 |
| Nissan Versa | S/ 99.00 |
| Mitsubishi ASX | S/ 99.00 |
| Kia Sonet | S/ 99.00 |
| Volkswagen Jetta | S/ 109.00 |
| Toyota Corolla Híbrido | S/ 109.00 |
| Toyota Corolla Cross | S/ 109.00 |
| Kia Sportage | S/ 119.00 |
| Chevrolet N400 | S/ 119.00 |
| Ford Territory | S/ 129.00 |

## Motos: Peru Moto Tours, sede Saphy en Cusco

Se conserva USD; no se convierte a soles ni se utiliza un tipo de cambio inventado.
Las columnas son tarifas por día según la duración total publicada. Los adicionales,
depósitos y cobertura se deben confirmar con el proveedor.

| Modelo | 1–3 días | 4–6 días | 7–13 días | 14+ días | Fuente |
|---|---:|---:|---:|---:|---|
| Honda Africa Twin CRF1000L | US$ 180.00 | US$ 170.00 | US$ 155.00 | US$ 150.00 | https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/honda-crf1000l-africa-twin/ |
| Honda XL750 Transalp | US$ 170.00 | US$ 160.00 | US$ 145.00 | US$ 140.00 | https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/rent-the-honda-xl750-transalp/ |
| Yamaha Ténéré 700 | US$ 170.00 | US$ 160.00 | US$ 145.00 | US$ 140.00 | https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/yamaha-tenere-700/ |
| Honda CL500 | US$ 100.00 | US$ 95.00 | US$ 90.00 | US$ 85.00 | https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/honda-cl500/ |
| CFMOTO 450MT | US$ 95.00 | US$ 90.00 | US$ 85.00 | US$ 80.00 | https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/cfmoto-450mt-in-cusco/ |
| KTM 390 Adventure | US$ 85.00 | US$ 80.00 | US$ 75.00 | US$ 70.00 | https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/ktm-390-adventure/ |
| Honda CRF300 Rally | US$ 75.00 | US$ 70.00 | US$ 65.00 | US$ 60.00 | https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/honda-crf300-rally/ |
| Honda XR150L (base publicada, sin tramos) | US$ 35.00 | US$ 35.00 | US$ 35.00 | US$ 35.00 | https://www.perumototours.com/en/motorcycle-rentals-cusco-peru/honda-xr-150l/ |

Las cilindradas se muestran redondeadas a cc enteros. No se anuncia capacidad para
acompañantes en las motos: el catálogo de alquiler no confirmó ese dato para cada
unidad. Se pide consultarlo. Cada modelo muestra la imagen publicada por su proveedor.

## Integración

- Al iniciar la app se cargan exactamente 20 modelos públicos distintos en una base nueva.
- Empresas y sedes se guardan como entidades referenciadas por `vehicles.branch_id`.
- Ambas sedes se incorporan automáticamente al catálogo local de cada identidad.
- Los locales personales ya registrados permanecen separados por propietario.
- Las sedes públicas son de solo lectura: sus datos dependen del catálogo versionado.
- El selector de recojo muestra únicamente la sede ligada al modelo, se centra allí
  y exige confirmar el contacto antes de continuar. El repositorio vuelve a comprobar
  el vínculo y rechaza una empresa o dirección distinta aunque se omita la interfaz.
- Los cargos globales de demostración no se suman a la oferta de un tercero. El
  resumen y comprobante distinguen tarifa base de adicionales pendientes.
- Moneda, tarifa acordada y fuente consultada se conservan con la solicitud. Yape/Plin
  en soles requieren acordar la conversión con la empresa; la app no hace ese pago.
- No se envían solicitudes a las empresas ni se confirma su inventario desde la app.
- No se activa facturación de Google ni se modifica Firebase/Hosting.

## Migración y pruebas

Drift versión 7 agrega empresas, sedes, la referencia de vehículo y moneda/origen de
cotización de las solicitudes. Las reservas anteriores conservan PEN por defecto.
Los modelos antiguos de demostración se archivan sin borrar sus IDs ni historial.
La carga es repetible sin duplicar registros ni sobrescribir locales personales.

Pruebas: `flutter test test/sourced_fleet_test.dart`.
Reinicia completamente la app para cargar el catálogo. Abre Perfil → Catálogo de empresas
para ver ambas sedes sin depender del radio del mapa. El selector de una moto abre Cusco;
el de un auto abre la ubicación publicada de Lima.

## Imágenes de cada modelo

Los 20 modelos incorporan imágenes del catálogo público de su proveedor, guardadas en `assets/fleet/` para Android y web. La asociación y URL original se documentan en `FLEET_IMAGE_SOURCES.json`. Son imágenes de referencia del modelo, no acreditan una unidad física disponible. Los derechos de las imágenes corresponden a sus respectivos titulares.
