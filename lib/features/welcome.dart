import 'dart:async';

import 'package:flutter/material.dart';

import '../core/auth_service.dart';
import '../core/content.dart';
import '../core/design.dart';
import '../core/preferences.dart';
import 'opening_video.dart';

/// Entrada ilustrada. La pantalla de carga se encarga de abrir el video.
class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key, required this.nextRoute});

  final String nextRoute;

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen> {
  Timer? timer;
  bool leaving = false;

  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(milliseconds: 1400), proceed);
  }

  void proceed() {
    if (!mounted || leaving || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    leaving = true;
    Navigator.pushReplacementNamed(context, widget.nextRoute);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF101C17),
    body: AppFrame(
      image: 'assets/m3/entry_launch.jpg',
      alignment: Alignment.topCenter,
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.transparent,
          Color(0xFF101C17),
          Color(0xFF101C17),
        ],
        stops: [0, .46, .76, 1],
      ),
      child: SafeArea(
        child: Center(
          child: Column(
            children: [
              const Spacer(flex: 7),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Vuelve a ti.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: M3.ink,
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.4,
                  ),
                ),
              ),
              const Spacer(),
              const BrandLockup(markSize: 32),
              const Spacer(),
            ],
          ),
        ),
      ),
    ),
  );
}

enum SplashVariant { standard, bruma, bosque }

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.preferences,
    this.variant = SplashVariant.standard,
    this.replayIntro = false,
    this.waitForContinue = false,
  });
  final Preferences preferences;
  final SplashVariant variant;
  final bool replayIntro;
  final bool waitForContinue;
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final controller =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2200),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) _continue();
      });

  @override
  void initState() {
    super.initState();
    if (!widget.waitForContinue) controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  bool leaving = false;

  void _continue() {
    if (leaving || ModalRoute.of(context)?.isCurrent != true) return;
    leaving = true;
    final prefs = widget.preferences;
    final next = widget.variant == SplashVariant.bosque
        ? '/spin'
        : widget.replayIntro || !prefs.welcomeSeen
        ? '/welcome'
        : prefs.onboardingDone
        ? '/home'
        : '/onboarding/reminder';
    OpeningVideoScreen.open(context, next);
  }

  @override
  Widget build(BuildContext context) {
    final bruma = widget.variant == SplashVariant.bruma;
    final bosque = widget.variant == SplashVariant.bosque;
    final image = bruma
        ? 'splash_bruma'
        : bosque
        ? 'splash_bosque'
        : 'entry_splash';
    final topScrim = bruma
        ? const Color(0xE5201A14)
        : bosque
        ? const Color(0xE50E1914)
        : const Color(0xE5101819);
    final accent = bruma ? const Color(0xFFF1C58E) : const Color(0xFFC3E8C7);
    final slogan = bruma
        ? 'Date un momento para respirar.'
        : bosque
        ? 'Dos minutos\npara ti.'
        : 'Date un momento para respirar.';
    final promise = bruma
        ? 'Respira despacio y suelta los hombros.'
        : bosque
        ? '¿Cómo te sientes ahora?'
        : 'Tu práctica empieza en un momento.';
    final loading = bruma
        ? 'PREPARANDO TU PAUSA'
        : bosque
        ? 'ABRIENDO TU ESPACIO'
        : 'PREPARANDO TU PAUSA';

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.waitForContinue ? null : _continue,
      child: Scaffold(
        backgroundColor: M3.bg,
        body: AppFrame(
          image: 'assets/m3/$image.jpg',
          gradient: bruma || bosque
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    topScrim.withValues(alpha: 0.97),
                    topScrim.withValues(alpha: 0.86),
                    topScrim.withValues(alpha: 0.30),
                    topScrim.withValues(alpha: 0),
                    topScrim.withValues(alpha: 0),
                    topScrim.withValues(alpha: 0.92),
                    topScrim,
                    topScrim,
                  ],
                  stops: const [0, 0.08, 0.22, 0.34, 0.48, 0.64, 0.76, 1],
                )
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x66101819),
                    Color(0x00101819),
                    Color(0xDC101819),
                    Color(0xFF101819),
                  ],
                  stops: [0, 0.528, 0.768, 1],
                ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  if (bruma || bosque) ...[
                    const BrandLockup(markSize: 32, fontSize: 24),
                    const Spacer(flex: 2),
                  ] else
                    const Spacer(flex: 3),
                  if (!bruma && !bosque) const Mark(size: 96, light: true),
                  if (!bruma && !bosque) const SizedBox(height: 14),
                  if (!bruma && !bosque)
                    Text(
                      'mantralia',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: M3.ink,
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -1.2,
                        height: 1.1,
                        shadows: const [
                          Shadow(
                            color: Color(0xE0000000),
                            blurRadius: 18,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  if (!bruma && !bosque) const SizedBox(height: 4),
                  if (!bruma && !bosque)
                    Text(
                      'Date un momento para respirar.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: M3.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        shadows: const [
                          Shadow(
                            color: Color(0xE0000000),
                            blurRadius: 14,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  if (!bruma && !bosque) const Spacer(flex: 5),
                  if (!bruma && !bosque)
                    Text(
                      'Tu práctica empieza en un momento.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: M3.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  if (!bruma && !bosque)
                    SizedBox(
                      height: MediaQuery.sizeOf(context).height >= 740
                          ? 65
                          : 24,
                    ),
                  if (bruma || bosque) ...[
                    const Spacer(),
                    Text(
                      slogan,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFFFFDF8),
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.8,
                        height: 1.16,
                        shadows: [
                          Shadow(
                            color: Color(0xCC000000),
                            blurRadius: 14,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      promise,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFE2E1DB),
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                        shadows: [
                          Shadow(
                            color: Color(0xCC000000),
                            blurRadius: 12,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 54),
                  ],
                  if (widget.waitForContinue)
                    FilledButton(
                      onPressed: _continue,
                      child: const Text('Continuar'),
                    )
                  else ...[
                    SizedBox(
                      width: 140,
                      child: AnimatedBuilder(
                        animation: controller,
                        builder: (context, _) => ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            minHeight: 4,
                            value: controller.value,
                            backgroundColor: const Color(0x32FFFFFF),
                            valueColor: AlwaysStoppedAnimation(accent),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      loading,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: bruma ? accent : M3.body,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                  SizedBox(
                    height:
                        !bruma &&
                            !bosque &&
                            MediaQuery.sizeOf(context).height >= 740
                        ? 50
                        : 8,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.preferences,
    required this.auth,
    this.initialPage = 0,
  });
  final Preferences preferences;
  final AuthService auth;
  final int initialPage;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final PageController pageController = PageController(
    initialPage: widget.initialPage.clamp(0, welcomeVariants.length - 1),
  );
  late int page = widget.initialPage.clamp(0, welcomeVariants.length - 1);

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void go(int target) {
    pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  bool starting = false;

  Future<void> start(String route) async {
    if (starting) return;
    if (route == '/onboarding' &&
        !widget.preferences.onboardingDone &&
        widget.preferences.firstRunCheckinStep == null) {
      setState(() => starting = true);
      try {
        await widget.preferences.saveCheckin({'first_run_checkin_step': 0});
      } catch (_) {
        if (!mounted) return;
        setState(() => starting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir la personalización. Inténtalo de nuevo.')),
        );
        return;
      }
      if (!mounted) return;
      setState(() => starting = false);
    }
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext ctx) {
    final v = welcomeVariants[page];
    final largeText = MediaQuery.textScalerOf(context).scale(15) > 20;
    return Scaffold(
      backgroundColor: const Color(0xFF0D1719),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: pageController,
                    itemCount: welcomeVariants.length,
                    onPageChanged: (i) => setState(() => page = i),
                    itemBuilder: (context, i) =>
                        _WelcomePage(variant: welcomeVariants[i]),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, largeText ? 8 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < welcomeVariants.length; i++)
                            Semantics(
                              button: true,
                              selected: i == page,
                              label: '${i + 1} de ${welcomeVariants.length}',
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => go(i),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 8,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: i == page ? 22 : 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: i == page
                                          ? M3.ink
                                          : const Color(0xA6FFFFFF),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      PrimaryAction(
                        label: v.cta,
                        onPressed: starting ? null : () => start(v.next),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/login'),
                          child: largeText
                              ? const Text('Iniciar sesión')
                              : Text.rich(
                                  TextSpan(
                                    children: [
                                      const TextSpan(
                                        text: '¿Ya tienes cuenta?  ',
                                        style: TextStyle(
                                          color: Color(0xFFBDCFCC),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Iniciar sesión',
                                        style: TextStyle(
                                          color: v.accent,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.variant});
  final WelcomeVariant variant;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final largeText = MediaQuery.textScalerOf(context).scale(15) > 20;
      final tall = box.maxHeight > 585 && !largeText;
      final heroHeight = (box.maxHeight * (tall ? .47 : .34)).clamp(
        largeText ? 76.0 : 100.0,
        475.0,
      );
      return SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: heroHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/m3/${variant.image}.jpg',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -.28),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xA20D1719),
                          Color(0x200D1719),
                          Color(0xFF0D1719),
                        ],
                        stops: [0, .59, 1],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: tall ? 30 : 16),
                      child: const BrandLockup(markSize: 32),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, tall ? 16 : 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    variant.eyebrow,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: M3.accent,
                      fontSize: 13,
                      letterSpacing: 1.3,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: tall ? 16 : 8),
                  Text(
                    variant.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: M3.ink,
                      fontSize: tall ? 33 : 25,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.7,
                    ),
                  ),
                  SizedBox(height: tall ? 16 : 8),
                  Text(
                    variant.body,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: M3.body, fontSize: 15),
                  ),
                  SizedBox(height: tall ? 16 : 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (icon, label) in variant.steps)
                        Expanded(
                          child: Column(
                            spacing: 8,
                            children: [
                              IconBadge(
                                icon: icon,
                                size: tall ? 42 : 34,
                                radius: 24,
                                iconSize: 18,
                              ),
                              Text(label, textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Acceso  (mandala3.pen · página Acceso: mV6mG, yegCO, HteV1, Y1pPxj, e6F0A, q7lvM, M6M6Me)

const _authBg = Color(0xFF101819);
const _authBody = Color(0xFFBDCFCC);
const _authFieldStroke = Color(0xFF49494F);
const _authFieldIcon = Color(0xFFF8F7F3);
const _authLockIcon = Color(0xFFF4E4C6);

class _AuthFrame extends StatelessWidget {
  const _AuthFrame({
    required this.image,
    required this.heroHeight,
    required this.contentTop,
    required this.eyebrow,
    required this.title,
    required this.children,
    this.subtitle,
    this.footer,
    this.legal,
  });

  final String image;
  final double heroHeight;
  final double contentTop;
  final String eyebrow;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? footer;
  final Widget? legal;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final available =
        media.size.height - media.padding.vertical - media.viewInsets.bottom;
    final mainForm = footer != null;
    final artGap = mainForm
        ? ((available - 760) * .6).clamp(4.0, contentTop - 58)
        : (available * .30).clamp(28.0, contentTop - 58);
    return Scaffold(
      backgroundColor: _authBg,
      body: ColoredBox(
        color: _authBg,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: (artGap + media.padding.top + 116).clamp(
                    0.0,
                    heroHeight,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/m3/$image.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xD9090D0B),
                            Color(0x80090D0B),
                            Color(0x00090D0B),
                            Color(0x33101819),
                            Color(0xFF101819),
                          ],
                          stops: [0, 0.26, 0.5, 0.72, 1],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: SafeArea(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: SizedBox(
                              height: 44,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: _RoundBack(
                                      onTap: () => Navigator.maybePop(context),
                                    ),
                                  ),
                                  const Center(
                                    child: BrandLockup(markSize: 32),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: artGap),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  eyebrow,
                                  style: const TextStyle(
                                    color: M3.accent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  title,
                                  style: const TextStyle(
                                    color: Color(0xFFF7F5F2),
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.6,
                                    height: 1.12,
                                  ),
                                ),
                                if (subtitle != null) ...[
                                  const SizedBox(height: 10),
                                  Text(
                                    subtitle!,
                                    style: const TextStyle(
                                      color: _authBody,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                ...children,
                              ],
                            ),
                          ),
                          if (footer != null) const SizedBox(height: 8),
                          if (footer != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: footer!,
                            ),
                          if (legal != null) ...[
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: legal!,
                            ),
                          ],
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundBack extends StatelessWidget {
  const _RoundBack({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Volver',
    child: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xE6121B22),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x80F7ECD4)),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: const Glyph(
          'arrow_back_ios_new',
          color: Color(0xFFFFF9EF),
          size: 16,
        ),
      ),
    ),
  );
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
  });
  final TextEditingController controller;
  final String label;
  final String hint;
  final String icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: Color(0xFFF7F5F2),
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 8),
      TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: Color(0xFFF7F5F2),
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            color: _authBody,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          filled: true,
          fillColor: M3.surface,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Glyph(
              icon,
              size: 21,
              color: icon == 'lock' ? _authLockIcon : _authFieldIcon,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 46),
          suffixIcon: suffix,
          constraints: const BoxConstraints(minHeight: 54),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: _authFieldStroke),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: _authFieldStroke),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: M3.accent, width: 1.4),
          ),
        ),
      ),
    ],
  );
}

class _SocialRow extends StatelessWidget {
  const _SocialRow({required this.onUnavailable});
  final void Function(String provider) onUnavailable;

  @override
  Widget build(BuildContext context) {
    Widget button(String label, String asset, String provider) => Expanded(
      child: Semantics(
        button: true,
        label: 'Continuar con $label',
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => onUnavailable(provider),
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: M3.surfaceElevated,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: _authFieldStroke),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(asset, width: 19, height: 19),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFF7F5F2),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Row(
      children: [
        button('Google', 'assets/brand/auth-google-t.png', 'Google'),
        const SizedBox(width: 12),
        button('Apple', 'assets/brand/auth-apple-t.png', 'Apple'),
      ],
    );
  }
}

class _AuthLink extends StatelessWidget {
  const _AuthLink(this.label, {required this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(
          color: M3.accent,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _AuthFooter extends StatelessWidget {
  const _AuthFooter({
    required this.question,
    required this.action,
    required this.onTap,
  });
  final String question;
  final String action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Flexible(
        child: Text(
          question,
          style: const TextStyle(
            color: _authBody,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      TextButton(
        onPressed: onTap,
        child: Text(
          action,
          style: const TextStyle(
            color: M3.accent,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

String _authError(Object error) => switch (error) {
  AuthFailure(status: 0) =>
    'El servicio de acceso no está disponible en esta compilación.',
  AuthFailure(status: 429) =>
    'Demasiados intentos. Espera un momento antes de volver a probar.',
  AuthFailure(status: 401 || 403) => 'Revisa tu correo y tu contraseña.',
  AuthFailure() => 'No pudimos completar la solicitud. Inténtalo de nuevo.',
  _ => 'No pudimos completar la solicitud. Inténtalo de nuevo.',
};

// ---------------------------------------------------------------------------
// Login · mV6mG

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.preferences, required this.auth});
  final Preferences preferences;
  final AuthService auth;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  String? error;
  bool busy = false;
  bool hide = true;
  bool remember = false;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.auth.signIn(email.text.trim(), password.text);
      await widget.preferences.finishOnboarding();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => error = _authError(e));
    } catch (_) {
      if (mounted) setState(() => error = _authError(const AuthFailure(500)));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthFrame(
    image: 'entry_login',
    heroHeight: 300,
    contentTop: 278,
    eyebrow: 'BIENVENIDO DE NUEVO',
    title: 'Vuelve a tu centro.',
    subtitle: 'Retoma tus prácticas donde las dejaste.',
    legal: const Text(
      'Al entrar, aceptas los Términos y la Política de Privacidad de Mantralia.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: _authBody,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
    ),
    footer: _AuthFooter(
      question: '¿No tienes cuenta?',
      action: 'Crear cuenta',
      onTap: () => Navigator.pushReplacementNamed(context, '/register'),
    ),
    children: [
      _AuthField(
        controller: email,
        label: 'Correo electrónico',
        hint: 'tu@email.com',
        icon: 'mail',
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 8),
      _AuthField(
        controller: password,
        label: 'Contraseña',
        hint: '••••••••',
        icon: 'lock',
        obscure: hide,
        suffix: Padding(
          padding: const EdgeInsets.only(right: 6),
          child: TextButton(
            onPressed: () => setState(() => hide = !hide),
            child: Text(
              hide ? 'Mostrar' : 'Ocultar',
              style: const TextStyle(
                color: M3.accent,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Semantics(
            button: true,
            toggled: remember,
            label: 'Recordarme',
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => setState(() => remember = !remember),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: remember ? M3.accent : const Color(0xFFA0A6AE),
                        width: 1.5,
                      ),
                      color: remember ? M3.accent : Colors.transparent,
                    ),
                    child: remember
                        ? const Glyph('check', size: 12, color: M3.onAccent)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Recordarme',
                    style: TextStyle(color: _authBody, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/recover'),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              '¿Olvidaste tu contraseña?',
              style: TextStyle(
                color: M3.accent,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      if (error != null) ErrorNote(error!),
      const SizedBox(height: 10),
      PrimaryAction(
        label: busy ? 'Entrando...' : 'Iniciar sesión',
        onPressed: busy ? null : submit,
        icon: 'arrow_forward',
      ),
      const SizedBox(height: 12),
      const Center(
        child: Text(
          'o continúa con',
          style: TextStyle(
            color: _authBody,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      const SizedBox(height: 6),
      _SocialRow(
        onUnavailable: (provider) =>
            setState(() => error = _authError(const AuthFailure(0))),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Registro · yegCO

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.preferences,
    required this.auth,
  });
  final Preferences preferences;
  final AuthService auth;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  String? error;
  bool busy = false;
  bool hide = true;
  AuthResult? pending;
  String? info;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      busy = true;
      error = null;
      info = null;
    });
    try {
      final waiting = pending;
      if (waiting != null) {
        final verified = await widget.auth.verify(waiting);
        if (!mounted) return;
        if (!verified) {
          setState(
            () => error = 'Tu correo aún no está confirmado. Abre el enlace que te enviamos.',
          );
          return;
        }
      } else {
        if (name.text.trim().isNotEmpty) {
          await widget.preferences.saveName(name.text);
        }
        final result = await widget.auth.register(
          email.text.trim(),
          password.text,
        );
        if (!mounted) return;
        if (result.pendingTicket != null) {
          setState(() => pending = result);
          return;
        }
      }
      await widget.preferences.finishOnboarding();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => error = _authError(e));
    } catch (_) {
      if (mounted) setState(() => error = _authError(const AuthFailure(500)));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resend() async {
    final ticket = pending;
    if (ticket == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.auth.resend(ticket);
      if (mounted) setState(() => info = 'Correo reenviado a ${ticket.email}.');
    } on AuthFailure catch (e) {
      if (mounted) setState(() => error = _authError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (pending != null) {
      return _AuthFrame(
        image: 'entry_check',
        heroHeight: 420,
        contentTop: 400,
        eyebrow: 'VERIFICA TU CORREO',
        title: 'Revisa tu correo',
        subtitle: 'Te enviamos un enlace de verificación a ${pending!.email}.',
        children: [
          PrimaryAction(
            label: busy ? 'Comprobando...' : 'Comprobar mi correo',
            onPressed: busy ? null : submit,
          ),
          const SizedBox(height: 10),
          if (info != null) ...[
            Text(info!, style: const TextStyle(color: M3.accent, fontSize: 13)),
            const SizedBox(height: 8),
          ],
          if (error != null) ErrorNote(error!),
          _AuthLink('Reenviar correo', onTap: busy ? null : resend),
        ],
      );
    }
    return _AuthFrame(
      image: 'entry_register',
      heroHeight: 258,
      contentTop: 203,
      eyebrow: 'EMPIEZA HOY',
      title: 'Crea tu cuenta.',
      subtitle: 'Guarda tus rituales y vuelve cuando quieras.',
      legal: const Text(
        'Al crear tu cuenta, aceptas los Términos y la Política de Privacidad.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: M3.muted,
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
      ),
      footer: _AuthFooter(
        question: '¿Ya tienes cuenta?',
        action: 'Entrar',
        onTap: () => Navigator.pushReplacementNamed(context, '/login'),
      ),
      children: [
        _AuthField(
          controller: name,
          label: 'Nombre',
          hint: 'Tu nombre',
          icon: 'person',
        ),
        const SizedBox(height: 8),
        _AuthField(
          controller: email,
          label: 'Correo electrónico',
          hint: 'tu@email.com',
          icon: 'mail',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 8),
        _AuthField(
          controller: password,
          label: 'Contraseña',
          hint: 'Crea una contraseña',
          icon: 'lock',
          obscure: hide,
          suffix: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: TextButton(
              onPressed: () => setState(() => hide = !hide),
              child: Text(
                hide ? 'Mostrar' : 'Ocultar',
                style: const TextStyle(
                  color: M3.accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        if (error != null) ...[const SizedBox(height: 6), ErrorNote(error!)],
        const SizedBox(height: 10),
        PrimaryAction(
          label: busy ? 'Creando cuenta...' : 'Crear mi cuenta',
          onPressed: busy ? null : submit,
          icon: 'arrow_forward',
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'o regístrate con',
            style: TextStyle(
              color: _authBody,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 6),
        _SocialRow(
          onUnavailable: (provider) =>
              setState(() => error = _authError(const AuthFailure(0))),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Recuperación · HteV1 (1/3), Y1pPxj (2/3), e6F0A (3/3), q7lvM, M6M6Me

class RecoverScreen extends StatefulWidget {
  const RecoverScreen({
    super.key,
    required this.preferences,
    required this.auth,
  });
  final Preferences preferences;
  final AuthService auth;
  @override
  State<RecoverScreen> createState() => _RecoverScreenState();
}

class _RecoverScreenState extends State<RecoverScreen> {
  final email = TextEditingController();
  String? error;
  bool busy = false;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.auth.recover(email.text.trim());
      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/recover/check',
          arguments: email.text.trim(),
        );
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => error = _authError(e));
    } catch (_) {
      if (mounted) setState(() => error = _authError(const AuthFailure(500)));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthFrame(
    image: 'entry_recover',
    heroHeight: 512,
    contentTop: 487,
    eyebrow: 'RECUPERAR ACCESO  ·  1 DE 3',
    title: 'Recupera tu acceso',
    subtitle: 'Te enviaremos un enlace para cambiar tu contraseña.',
    children: [
      _AuthField(
        controller: email,
        label: 'Correo electrónico',
        hint: 'tu@email.com',
        icon: 'mail',
        keyboardType: TextInputType.emailAddress,
      ),
      if (error != null) ...[const SizedBox(height: 8), ErrorNote(error!)],
      const SizedBox(height: 18),
      PrimaryAction(
        label: busy ? 'Enviando...' : 'Enviar enlace',
        onPressed: busy ? null : submit,
        icon: 'arrow_forward',
      ),
      const SizedBox(height: 6),
      _AuthLink(
        'Volver al inicio de sesión',
        onTap: () => Navigator.pushReplacementNamed(context, '/login'),
      ),
    ],
  );
}

class RecoverCheckScreen extends StatefulWidget {
  const RecoverCheckScreen({
    super.key,
    required this.preferences,
    required this.auth,
    this.email = '',
  });
  final Preferences preferences;
  final AuthService auth;
  final String email;
  @override
  State<RecoverCheckScreen> createState() => _RecoverCheckScreenState();
}

class _RecoverCheckScreenState extends State<RecoverCheckScreen> {
  String? error;
  String? info;
  bool busy = false;

  Future<void> resend() async {
    if (widget.email.isEmpty) {
      Navigator.pushReplacementNamed(context, '/recover');
      return;
    }
    setState(() {
      busy = true;
      error = null;
      info = null;
    });
    try {
      await widget.auth.recover(widget.email);
      if (mounted) setState(() => info = 'Enlace reenviado a ${widget.email}.');
    } on AuthFailure catch (e) {
      if (mounted) setState(() => error = _authError(e));
    } catch (_) {
      if (mounted) setState(() => error = _authError(const AuthFailure(500)));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _AuthFrame(
    image: 'entry_check',
    heroHeight: 542,
    contentTop: 517,
    eyebrow: 'RECUPERAR ACCESO  ·  2 DE 3',
    title: 'Revisa tu correo',
    subtitle: 'Si el correo está registrado, recibirás un enlace para cambiar tu contraseña.',
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: M3.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: M3.border),
        ),
        child: const Text(
          '¿No llegó? Revisa el correo no deseado.',
          style: TextStyle(
            color: _authBody,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            height: 1.35,
          ),
        ),
      ),
      if (info != null) ...[
        const SizedBox(height: 10),
        Text(info!, style: const TextStyle(color: M3.accent, fontSize: 13)),
      ],
      if (error != null) ...[const SizedBox(height: 8), ErrorNote(error!)],
      const SizedBox(height: 18),
      PrimaryAction(
        label: busy ? 'Enviando...' : 'Reenviar enlace',
        onPressed: busy ? null : resend,
        icon: 'arrow_forward',
      ),
      const SizedBox(height: 6),
      _AuthLink(
        'Ya abrí el enlace',
        onTap: () => Navigator.pushNamed(context, '/recover/new-password'),
      ),
      _AuthLink(
        'Usar otro correo',
        onTap: () => Navigator.pushReplacementNamed(context, '/recover'),
      ),
    ],
  );
}

class RecoverNewPasswordScreen extends StatelessWidget {
  const RecoverNewPasswordScreen({super.key, required this.preferences});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) => _AuthFrame(
    image: 'entry_password',
    heroHeight: 416,
    contentTop: 391,
    eyebrow: 'RECUPERAR ACCESO',
    title: 'Abre el enlace de recuperación',
    subtitle: 'Usa el enlace del correo para cambiar tu contraseña.',
    children: [
      PrimaryAction(
        label: 'Solicitar un enlace',
        onPressed: () => Navigator.pushReplacementNamed(context, '/recover'),
      ),
      _AuthLink(
        'Volver al inicio de sesión',
        onTap: () => Navigator.pushReplacementNamed(context, '/login'),
      ),
    ],
  );
}

class RecoverConfirmScreen extends StatelessWidget {
  const RecoverConfirmScreen({super.key, required this.preferences});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) => _AuthFrame(
    image: 'entry_confirm',
    heroHeight: 634,
    contentTop: 609,
    eyebrow: 'RECUPERAR ACCESO',
    title: 'Vuelve a iniciar sesión',
    subtitle:
        'Si ya cambiaste tu contraseña desde el enlace, úsala para entrar.',
    children: [
      PrimaryAction(
        label: 'Iniciar sesión',
        onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
      ),
    ],
  );
}

class RecoverExpiredScreen extends StatelessWidget {
  const RecoverExpiredScreen({
    super.key,
    required this.preferences,
    required this.auth,
  });
  final Preferences preferences;
  final AuthService auth;
  @override
  Widget build(BuildContext context) => _AuthFrame(
    image: 'entry_expired',
    heroHeight: 619,
    contentTop: 594,
    eyebrow: 'RECUPERAR ACCESO',
    title: 'Este enlace ya venció',
    subtitle: 'Pide otro enlace y abre el correo más reciente.',
    children: [
      PrimaryAction(
        label: 'Solicitar otro enlace',
        onPressed: () => Navigator.pushReplacementNamed(context, '/recover'),
        icon: 'arrow_forward',
      ),
      const SizedBox(height: 6),
      _AuthLink(
        'Volver al inicio de sesión',
        onTap: () => Navigator.pushReplacementNamed(context, '/login'),
      ),
    ],
  );
}
