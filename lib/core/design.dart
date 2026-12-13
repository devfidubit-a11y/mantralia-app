import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/app_text.dart';

const background = Color(0xFFF2F6F3);
const ink = Color(0xFF192F2B);
const muted = Color(0xFF4C655C);
const accent = Color(0xFF166451);
const practiceBackground = Color(0xFFF2F6F3);
const surface = Color(0xFFFFFFFF);
const raisedSurface = Color(0xFFE9F0EC);
const selectedSurface = Color(0xFFCDE6D7);
const paper = Color(0xFFE4EFE9);
const onAccent = Color(0xFF224237);
const lineColor = Color(0xFFC5D3CA);
const lavender = Color(0xFF5B4FA8);

const editorialBackground = Color(0xFFF5F7FA);
const editorialInk = Color(0xFF0F1F33);
const editorialMuted = Color(0xFF57687B);
const editorialBlue = Color(0xFF1F5E9E);
const editorialLine = Color(0xFFD5DDE7);
const editorialSelection = Color(0xFFDCE9F7);
const editorialTint = Color(0xFFEAF1F8);
const editorialPrimary = Color(0xFF193B3A);
const editorialSelectionInk = Color(0xFF12406F);

/// Tinta de acción sobre superficie blanca (botones e iconos de Hoy).
const inkButton = Color(0xFF080C10);

/// Superficie de un botón que vive encima de una tarjeta blanca.
const buttonSurface = Color(0xFFF7F9FB);

ThemeData mantraliaTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  fontFamily: 'Manrope',
  scaffoldBackgroundColor: background,
  colorScheme: const ColorScheme.light(
    surface: surface,
    primary: accent,
    onPrimary: Colors.white,
    onSurface: ink,
    secondary: lavender,
    error: Color(0xFFB3261E),
  ),
  dividerColor: lineColor,
  cardColor: surface,
  appBarTheme: const AppBarTheme(
    backgroundColor: background,
    foregroundColor: ink,
  ),
  bottomSheetTheme: const BottomSheetThemeData(backgroundColor: surface),
  dialogTheme: const DialogThemeData(backgroundColor: surface),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: accent),
  ),
  textTheme: TextTheme(
    bodyMedium: const TextStyle(fontSize: 16, height: 1.5, color: muted),
    bodyLarge: const TextStyle(fontSize: 16, height: 1.5, color: ink),
    labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    titleLarge: TextStyle(
      fontFamily: 'Bricolage Grotesque',
      fontSize: 22,
      height: 1.2,
      fontWeight: FontWeight.w600,
      letterSpacing: -.2,
      color: ink,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: surface,
    contentPadding: const EdgeInsets.all(18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: accent, width: 2),
    ),
  ),
);

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key, this.size = 32, this.color = ink});
  final String text;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    context.t(text),
    style: TextStyle(
      fontFamily: 'Bricolage Grotesque',
      fontSize: size,
      // Bigger headings need tighter leading; small ones would collide.
      height: size >= 28 ? 1.1 : 1.22,
      fontWeight: FontWeight.w600,
      letterSpacing: size >= 28 ? -.6 : -.2,
      color: color,
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({
    super.key,
    this.color = ink,
    this.symbolOnly = false,
    this.size = 44,
  });
  final Color color;
  final bool symbolOnly;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Mantralia',
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/brand/mark.svg',
            width: size,
            height: size,
            colorFilter: color == ink
                ? null
                : ColorFilter.mode(color, BlendMode.srcIn),
          ),
          if (!symbolOnly) ...[
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'mantralia',
                style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.9,
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.text, {
    super.key,
    required this.onPressed,
    this.light = false,
    this.busy = false,
    this.backgroundColor,
  });
  final String text;
  final VoidCallback? onPressed;
  final bool light;
  final bool busy;
  final Color? backgroundColor;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor ?? (light ? paper : accent),
        foregroundColor: light ? onAccent : Colors.white,
        disabledBackgroundColor: lineColor,
        disabledForegroundColor: muted,
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
      ),
      child: busy
          ? SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: light ? onAccent : Colors.white,
              ),
            )
          : Text(context.t(text), textAlign: TextAlign.center),
    ),
  );
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton(this.text, {super.key, required this.onPressed});
  final String text;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 44),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    ),
    child: Text(context.t(text), textAlign: TextAlign.center),
  );
}

class ScreenFrame extends StatelessWidget {
  const ScreenFrame({
    super.key,
    required this.child,
    this.footer,
    this.color = background,
    this.padding = const EdgeInsets.fromLTRB(24, 8, 24, 12),
  });
  final Widget child;
  final Widget? footer;
  final Color color;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: color,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                key: const ValueKey('screen-scroll'),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: padding,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        child,
                        if (footer != null) ...[
                          const SizedBox(height: 28),
                          footer!,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    this.label,
    this.onBack,
    this.trailing,
    this.light = false,
  });
  final String? label;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool light;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (onBack != null) ...[
        IconButton.filledTonal(
          onPressed: onBack,
          tooltip: 'Volver',
          style: IconButton.styleFrom(
            backgroundColor: surface,
            foregroundColor: light ? Colors.white : accent,
          ),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        const SizedBox(width: 12),
      ],
      Expanded(
        child: label == null
            ? Brand(color: light ? Colors.white : ink)
            : Text(
                label!,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
      ),
      ?trailing,
    ],
  );
}

class PhotoCard extends StatelessWidget {
  const PhotoCard({
    super.key,
    required this.asset,
    required this.child,
    this.onTap,
  });
  final String asset;
  final Widget child;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: Material(
      color: practiceBackground,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      practiceBackground.withValues(alpha: .15),
                      practiceBackground.withValues(alpha: .94),
                    ],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 160),
              child: Padding(padding: const EdgeInsets.all(20), child: child),
            ),
          ],
        ),
      ),
    ),
  );
}

class ChoiceTile extends StatelessWidget {
  const ChoiceTile(
    this.title, {
    super.key,
    this.subtitle,
    this.icon,
    required this.selected,
    this.onTap,
  });
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? selectedSurface : surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? accent : Colors.transparent),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (icon != null) ...[
                  CircleAvatar(
                    backgroundColor: selected ? accent : raisedSurface,
                    foregroundColor: selected ? onAccent : accent,
                    child: Icon(icon, size: 21),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                    ],
                  ),
                ),
                if (selected)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.check_rounded, color: accent, size: 20),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void unavailable(BuildContext context, String title) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Heading(title, size: 26),
            const SizedBox(height: 16),
            const Text('Esta función todavía no está disponible.'),
            const SizedBox(height: 24),
            PrimaryButton('Entendido', onPressed: () => Navigator.pop(context)),
          ],
        ),
      ),
    ),
  );
}
