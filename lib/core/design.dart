import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Paleta «Dark celestial» de mandala3.pen (tema Calma · Noche).
abstract final class M3 {
  static const bg = Color(0xFF101819);
  static const bgWarm = Color(0xFF141E1E);
  static const surface = Color(0xFF1D292B);
  static const surfaceElevated = Color(0xFF273738);
  static const border = Color(0xFF415455);
  static const ink = Color(0xFFF7F5F2);
  static const body = Color(0xFFDFE7E3);
  static const muted = Color(0xFFB9CBC7);
  static const accent = Color(0xFFC3E8C7);
  static const accentSoft = Color(0xFF304B40);
  static const onAccent = Color(0xFF101819);
  static const mint = Color(0xFFA5DCC1);
  static const mintSoft = Color(0xFF233D34);
  static const gold = Color(0xFFEBC187);
  static const goldSoft = Color(0xFF453625);
  static const goldBadge = Color(0xFF392717);
  static const goldBadgeLine = Color(0xFFAB8558);
  static const goldText = Color(0xFFFFDEA0);
  static const rose = Color(0xFFEDB4BD);
  static const roseSoft = Color(0xFF432E38);
  static const card = Color(0xFF202628);
  static const badge = Color(0xFF2A3D36);
  static const badgeIcon = Color(0xFFBDE1BC);
  static const pill = Color(0xEB152122);
  static const dim = Color(0xFFBCC9CA);
  static const line = Color(0xFF808189);
  static const white = Color(0xFFFFFFFF);
}

ThemeData m3Theme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  fontFamily: 'Manrope',
  scaffoldBackgroundColor: M3.bg,
  colorScheme: const ColorScheme.dark(
    surface: M3.surface,
    primary: M3.accent,
    onPrimary: M3.onAccent,
    onSurface: M3.ink,
    error: Color(0xFFFFB4AB),
  ),
  dividerColor: M3.border,
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: M3.accent),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: M3.surface,
    hintStyle: const TextStyle(color: M3.muted),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: M3.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: M3.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: M3.accent, width: 1.5),
    ),
  ),
);

const m3Icons = <String, IconData>{
  'home': Icons.home_rounded,
  'play_circle': Icons.play_circle_rounded,
  'add': Icons.add_rounded,
  'explore': Icons.explore_rounded,
  'person': Icons.person_rounded,
  'spa': Icons.spa_rounded,
  'schedule': Icons.schedule_rounded,
  'graphic_eq': Icons.graphic_eq_rounded,
  'local_fire_department': Icons.local_fire_department_rounded,
  'workspace_premium': Icons.workspace_premium_rounded,
  'psychology': Icons.psychology_rounded,
  'visibility': Icons.visibility_rounded,
  'waves': Icons.waves_rounded,
  'dark_mode': Icons.dark_mode_rounded,
  'light_mode': Icons.light_mode_rounded,
  'trending_up': Icons.trending_up_rounded,
  'arrow_outward': Icons.arrow_outward_rounded,
  'arrow_forward': Icons.arrow_forward_rounded,
  'chevron_left': Icons.chevron_left_rounded,
  'chevron_right': Icons.chevron_right_rounded,
  'tune': Icons.tune_rounded,
  'star': Icons.star_rounded,
  'play_arrow': Icons.play_arrow_rounded,
  'pause': Icons.pause_rounded,
  'replay_10': Icons.replay_10_rounded,
  'forward_10': Icons.forward_10_rounded,
  'shuffle': Icons.shuffle_rounded,
  'repeat': Icons.repeat_rounded,
  'favorite': Icons.favorite_rounded,
  'headphones': Icons.headphones_rounded,
  'mic': Icons.mic_rounded,
  'send': Icons.send_rounded,
  'settings': Icons.settings_rounded,
  'translate': Icons.translate_rounded,
  'lock': Icons.lock_rounded,
  'lock_open': Icons.lock_open_rounded,
  'mail': Icons.mail_rounded,
  'calendar_month': Icons.calendar_month_rounded,
  'timer': Icons.timer_rounded,
  'track_changes': Icons.track_changes_rounded,
  'edit_note': Icons.edit_note_rounded,
  'blur_circular': Icons.blur_circular_rounded,
  'sync_alt': Icons.sync_alt_rounded,
  'grid_view': Icons.grid_view_rounded,
  'wb_sunny': Icons.wb_sunny_rounded,
  'refresh': Icons.refresh_rounded,
  'self_improvement': Icons.self_improvement_rounded,
  'check': Icons.check_rounded,
  'close': Icons.close_rounded,
  'tag': Icons.tag_rounded,
  'water_drop': Icons.water_drop_rounded,
  'brightness_7': Icons.brightness_7_rounded,
  'notifications': Icons.notifications_rounded,
  'share': Icons.share_rounded,
  'queue_music': Icons.queue_music_rounded,
  'diamond': Icons.diamond_rounded,
  'image': Icons.image_rounded,
  'redeem': Icons.redeem_rounded,
  'battery_full': Icons.battery_full_rounded,
  'eco': Icons.eco_rounded,
  'check_circle': Icons.check_circle_rounded,
  'radio_button_unchecked': Icons.radio_button_unchecked_rounded,
  'arrow_back_ios_new': Icons.arrow_back_ios_new_rounded,
  'arrow_back': Icons.arrow_back_rounded,
  'volume_up': Icons.volume_up_rounded,
  'ios_share': Icons.ios_share_rounded,
  'search': Icons.search_rounded,
  'all_inclusive': Icons.all_inclusive_rounded,
  'wifi_off': Icons.wifi_off_rounded,
  'event': Icons.event_rounded,
  'chat_bubble': Icons.chat_bubble_rounded,
  'edit': Icons.edit_rounded,
  'library_books': Icons.library_books_rounded,
  'upload': Icons.upload_rounded,
  'notifications_active': Icons.notifications_active_rounded,
  'verified_user': Icons.verified_user_rounded,
  'neurology': Icons.psychology_alt_rounded,
  'bedtime': Icons.bedtime_rounded,
  'air': Icons.air_rounded,
  'monitor_heart': Icons.monitor_heart_rounded,
  'center_focus_strong': Icons.center_focus_strong_rounded,
  'bolt': Icons.bolt_rounded,
  'wb_twilight': Icons.wb_twilight_rounded,
  'work': Icons.work_rounded,
  'coffee': Icons.coffee_rounded,
  'task_alt': Icons.task_alt_rounded,
  'event_available': Icons.event_available_rounded,
  'more_horiz': Icons.more_horiz_rounded,
  'skip_previous': Icons.skip_previous_rounded,
  'skip_next': Icons.skip_next_rounded,
  'nights_stay': Icons.nights_stay_rounded,
  'headset': Icons.headset_rounded,
  'cast': Icons.cast_rounded,
  'speed': Icons.speed_rounded,
};

