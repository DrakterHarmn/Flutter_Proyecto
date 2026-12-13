# Detalle y reserva simplificada

- Detalle con características reales del catálogo, condiciones pendientes de confirmar y cotización fija inferior.
- Las fechas se editan en el detalle (1 a 90 días). El total usa la tarifa diaria en céntimos y los cargos configurados.
- El botón se llama «Empresa de recojo».
- Se reutiliza automáticamente una licencia compatible y vigente durante todas las fechas. Si hay varias, se elige la de vencimiento más lejano, con desempate por ID.
- Si falta un documento válido, se muestra el requisito y se abre el editor del tipo de vehículo correspondiente. La empresa aún debe revisar el documento declarado.
- «Editar perfil» permite guardar nombre y país. El nombre inicial viene de la cuenta autenticada; el país se pide expresamente, sin inferirlo.
- Se elimina el formulario por reserva «Datos para la reserva». Si falta el perfil, se completa una vez antes de elegir el local.
- El comprobante conserva una copia del nombre y país usados al aceptar. Cambiar el perfil no altera solicitudes anteriores.
- Perfil y solicitudes siguen almacenados localmente y separados por identidad. No se agrega sincronización a Firestore.
- Se conservan los métodos de pago registrados, la aceptación explícita del cliente y el carácter pendiente de la solicitud.
- No se inventan ratings, maletero, año, disponibilidad, kilómetros incluidos ni políticas de seguro o cancelación que el catálogo no contiene.

Prueba: `flutter test test/vehicle_detail_flow_test.dart`.
