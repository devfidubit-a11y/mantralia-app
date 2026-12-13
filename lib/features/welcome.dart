import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app.dart';
import '../core/preferences.dart';
import '../l10n/app_text.dart';

const openingBackground = Color(0xFFF5F8F5);
const welcomeBackground = Color(0xFFF2F6F3);
const _ink = Color(0xFF192F2B);
const _link = Color(0xFF166451);
const _pill = Color(0xEBFFFFFF);

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.page,
    required this.preferences,
  });
  final int page;
  final Preferences preferences;

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    if (page >= 4) {
      return _WelcomePracticePage(choices: page == 5, preferences: preferences);
    }
    return WelcomeFrame(
      page: page,
      onBack: () {
        if (nav.canPop()) {
          nav.pop();
        } else {
          nav.pushReplacementNamed('/welcome/${page - 1}');
        }
      },
      onSkip: () => enterApp(context, preferences),
      onPrimary: () {
        if (page < 3) {
          nav.pushNamed('/welcome/${page + 1}');
        } else {
          nav.pushNamed('/metaphysics');
        }
      },
      onSecondary: page == 1
          ? () => nav.pushNamed('/login')
          : () => openMain(context, '/explore'),
      onContinue: page == 3 ? () => nav.pushNamed('/welcome/4') : null,
      onMeditation: () => nav.pushNamed('/meditations'),
      onPetition: () => nav.pushNamed('/welcome/petition'),
    );
  }
}

enum WelcomeSplash {
  standard('landscape', 'Vuelve a ti.', openingBackground),
  bruma('bruma', 'Lo posible empieza\ncon un paso.', Color(0xFFF5F8F5)),
  bosque('bosque', 'Lo que cuidas hoy\ncrece contigo.', Color(0xFFF5F8F5));

  const WelcomeSplash(this.image, this.title, this.background);
  final String image, title;
  final Color background;

  static final configured = switch (const String.fromEnvironment(
    'MANTRALIA_SPLASH',
  )) {
    'bruma' => bruma,
    'bosque' => bosque,
    _ => standard,
  };
}

class WelcomeFrame extends StatelessWidget {
  const WelcomeFrame({
    super.key,
    this.page = 0,
    this.splash = WelcomeSplash.standard,
    this.onBack,
    this.onSkip,
    this.onPrimary,
    this.onSecondary,
    this.onMeditation,
    this.onPetition,
    this.onRetry,
    this.onContinue,
  });
  final int page;
  final WelcomeSplash splash;
  final VoidCallback? onBack,
      onSkip,
      onPrimary,
      onSecondary,
      onMeditation,
      onPetition,
      onRetry,
      onContinue;

