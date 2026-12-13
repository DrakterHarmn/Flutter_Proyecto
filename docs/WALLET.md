# Métodos registrados por usuario

Perfil → Métodos de pago permite agregar, editar, eliminar y elegir un preferido.
Se registra una referencia por tipo: Visa, Yape, Plin y efectivo. Efectivo también
requiere habilitarse explícitamente; no se ofrece automáticamente al reservar.

Visa registra titular, últimos cuatro dígitos, mes y año de vencimiento. No captura
ni almacena PAN completo o CVV. Es una referencia para coordinación, no una tarjeta
tokenizada ni habilitada para cobros. Yape y Plin registran el celular asociado,
declarado por el usuario; no se piden códigos de aprobación y no se verifica la cuenta.

Los datos se guardan cifrados mediante LocalDataCipher en
`profiles.saved_payments_data`, separados por el UID. El esquema Drift es versión 5.
No se mezclan con el perfil que puede olvidarse al reservar ni se envían a Analytics.
Permanecen locales; todavía no se sincronizan con Firestore.

Durante una reserva:

1. Se cargan los métodos registrados y se descartan tarjetas vencidas o incompletas.
2. Si no hay métodos utilizables, se abre su registro en Perfil. Después puede
   pulsarse «Continuar con la reserva».
3. El selector recibe exclusivamente los métodos registrados y muestra referencias
   enmascaradas. No cambia la preferencia por elegir otro método en una reserva.
4. La cuenta registrada se incluye en el resumen de aceptación. El repositorio
   revalida vigencia, pertenencia y coincidencia de los datos antes de guardar.
5. La solicitud conserva una copia cifrada en `saved_payment_snapshot`. El comprobante
   muestra la referencia enmascarada, incluso si se elimina del perfil posteriormente.

Las preferencias antiguas no crean registros de tarjeta ni de billetera sin datos.
Las solicitudes antiguas mantienen su método genérico sin inventar referencias.
La compatibilidad `guest` de pruebas/importaciones conserva sus operaciones antiguas;
la entrada real de la aplicación requiere una cuenta autenticada.

Para guardar una tarjeta utilizable en cobros se necesita integrar tokenización
con un proveedor y su backend. El CVV no se conserva para futuros pagos:
[PCI SSC, FAQ 1280](https://www.pcisecuritystandards.org/faqs/1280/).

Archivos principales: `registered_payment.dart`, `payment_accounts_screen.dart`,
`payment_method_picker.dart`, `drift_rental_repository.dart` y `app_controller.dart`.