IconData m3Icon(String name) => m3Icons[name] ?? Icons.circle_rounded;

class Glyph extends StatelessWidget {
  const Glyph(this.name, {super.key, this.color = M3.ink, this.size = 20});
  final String name;
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Icon(m3Icon(name), color: color, size: size),
  );
}

/// Píldora de marca «mantralia» (mandala3.pen: Marca / Marca Superior).
///
/// Fondo oscuro translúcido, borde del tema y símbolo blanco + acento oro.
class BrandPill extends StatelessWidget {
  const BrandPill({
    super.key,
    this.height = 36,
    this.width = 140,
    this.fill = const Color(0xDD151C2B),
    this.border = M3.border,
    this.textColor = M3.ink,
    this.fontSize = 13,
    this.markSize = 14,
    this.textSpacing = -0.42,
  });
  final double height;
  final double width;
  final Color fill;
  final Color border;
  final Color textColor;
  final double fontSize;
  final double markSize;
  final double textSpacing;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(height / 2),
      border: Border.all(color: border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Mark(size: markSize, light: true),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            'mantralia',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: textSpacing,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Lockup oficial de marca: símbolo + palabra «mantralia» (sin contenedor).
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.markSize = 32,
    this.fontSize = 24,
    this.color = const Color(0xFFF7F5F2),
    this.gap = 8,
  });
  final double markSize;
  final double fontSize;
  final Color color;
  final double gap;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Mark(size: markSize, light: true),
      SizedBox(width: gap),
      Text(
        'mantralia',
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          height: 1.2,
          shadows: const [
            Shadow(color: Color(0xF0000000), blurRadius: 16, offset: Offset(0, 2)),
            Shadow(color: Color(0x99000000), blurRadius: 4, offset: Offset(0, 1)),
          ],
        ),
      ),
    ],
  );
}

class Mark extends StatelessWidget {
  const Mark({super.key, this.size = 32, this.light = false});
  final double size;
  final bool light;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Mantralia',
    child: ExcludeSemantics(
      child: SvgPicture.asset(
        light ? 'assets/brand/mark-white.svg' : 'assets/brand/mark-light.svg',
        width: size,
        height: size,
      ),
    ),
  );
}

