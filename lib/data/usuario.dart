class Usuario {
  const Usuario({required this.nombre, this.correo = '', this.fotoPath});

  final String nombre;
  final String correo;
  final String? fotoPath;
}

/// Fuente temporal única hasta integrar un inicio de sesión real.
const usuarioPrueba = Usuario(nombre: 'Usuario de prueba');
