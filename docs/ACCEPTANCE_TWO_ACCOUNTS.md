> Actualización: Gestión de empresa y el envío/seguimiento empresarial se retiraron de la aplicación por ahora. Se mantienen la sincronización de cuenta, la aceptación del cliente y el PDF. La documentación del módulo empresarial que aparece más abajo es una referencia futura, no una funcionalidad disponible.

# Demostración con tus dos cuentas

Esta es la prueba manual pendiente en Firebase real. No se han creado cuentas reales automáticamente ni se han realizado cobros.

## Preparación

Las reglas se publicaron el 30/10/2026. Consulta [la guía](CLOUD_AND_BUSINESS.md) si debes actualizarlas después. Activar Correo/contraseña y comprobar Firestore. Abrir la misma versión de la app en Android y web. Usar cuentas A y B propias, distintas.

## Recorrido del cliente A

1. Registrarse con nombre, correo y contraseña. Comprobar en Authentication su UID y en Firestore `users/UID_A` su nombre y correo.
2. Entrar a Perfil, completar nombre y país. Registrar un método de pago (para la exposición puede ser efectivo) y una licencia declarada compatible y vigente.
3. Marcar un vehículo favorito.
4. Elegir modelo, fechas futuras, sede vinculada y método registrado.
5. Revisar el resumen: cliente, país, periodo, importe y moneda. El botón de confirmar debe estar deshabilitado hasta marcar ambas aceptaciones.
6. Aceptar y generar el comprobante. Verificar fecha de aceptación, importe y versión de condiciones.
7. Descargar el PDF; comprobar que no lo presenta como factura tributaria ni como pago realizado.
8. Comprobar que existe `account_data/UID_A` con revisión y fecha del servidor.
9. Abrir la misma cuenta en el segundo equipo. Comprobar reserva, favorito, perfil y método. Si la app ya estaba abierta, usar Perfil → Sincronizar cuenta.

## Separación de B

10. Cerrar sesión y entrar con B. B no debe ver el perfil, licencia, métodos ni reservas de A. El catálogo público de vehículos y sus sedes sí es compartido.
11. Registrar datos y una solicitud propia de B.
12. Volver a A y sincronizar: deben aparecer los datos de A.
13. Mantener A abierto en dos equipos, cambiar el perfil en uno y guardar un favorito en el otro. Sincronizar: no debe perderse el cambio anterior. Ante un conflicto explícito, actualizar y repetir.
14. Desconectar internet y tratar de guardar: debe informar del fallo sin confirmar una reserva nueva como guardada.

## Evidencias para la exposición

Capturar Authentication con las dos identidades, los documentos de usuario sin datos sensibles, las pantallas de datos separados, la aceptación y el PDF. No mostrar contraseñas, documentos completos, credenciales privadas ni claves de proveedor.

Resultado pendiente de completar por el usuario con sus propias cuentas. Las pruebas automatizadas locales no equivalen a una validación de Firebase publicado.
