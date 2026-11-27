# Flujo de métodos de pago

Adaptación en widgets Flutter de `flujo_pago_alquiler_vehiculo.html`.
Se conserva la paleta del proyecto y se incorporan pasos, tarjetas de selección,
instrucciones por método y transiciones que respetan la preferencia de reducir animaciones.

## Recorrido

1. **Resumen:** vehículo, fechas, local, tarifa, seguro, tasa e importe estimado
   de la solicitud real, calculado en céntimos. No usa los precios, sedes, impuestos
   ni garantías fijas del HTML de ejemplo.
2. **Método:** Visa, Yape, Plin o efectivo. La selección se conserva al retroceder.
3. **Coordinación:** instrucciones para realizar el pago directamente con el negocio.
   «Usar este método» devuelve la elección al flujo de reserva.
4. Continúa el resumen de aceptación ya existente: solo se guarda la solicitud
   después de aceptar los datos, condiciones e importe.
5. El comprobante muestra el método, local, importe, referencia real de solicitud
   e instrucciones. El estado es «Pago por coordinar»; si se canceló la solicitud,
   muestra «Solicitud cancelada».

En Perfil se registran los datos de coordinación de cada método y se elige el
preferido. El selector de la reserva solo recibe métodos registrados y vigentes.
Cerrar el selector sin confirmar conserva el valor anterior. Consulta
[Métodos registrados por usuario](WALLET.md).

## Alcance

El HTML contiene simulaciones: un temporizador marca el pago exitoso, inventa un
número de contrato y cambia el texto del botón sin descargar un PDF.
La adaptación no reproduce esos resultados como operaciones reales.

La app no procesa cobros ni solicita tarjetas, CVV, claves o códigos de aprobación.
Tampoco genera QR comerciales, valida transferencias, envía solicitudes de pago a
Plin, envía correos ni emite contratos o comprobantes tributarios.
Las instrucciones no confirman que una empresa encontrada en el mapa acepte un
método: debe comprobarlo el cliente directamente.

El código de referencia mostrado corresponde al ID local guardado de la solicitud;
no es un código de pago emitido por un proveedor ni tiene un plazo automático.
Las preferencias, solicitudes y aceptaciones mantienen el almacenamiento local
separado por UID. No cambia el esquema de Drift.

## Archivos

- `lib/widgets/payment_method_picker.dart`: pasos e instrucciones reutilizables.
- `lib/screens/vehicles.dart`: resumen real y sección de coordinación del comprobante.
- `lib/models/payment_method.dart`: identificadores existentes de los cuatro métodos.
- `test/payment_widgets_test.dart`: guardado de preferencia al confirmar.
- `test/payment_flow_test.dart`: recorrido, importes, navegación, cancelación y temas.

Para cobros y contratos reales se requiere implementar el proveedor y el flujo
de negocio correspondiente; no basta con copiar los campos y el temporizador del HTML.
