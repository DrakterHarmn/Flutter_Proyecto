# Aceptación del cliente

El cliente elige fechas, licencia existente, datos, empresa y forma de pago.
Después revisa el resumen completo y marca dos casillas inicialmente desactivadas:

1. Aceptación de los datos, condiciones y naturaleza de la solicitud.
2. Aceptación del importe estimado con tarifa, seguro y tasa de servicio.

Solo entonces puede pulsar «Aceptar y generar comprobante». Volver o cerrar el
diálogo no crea una solicitud ni un comprobante. No se añadieron datos ni pantallas
de brevete; se conserva el módulo de licencias existente.

La confirmación entrega un `ReservationApproval` al controlador. El controlador
rechaza creaciones sin aceptación. El repositorio Drift también la exige para las
cuentas autenticadas y comprueba que el total aceptado coincida con el que guarda.
El acceso de compatibilidad `guest` se conserva para importación y pruebas antiguas;
la entrada real de la app requiere una cuenta y pasa siempre por el controlador.

La aceptación se guarda cifrada en `reservations.approval_data`, junto con la
solicitud del propietario identificado por su UID. Incluye fecha/hora UTC, importe
en céntimos y versión de condiciones `request-review-v1`. El comprobante muestra la
fecha en hora local y reproduce las condiciones; las reservas muestran la fecha de
aceptación. Cancelar una solicitud conserva su aceptación histórica.

Drift pasa de esquema 3 a 4 mediante una columna nullable. Las solicitudes anteriores
no adquieren una aprobación retroactiva: el comprobante indica que no hay constancia.
Los registros de aceptación son locales junto con las reservas; aún no se sincronizan
con Firestore. Firestore sigue guardando el documento de la cuenta.

El estado de negocio permanece `request_pending`. La aceptación del cliente no es
aprobación de la empresa, pago, confirmación de disponibilidad ni emisión de factura
tributaria. Para facturación real se necesita otro flujo e integración específica.
La constancia local tampoco equivale a una firma digital ni a una auditoría inmutable.

## Archivos

- `lib/widgets/reservation_review.dart`: resumen y aceptación explícita.
- `lib/models/reservation_approval.dart`: condiciones versionadas y validación.
- `lib/screens/vehicles.dart`: flujo de reserva y comprobante.
- `lib/state/app_controller.dart`: requisito de aceptación antes de guardar.
- `lib/repositories/drift_rental_repository.dart`: validación y persistencia cifrada.
- `lib/database/database.dart`: migración a esquema 4.

## Verificación manual

1. Iniciar una reserva. Sin marcar ambas casillas no debe poder confirmarse.
2. Volver: no debe aparecer otra solicitud.
3. Aceptar ambas y confirmar: comprobar importe y fecha en el comprobante.
4. Reiniciar la aplicación: la aceptación debe conservarse en el historial.
5. Cancelar: la fecha de aceptación histórica debe conservarse.
6. Cambiar de cuenta: no deben mostrarse solicitudes de otra persona.