/// Fondo con imagen acotado al marco de la app (máx. 520 px).
class AppFrame extends StatelessWidget {
  const AppFrame({
    super.key,
    required this.image,
    required this.gradient,
    required this.child,
    this.alignment = Alignment.center,
    this.maxWidth = 520,
    this.borderRadius = 0,
  });
  final String image;
  final LinearGradient gradient;
  final Widget child;
  final Alignment alignment;
  final double maxWidth;
  final double borderRadius;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: M3.bg,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox.expand(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(image, fit: BoxFit.cover, alignment: alignment),
                DecoratedBox(decoration: BoxDecoration(gradient: gradient)),
                child,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Fondo degradado «Dark celestial»: tinte superior que cae a #101819.
class Celestial extends StatelessWidget {
  const Celestial({
    super.key,
    required this.child,
    this.tint = const Color(0xFF316669),
    this.padding = EdgeInsets.zero,
    this.safeTop = true,
  });
  final Widget child;
  final Color tint;
  final EdgeInsets padding;
  final bool safeTop;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: M3.bg,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tint, M3.bg, M3.bg],
            stops: const [0, 0.48, 1],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: 220,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [tint.withValues(alpha: 0.28), const Color(0x00101819)],
                  ),
                ),
              ),
            ),
            SafeArea(
              top: safeTop,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(padding: padding, child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ScreenScroll extends StatelessWidget {
  const ScreenScroll({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 24),
    this.gap = 18,
  });
  final List<Widget> children;
  final EdgeInsets padding;
  final double gap;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    child: Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      ),
    ),
  );
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.eyebrow,
    this.titleSize = 30,
  });
  final String title;
  final String subtitle;
  final String? eyebrow;
  final double titleSize;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (eyebrow != null) ...[
        Text(
          eyebrow!,
          style: const TextStyle(
            color: M3.accent,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 5),
      ],
      Text(
        title,
        style: TextStyle(
          color: M3.ink,
          fontSize: titleSize,
          height: 1.05,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        subtitle,
        style: const TextStyle(
          color: M3.body,
          fontSize: 15,
          height: 1.38,
          fontWeight: FontWeight.w500,
        ),
      ),
    ],
  );
}

class HeaderRow extends StatelessWidget {
  const HeaderRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
    this.eyebrow,
    this.titleSize = 30,
  });
  final String title;
  final String subtitle;
  final Widget? action;
  final String? eyebrow;
  final double titleSize;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: PageHeader(title: title, subtitle: subtitle, eyebrow: eyebrow, titleSize: titleSize)),
      if (action != null) ...[const SizedBox(width: 10), action!],
    ],
  );
}

class SquareAction extends StatelessWidget {
  const SquareAction({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.size = 42,
  });
  final String icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: tooltip,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: M3.surface,
        shape: BoxShape.circle,
        border: Border.all(color: M3.border),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        icon: Glyph(icon, color: M3.accent, size: size * 0.46),
      ),
    ),
  );
}

class DetailHeader extends StatelessWidget {
  const DetailHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actionIcon = 'queue_music',
    this.actionLabel = 'Abrir lista de reproducción',
    this.onAction,
  });
  final String title;
  final VoidCallback? onBack;
  final String actionIcon;
  final String actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    Widget box(String icon, VoidCallback? tap, String label) => Semantics(
      button: true,
      label: label,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: M3.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: M3.border),
        ),
        child: IconButton(
          padding: EdgeInsets.zero,
          onPressed: tap,
          icon: Glyph(icon, size: 21),
        ),
      ),
    );
    return Row(
      children: [
        box(
          'chevron_left',
          onBack ?? () => Navigator.maybePop(context),
          'Volver',
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: M3.ink,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (onAction != null)
          box(actionIcon, onAction, actionLabel)
        else
          const SizedBox(width: 44),
      ],
    );
  }
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = 'arrow_forward',
  });
  final String label;
  final VoidCallback? onPressed;
  final String icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        backgroundColor: M3.accent,
        foregroundColor: M3.onAccent,
        disabledBackgroundColor: M3.accentSoft,
        disabledForegroundColor: M3.muted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: M3.line),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          const SizedBox(width: 8),
          Glyph(icon, color: onPressed == null ? M3.muted : M3.onAccent, size: 18),
        ],
      ),
    ),
  );
}

