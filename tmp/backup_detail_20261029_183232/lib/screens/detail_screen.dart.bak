part of '../main.dart';

class DetailVehicleHero extends StatelessWidget {
  const DetailVehicleHero({super.key, required this.vehicle});
  final Vehiculo vehicle;
  @override
  Widget build(BuildContext context) => Hero(
    tag: vehicle.id,
    child: Container(
      height: 270,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [AppTheme.paleBlue, Color(0xFFFFFFFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withValues(alpha: .10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: _VehicleArtwork(vehicle: vehicle, expanded: true),
    ),
  );
}

Route<T> premiumPageRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, _, _) => page,
  transitionDuration: const Duration(milliseconds: 360),
  reverseTransitionDuration: const Duration(milliseconds: 280),
  transitionsBuilder: (_, animation, _, child) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(.035, .02),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  },
);