  static const _pages = [
    ('landscape', 608.0, 'Vuelve a ti.', '', '', ''),
    (
      'seed',
      560.0,
      '¿Qué deseas\ncultivar hoy?',
      'Medita, explora la manifestación o escribe una petición al universo.',
      'Descubrir las prácticas',
      'Ya tengo cuenta',
    ),
    (
      'notebook',
      480.0,
      'Una pausa o\nuna petición.',
      'Elige cómo empezar hoy.',
      'Conocer la manifestación',
      'Explorar por mi cuenta',
    ),
    (
      'threshold',
      560.0,
      'Manifestación,\npaso a paso.',
      'Imagina lo que deseas y elige un gesto que puedas practicar hoy.',
      'Explorar manifestación',
      'Ver todos los caminos',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final (pageImage, height, pageTitle, copy, primary, secondary) =
        _pages[page];
    final opening = page == 0;
    final insets = MediaQuery.paddingOf(context);
    final image = opening ? splash.image : pageImage;
    final title = opening ? splash.title : pageTitle;
    final surface = opening ? splash.background : welcomeBackground;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (page == 1 ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light)
              .copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: surface,
                systemNavigationBarIconBrightness: Brightness.dark,
              ),
      child: Scaffold(
        backgroundColor: surface,
        body: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: (box.maxHeight * height / 932).clamp(
                                180.0,
                                height,
                              ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.asset(
                                    'assets/images/welcome-$image.webp',
                                    fit: BoxFit.cover,
                                    excludeFromSemantics: true,
                                  ),
                                  if (!opening)
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      height: 120,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              const Color(0x00F2F6F3),
                                              welcomeBackground,
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (!opening)
                                    Positioned(
                                      top: insets.top < 54
                                          ? 64
                                          : insets.top + 10,
                                      left: 24,
                                      right: 24,
                                      child: _WelcomeHeader(
                                        onBack: page == 1 ? null : onBack,
                                        onSkip: onSkip,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                24,
                                opening ? 72 : 24,
                                24,
                                opening ? insets.bottom + 24 : 0,
                              ),
                              child: Column(
                                crossAxisAlignment: opening
                                    ? CrossAxisAlignment.center
                                    : CrossAxisAlignment.stretch,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      context.t(title),
                                      textAlign: opening
                                          ? TextAlign.center
                                          : null,
                                      style: TextStyle(
                                        fontSize: opening ? 38 : 32,
                                        color: _ink,
                                        height: 1.15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: opening ? 10 : 16),
                                  if (opening)
                                    _WelcomeBrand(
                                      width: 178,
                                      background: surface,
                                    )
                                  else
                                    Text(
                                      context.t(copy),
                                      textAlign: opening
                                          ? TextAlign.center
                                          : null,
                                      style: TextStyle(
                                        fontSize: page == 2 ? 16 : 17,
                                        height: 1.45,
                                        color: const Color(0xFF344E47),
                                      ),
                                    ),
                                  if (page == 2) ...[
                                    const SizedBox(height: 14),
                                    _WelcomeButton(
                                      'Escribir una petición al universo',
                                      onPetition,
                                      alternative: true,
                                    ),
                                    const SizedBox(height: 12),
                                    _WelcomeButton(
                                      'Elegir una meditación',
                                      onMeditation,
                                      alternative: true,
                                    ),
                                  ],
                                  if (onRetry case final retry?) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      context.t('No pudimos abrir Mantralia.'),
                                      style: TextStyle(color: _ink),
                                    ),
                                    _WelcomeLink('Volver a intentar', retry),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (!opening)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              24,
                              26,
                              24,
                              insets.bottom.clamp(34.0, double.infinity),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (onContinue != null) ...[
                                  _WelcomeButton('Continuar', onContinue),
                                  _WelcomeLink(primary, onPrimary),
                                ] else
                                  _WelcomeButton(primary, onPrimary),
                                const SizedBox(height: 12),
                                _WelcomeLink(secondary, onSecondary),
                              ],
                            ),
                          ),
                      ],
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
}

