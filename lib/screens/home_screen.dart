part of '../main.dart';

class HomeHero extends StatelessWidget {
  const HomeHero({
    super.key,
    required this.searchController,
    required this.userName,
    required this.onChanged,
    required this.onClear,
  });
  final TextEditingController searchController;
  final String userName;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  @override
  Widget build(BuildContext context) {
    final words = userName.trim().split(RegExp(r'\s+'));
    final first = words.firstOrNull ?? '';
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, first.isEmpty ? 'Hola' : 'Hola, $first'),
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            tr(context, '¿A dónde vamos?'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.12,
              letterSpacing: -.3,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: searchController,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: tr(context, 'Busca por modelo, marca o empresa'),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: onClear,
                      icon: const Icon(Icons.close_rounded),
                    ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    ).animateEntrance();
  }
}

extension _HomeEntrance on Widget {
  Widget animateEntrance() => Builder(
    builder: (context) {
      if (MediaQuery.disableAnimationsOf(context)) return this;
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: .96, end: 1),
        duration: const Duration(milliseconds: 440),
        curve: Curves.easeOutCubic,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: this,
      );
    },
  );
}

class _StartupSkeleton extends StatefulWidget {
  const _StartupSkeleton();
  @override
  State<_StartupSkeleton> createState() => _StartupSkeletonState();
}

class _StartupSkeletonState extends State<_StartupSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
  )..repeat(reverse: true);
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final color = Color.lerp(
        Theme.of(context).colorScheme.surfaceContainerHighest,
        Theme.of(context).colorScheme.surface,
        _controller.value,
      )!;
      return Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                height: 158,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Expanded(
                      child: Container(
                        height: 40,
                        margin: EdgeInsets.only(right: i == 2 ? 0 : 8),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              for (var i = 0; i < 3; i++)
                Container(
                  height: 126,
                  margin: const EdgeInsets.only(bottom: 13),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