/// Cabecera de los 6 pasos del check-in (Component / Onboarding Header).
class OnboardingStepper extends StatelessWidget {
  const OnboardingStepper({super.key, required this.step, this.total = 6, this.onBack});
  final int step;
  final int total;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                label: 'Volver',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack ?? () => Navigator.maybePop(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xE6121B22),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0x80F7ECD4)),
                    ),
                    child: const Glyph('arrow_back_ios_new', color: Color(0xFFFFF9EF), size: 16),
                  ),
                ),
              ),
            ),
            if (MediaQuery.textScalerOf(context).scale(13) > 18)
              Semantics(label: 'Mantralia', child: const Mark(size: 28, light: true))
            else
              const BrandPill(fill: Color(0xD9121E2D), border: Color(0x80F7ECD4)),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '$step DE $total',
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          for (var i = 0; i < total; i++)
            Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: i == total - 1 ? 0 : 5),
                decoration: BoxDecoration(
                  color: i < step ? Colors.white : const Color(0x85091C3C),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// Atmósfera radial «Plans» usada por Mis planes, Peticiones y Ansiedad.
class PlansAtmosphere extends StatelessWidget {
  const PlansAtmosphere({super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      children: [
        Positioned(
          left: -100,
          top: 100,
          width: 360,
          height: 460,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(colors: [Color(0x8AFFFFFF), Color(0x00FFFFFF)]),
            ),
          ),
        ),
        Positioned(
          left: 230,
          top: 300,
          width: 300,
          height: 480,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(colors: [Color(0x4D4E7BF0), Color(0x000E3182)]),
            ),
          ),
        ),
      ],
    ),
  );
}

class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.icon,
    required this.label,
    this.iconColor = M3.goldText,
    this.textColor = M3.ink,
    this.onTap,
    this.semanticLabel,
  });
  final String icon;
  final String label;
  final Color iconColor;
  final Color textColor;
  final VoidCallback? onTap;
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: M3.pill,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: M3.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Glyph(icon, color: iconColor, size: 14),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return pill;
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      child: InkWell(borderRadius: BorderRadius.circular(17), onTap: onTap, child: pill),
    );
  }
}

/// Botón circular/redondeado de icono con fondo translúcido (jugadores avanzados).
class RoundAction extends StatelessWidget {
  const RoundAction({
    super.key,
    required this.icon,
    this.label,
    this.onTap,
    this.size = 40,
    this.radius = 20,
    this.fill = const Color(0xEB152122),
    this.border,
    this.iconColor = M3.ink,
    this.iconSize = 19,
  });
  final String icon;
  final String? label;
  final VoidCallback? onTap;
  final double size;
  final double radius;
  final Color fill;
  final Color? border;
  final Color iconColor;
  final double iconSize;
  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
          border: border == null ? null : Border.all(color: border!),
        ),
        child: Glyph(icon, color: iconColor, size: iconSize),
      ),
    ),
  );
}

/// Selector circular de 24 px con marca de verificación (check-in).
class SelectionDot extends StatelessWidget {
  const SelectionDot({super.key, required this.selected});
  final bool selected;
  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: selected ? M3.accent : const Color(0xD9161B20),
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? const Color(0xFF27442F) : const Color(0xFFFFF3D7),
        width: selected ? 1.4 : 1.8,
      ),
    ),
    child: selected ? const Glyph('check', color: Color(0xFF101819), size: 14) : null,
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.label, {super.key, this.trailing, this.onTrailing});
  final String label;
  final String? trailing;
  final VoidCallback? onTrailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: const TextStyle(
            color: M3.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.45,
          ),
        ),
      ),
      if (trailing != null)
        GestureDetector(
          onTap: onTrailing,
          child: Text(
            trailing!,
            style: TextStyle(
              color: onTrailing == null ? M3.muted : M3.accent,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
    ],
  );
}

/// Portada con imagen, degradado inferior y contenido superpuesto.
class Cover extends StatelessWidget {
  const Cover({
    super.key,
    required this.image,
    this.child,
    this.height,
    this.radius = 24,
    this.padding = const EdgeInsets.all(15),
    this.borderColor = M3.border,
    this.align = Alignment.bottomLeft,
    this.gradient = const [
      Color(0x00101013),
      Color(0x66101013),
      Color(0xD9101013),
    ],
  });
  final String image;
  final Widget? child;
  final double? height;
  final double radius;
  final EdgeInsets padding;
  final Color borderColor;
  final Alignment align;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Container(
      height: height,
      constraints: height == null ? const BoxConstraints(minHeight: 160) : null,
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(radius),
        image: DecorationImage(
          image: AssetImage('assets/m3/$image.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: gradient,
            stops: gradient.length == 2
                ? const [0, 1]
                : gradient.length == 4
                    ? const [0, 0.35, 0.7, 1]
                    : const [0, 0.42, 1],
          ),
        ),
        child: Padding(
          padding: padding,
          child: Align(alignment: align, child: child),
        ),
      ),
    ),
  );
}