class _WelcomePracticePage extends StatelessWidget {
  const _WelcomePracticePage({
    required this.choices,
    required this.preferences,
  });
  final bool choices;
  final Preferences preferences;

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final image = choices ? 'notebook' : 'threshold';
    return Scaffold(
      backgroundColor: welcomeBackground,
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: LayoutBuilder(
              builder: (context, box) {
                final heroHeight = choices ? 306.0 : 490.0;
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: (box.maxHeight * heroHeight / 898).clamp(
                          150.0,
                          heroHeight,
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/images/welcome-$image.webp',
                              fit: BoxFit.cover,
                              excludeFromSemantics: true,
                            ),
                            Positioned(
                              top: top < 36 ? 48 : top + 8,
                              left: 24,
                              right: 24,
                              child: _WelcomeHeader(
                                onBack: () {
                                  if (nav.canPop()) {
                                    nav.pop();
                                  } else {
                                    nav.pushReplacementNamed(
                                      choices ? '/welcome/4' : '/welcome/3',
                                    );
                                  }
                                },
                                onSkip: () => enterApp(context, preferences),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                choices
                                    ? '¿Cómo quieres\nempezar?'
                                    : 'Un minuto\npara ti.',
                                style: TextStyle(
                                  fontSize: choices ? 40 : 48,
                                  height: 1.12,
                                  letterSpacing: -1,
                                  color: _ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              choices ? 'Elige lo que te apetezca hoy.' : 'Haz una pausa y elige algo que quieras cuidar hoy.',
                              style: TextStyle(
                                fontSize: choices ? 18 : 19,
                                height: 1.4,
                                color: const Color(0xFF344E47),
                              ),
                            ),
                            const SizedBox(height: 28),
                            if (choices) ...[
                              for (final (icon, title, subtitle, route)
                                  in const [
                                    (
                                      Icons.self_improvement,
                                      'Meditar',
                                      'Nota dónde se apoya tu cuerpo.',
                                      '/welcome/body',
                                    ),
                                    (
                                      Icons.edit_outlined,
                                      'Escribir una petición',
                                      'Pon en palabras algo que deseas.',
                                      '/welcome/petition',
                                    ),
                                    (
                                      Icons.visibility_outlined,
                                      'Visualizar una intención',
                                      'Imagina un paso que quieras dar.',
                                      '/metaphysics',
                                    ),
                                  ]) ...[
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  minTileHeight: 88,
                                  leading: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE0EBE5),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Icon(icon, color: _link),
                                  ),
                                  title: Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w600,
                                      color: _ink,
                                    ),
                                  ),
                                  subtitle: Text(
                                    subtitle,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Color(0xFF344E47),
                                    ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right,
                                    color: _link,
                                  ),
                                  onTap: () => nav.pushNamed(route),
                                ),
                                if (route != '/metaphysics')
                                  const Divider(height: 9, indent: 62),
                              ],
                              const SizedBox(height: 24),
                              _WelcomeButton(
                                'Conocer la personalización',
                                () => nav.pushNamed('/welcome/personalize'),
                              ),
                              const SizedBox(height: 12),
                              _WelcomeOutline('Volver a la bienvenida', () {
                                if (nav.canPop()) {
                                  nav.pop();
                                } else {
                                  nav.pushReplacementNamed('/welcome/4');
                                }
                              }),
                            ] else ...[
                              _WelcomeButton(
                                'Empezar con 1 minuto',
                                () => nav.pushNamed('/welcome/minute'),
                              ),
                              const SizedBox(height: 12),
                              _WelcomeOutline(
                                'Escribir una petición al universo',
                                () => nav.pushNamed('/welcome/petition'),
                              ),
                              const SizedBox(height: 12),
                              _WelcomeOutline(
                                'Elegir una manifestación',
                                () => nav.pushNamed('/welcome/manifestation'),
                              ),
                              const SizedBox(height: 12),
                              _WelcomeOutline(
                                'Ver más formas de empezar',
                                () => nav.pushNamed('/welcome/5'),
                              ),
                              const SizedBox(height: 9),
                              _WelcomeLink(
                                'Ya tengo cuenta',
                                () => nav.pushNamed('/login'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeOutline extends StatelessWidget {
  const _WelcomeOutline(this.label, this.onPressed);
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 52),
      backgroundColor: _pill,
      foregroundColor: _ink,
      side: const BorderSide(color: Color(0xFFC5D3CA)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    ),
    child: Text(context.t(label), textAlign: TextAlign.center),
  );
}

class _WelcomeBrand extends StatelessWidget {
  const _WelcomeBrand({required this.width, required this.background});
  final double width;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: 44,
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(22),
    ),
    child: const FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Mark(32),
          SizedBox(width: 8),
          Text(
            'mantralia',
            style: TextStyle(
              color: _ink,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({this.onBack, this.onSkip});
  final VoidCallback? onBack, onSkip;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final labelWidth = (MediaQuery.textScalerOf(context).scale(15) * 5.2 + 20)
          .ceilToDouble();
      // Keep room for the centered lockup (174) plus an edge control on
      // each side; otherwise the exit drops to a second row.
      final compact =
          box.maxWidth < 174 + 16 + 2 * (labelWidth > 48 ? labelWidth : 48);
      final exit = SizedBox(
        width: labelWidth,
        child: _WelcomeLink('Ir a Hoy', onSkip, pill: true),
      );
      final brand = const Center(
        child: _WelcomeBrand(width: 174, background: _pill),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Brand pinned to the bar's center; the edge controls float
                // on top so their widths never shift it.
                Positioned.fill(child: brand),
                if (onBack != null)
                  Positioned(
                    left: 0,
                    child: IconButton(
                      tooltip: 'Volver',
                      onPressed: onBack,
                      style: IconButton.styleFrom(
                        backgroundColor: _pill,
                        foregroundColor: _link,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    ),
                  ),
                if (!compact) Positioned(right: 0, child: exit),
              ],
            ),
          ),
          if (compact) ...[
            const SizedBox(height: 4),
            Align(alignment: Alignment.centerRight, child: exit),
          ],
        ],
      );
    },
  );
}

