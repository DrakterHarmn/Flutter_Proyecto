import '../l10n/app_strings.dart';
import '../services/profile_photo.dart';
import 'avatar_image_native.dart'
    if (dart.library.js_interop) 'avatar_image_web.dart';

import 'package:flutter/material.dart';

import '../data/usuario.dart';
import '../theme/app_theme.dart';
import 'profile_support_widgets.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.usuario,
    required this.size,
    this.selected = false,
  });

  final Usuario usuario;
  final double size;
  final bool selected;

  String get _initials {
    final words = usuario.nombre.trim().split(RegExp(r'\s+'))
      ..removeWhere(
        (word) =>
            word.isEmpty ||
            const {
              'de',
              'del',
              'la',
              'las',
              'los',
              'y',
            }.contains(word.toLowerCase()),
      );
    if (words.isEmpty) return '?';
    return words
        .take(2)
        .map((word) => String.fromCharCodes([word.runes.first]).toUpperCase())
        .join();
  }

  Widget _fallback(BuildContext context) => ColoredBox(
    color: AppTheme.navy,
    child: Center(
      child: Text(
        tr(context, _initials),
        style: TextStyle(
          color: Colors.white,
          fontSize: size * .34,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ring = selected
        ? Theme.of(context).colorScheme.primary
        : Colors.transparent;
    final image = usuario.fotoPath?.trim().isNotEmpty == true
        ? Image(
            image: ProfilePhoto.bytes(usuario.fotoPath) != null
                ? MemoryImage(ProfilePhoto.bytes(usuario.fotoPath)!)
                : avatarImage(usuario.fotoPath!),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => _fallback(context),
          )
        : _fallback(context);
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      width: size + (selected ? 4 : 0),
      height: size + (selected ? 4 : 0),
      padding: EdgeInsets.all(selected ? 2 : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: selected ? 2 : 0),
      ),
      child: ClipOval(child: image),
    );
  }
}

class UserAvatarButton extends StatelessWidget {
  const UserAvatarButton({
    super.key,
    required this.usuario,
    required this.selected,
    required this.onTap,
  });

  final Usuario usuario;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      width: 48,
      height: 48,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: reduceMotion ? 1 : .72, end: 1),
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value.clamp(0, 1),
            child: Transform.scale(scale: value, child: child),
          ),
          child: Tooltip(
            message: 'Mi perfil',
            child: PressableScale(
              semanticLabel: tr(context, 'Mi perfil'),
              onPressed: onTap,
              child: UserAvatar(usuario: usuario, size: 40, selected: selected),
            ),
          ),
        ),
      ),
    );
  }
}