/// Tarjeta de sección: contenedor surface con borde y filas.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.children,
    this.padding = const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    this.radius = 20,
  });
  final List<Widget> children;
  final EdgeInsets padding;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: M3.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: M3.border),
    ),
    padding: padding,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color = M3.accent,
    this.background = M3.accentSoft,
    this.size = 42,
    this.radius = 13,
    this.iconSize = 21,
    this.border,
  });
  final String icon;
  final Color color;
  final Color background;
  final double size;
  final double radius;
  final double iconSize;
  final Color? border;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(radius),
      border: border == null ? null : Border.all(color: border!),
    ),
    alignment: Alignment.center,
    child: Glyph(icon, color: color, size: iconSize),
  );
}

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.iconColor = M3.accent,
    this.onTap,
  });
  final String icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      child: Row(
        children: [
          IconBadge(icon: icon, color: iconColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: M3.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: M3.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Glyph('chevron_right', size: 18, color: M3.muted),
        ],
      ),
    ),
  );
}

/// Keeps short links readable as two columns, or one column at large text sizes.
class CompactTileGrid extends StatelessWidget {
  const CompactTileGrid({super.key, required this.children});
  final List<Widget> children;
  static const _gap = 8.0;

  static bool fitsTwoColumns(BuildContext context, double contentWidth) =>
      (contentWidth - _gap) / 2 >= MediaQuery.textScalerOf(context).scale(134);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (!fitsTwoColumns(context, box.maxWidth)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: children,
        );
      }
      return Column(
        spacing: _gap,
        children: [
          for (var index = 0; index < children.length; index += 2)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [
                  Expanded(child: children[index]),
                  Expanded(
                    child: index + 1 < children.length
                        ? children[index + 1]
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class CompactLinkTile extends StatelessWidget {
  const CompactLinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color = M3.accent,
    this.showArrow = false,
  });

  final String icon, title;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool showArrow;

  @override
  Widget build(BuildContext context) => Material(
    color: M3.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: M3.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
          child: Row(
            children: [
              IconBadge(icon: icon, color: color, size: 31, radius: 10, iconSize: 17),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: M3.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    if (subtitle case final detail?) ...[
                      const SizedBox(height: 3),
                      Text(
                        detail,
                        style: const TextStyle(
                          color: M3.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showArrow) const Glyph('chevron_right', size: 16, color: M3.muted),
            ],
          ),
        ),
      ),
    ),
  );
}

class ChoiceChipM3 extends StatelessWidget {
  const ChoiceChipM3({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 40,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(13),
    child: Container(
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: selected ? M3.accentSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: selected ? M3.accent : M3.muted,
          fontSize: 13,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
        ),
      ),
    ),
  );
}

class TextFieldM3 extends StatelessWidget {
  const TextFieldM3({
    super.key,
    required this.controller,
    this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.suffix,
    this.label,
  });
  final TextEditingController controller;
  final String? hint;
  final String? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final leading = icon;
    return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (label != null) ...[
        Text(
          label!,
          style: const TextStyle(
            color: M3.ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
      ],
      TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(color: M3.ink, fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: leading == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: 14, right: 10),
                  child: Glyph(
                    leading,
                    size: 20,
                    color: leading == 'lock' ? M3.rose : M3.ink,
                  ),
                ),
          prefixIconConstraints: const BoxConstraints(minWidth: 44),
          suffixIcon: suffix,
          constraints: const BoxConstraints(minHeight: 54),
        ),
      ),
    ],
    );
  }
}

class ErrorNote extends StatelessWidget {
  const ErrorNote(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      message,
      style: const TextStyle(color: Color(0xFFFFB4AB), fontSize: 13),
    ),
  );
}

class PageStepper extends StatelessWidget {
  const PageStepper({
    super.key,
    required this.page,
    required this.total,
    required this.onChanged,
  });
  final int page, total;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        tooltip: 'Página anterior',
        onPressed: page == 0 ? null : () => onChanged(page - 1),
        icon: const Icon(Icons.chevron_left),
      ),
      Flexible(
        child: Semantics(
          liveRegion: true,
          child: Text('Página ${page + 1} de $total'),
        ),
      ),
      IconButton(
        tooltip: 'Página siguiente',
        onPressed: page + 1 == total ? null : () => onChanged(page + 1),
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );
}