class _Mark extends StatelessWidget {
  const _Mark(this.size);
  final double size;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/brand/welcome-mark.svg',
    width: size,
    height: size,
    excludeFromSemantics: true,
  );
}

class _WelcomeButton extends StatelessWidget {
  const _WelcomeButton(this.label, this.onPressed, {this.alternative = false});
  final String label;
  final VoidCallback? onPressed;
  final bool alternative;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      backgroundColor: alternative
          ? const Color(0xFFF3EAE2)
          : const Color(0xFF142C26),
      foregroundColor: alternative ? _ink : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(alternative ? 14 : 10),
        side: alternative
            ? const BorderSide(color: Color(0xFFC5D3CA))
            : BorderSide.none,
      ),
      textStyle: TextStyle(
        fontFamily: 'Manrope',
        fontSize: alternative ? 17 : 16,
        fontWeight: FontWeight.w600,
      ),
    ),
    child: Align(
      alignment: alternative ? Alignment.centerLeft : Alignment.center,
      child: Text(
        context.t(label),
        textAlign: alternative ? TextAlign.start : TextAlign.center,
      ),
    ),
  );
}

class _WelcomeLink extends StatelessWidget {
  const _WelcomeLink(this.label, this.onPressed, {this.pill = false});
  final String label;
  final VoidCallback? onPressed;
  final bool pill;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: _link,
      backgroundColor: pill ? _pill : null,
      minimumSize: const Size(0, 44),
      padding: EdgeInsets.symmetric(horizontal: pill ? 2 : 12, vertical: 8),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 15,
        fontWeight: FontWeight.w400,
      ),
    ),
    child: Text(context.t(label), textAlign: TextAlign.center),
  );
}

class WelcomePetition extends StatefulWidget {
  const WelcomePetition({super.key, required this.preferences});
  final Preferences preferences;

  @override
  State<WelcomePetition> createState() => _WelcomePetitionState();
}

class _WelcomePetitionState extends State<WelcomePetition> {
  final note = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    note.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final text = note.text.trim();
    if (text.isEmpty || saving) return;
    setState(() => saving = true);
    final now = DateTime.now();
    try {
      await widget.preferences.saveEntry(
        JournalEntry(
          id: 'petition-${now.microsecondsSinceEpoch}',
          practice: 'Peticiones al universo',
          note: text,
          createdAt: now,
        ),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.t('No pudimos guardar tu petición. Inténtalo de nuevo.'),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.t('Peticiones al universo'))),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: note,
            enabled: !saving,
            maxLines: 5,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Mi petición'),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: saving || note.text.trim().isEmpty ? null : save,
            child: Text(context.t('Guardar en mi diario')),
          ),
        ],
      ),
    ),
  );
}
