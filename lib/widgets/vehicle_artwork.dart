part of '../main.dart';

class _VehicleArtwork extends StatelessWidget {
  const _VehicleArtwork({required this.vehicle, this.expanded = false});
  final Vehiculo vehicle;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    if (vehicle.imagen.isNotEmpty) {
      return Image.asset(
        vehicle.imagen,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _illustration(context),
      );
    }
    return _illustration(context);
  }

  Widget _illustration(BuildContext context) {
    final palette = switch (vehicle.id) {
      'moto-scooter' => (
        const Color(0xFFD7EEE9),
        const Color(0xFF287D72),
        Icons.electric_scooter_rounded,
      ),
      'moto-adventure' => (
        const Color(0xFFF4E6D2),
        const Color(0xFFB56B35),
        Icons.two_wheeler_rounded,
      ),
      _ => (
        const Color(0xFFE4E6F8),
        const Color(0xFF5559B7),
        vehicle.tipo == 'car'
            ? Icons.directions_car_rounded
            : Icons.two_wheeler_rounded,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.$1, palette.$1.withValues(alpha: .58)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: expanded ? 12 : -6,
            bottom: expanded ? -8 : -10,
            child: Icon(
              palette.$3,
              size: expanded ? 190 : 104,
              color: palette.$2.withValues(alpha: .22),
            ),
          ),
          Center(
            child: Icon(
              palette.$3,
              size: expanded ? 132 : 58,
              color: palette.$2,
              shadows: [
                Shadow(
                  color: palette.$2.withValues(alpha: .18),
                  blurRadius: 12,
                ),
              ],
            ),
          ),
          Positioned(
            left: 10,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .8),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                tr(context, vehicle.categoria.toUpperCase()),
                style: TextStyle(
                  color: palette.$2,
                  fontSize: expanded ? 11 : 8,
                  letterSpacing: .8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
