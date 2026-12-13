import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app.dart';
import '../core/preferences.dart';
import 'practice.dart';
import '../l10n/app_text.dart';

const _bg = Color(0xFFF2F6F3);
const _ink = Color(0xFF192F2B);
const _muted = Color(0xFF4C655C);
const _mint = Color(0xFF166451);
const _raised = Color(0xFFE4ECE7);
const _selected = Color(0xFFD1E8DD);
const _note = Color(0xFFF3EAE2);
const _line = Color(0xFFC5D3CA);
const _assets = 'assets/images/onboarding-';

const _intentions = [
  (
    'Prosperidad y dinero',
    'Dar un paso hacia lo que quiero',
    Icons.auto_awesome_outlined,
  ),
  (
    'Observar mis pensamientos',
    'Notar un pensamiento y dirigir mi atención',
    Icons.psychology_outlined,
  ),
  ('Recuperar enfoque', 'Atender una cosa cada vez', Icons.center_focus_strong),
  (
    'Dormir mejor',
    'Preparar cuerpo y mente para dormir',
    Icons.nights_stay_outlined,
  ),
  (
    'Fortalecer confianza',
    'Ensayar lo que quiero atreverme a hacer',
    Icons.favorite_border,
  ),
  (
    'Registrar sueños y emociones',
    'Observar sueños, emociones y patrones',
    Icons.edit_note,
  ),
];
const _moments = [
  'Al despertar',
  'Antes de trabajar',
  'En una pausa',
  'Antes de dormir',
];

class PersonalizationScreen extends StatefulWidget {
  const PersonalizationScreen({
    super.key,
    required this.preferences,
    this.fromWelcome = false,
  });
  final Preferences preferences;
  final bool fromWelcome;

  @override
  State<PersonalizationScreen> createState() => _PersonalizationScreenState();
}

class _PersonalizationScreenState extends State<PersonalizationScreen> {
  int _step = 0;
  late String? _intention = switch (widget.preferences.intention) {
    'Preparar el descanso' => 'Dormir mejor',
    'Pensar con más calma' => 'Observar mis pensamientos',
    final value => value,
  };
  late int _minutes = widget.preferences.minutes;
  late String? _moment = widget.preferences.moment == 'Al pausar'
      ? 'En una pausa'
      : widget.preferences.moment;
  bool _saving = false;

  void _go(int step) => setState(() => _step = step);

  Future<void> _save() async {
    if (_saving || _intention == null || _moment == null) return;
    setState(() => _saving = true);
    try {
      await widget.preferences.personalize(_intention!, _minutes, _moment);
      if (mounted) _go(3);
    } catch (_) {
      if (mounted) _showSaveError(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _open(String route) {
    if (route == '/explore' || route == '/diary') {
      openMain(context, route);
    } else {
      Navigator.of(context).pushNamed(route);
    }
  }

  void _begin() {
    final id = switch (_intention) {
      'Dormir mejor' => 'cMJEo',
      'Recuperar enfoque' => 'U4HwJ',
      'Fortalecer confianza' => 'O9NWx',
      'Observar mis pensamientos' => 'rwVgo',
      _ => null,
    };
    if (id == null) {
      _open(
        _intention == 'Prosperidad y dinero' ? '/welcome/petition' : '/diary',
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PracticeDetail(
          practice: practiceById(id),
          preferences: widget.preferences,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _step == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _step > 0 && !_saving) _go(_step - 1);
    },
    child: _OnboardingPage(
      key: ValueKey(_step),
      onExit: widget.fromWelcome && !_saving
          ? () => enterApp(context, widget.preferences)
          : null,
      image: switch (_step) {
        0 => 'threshold',
        3 => 'moon',
        _ => null,
      },
      imageHeight: _step == 0 ? 440 : 430,
      label: switch (_step) {
        0 => 'OPCIONAL',
        1 => '1 DE 2',
        2 => '2 DE 2',
        _ => null,
      },
      progress: switch (_step) {
        1 => .5,
        2 => 1,
        _ => null,
      },
      onBack: _saving
          ? null
          : () {
              if (_step > 0) {
                _go(_step - 1);
              } else if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacementNamed(
                  context,
                  widget.fromWelcome ? '/welcome/5' : '/plan',
                );
              }
            },
      button: switch (_step) {
        0 => _Action('Personalizar en dos pasos', () => _go(1)),
        1 => _Action('Continuar', _intention == null ? null : () => _go(2)),
        2 => _Action(
          'Ver mi primera práctica',
          _saving || _moment == null ? null : _save,
        ),
        _ => _Action('Comenzar esta práctica', _begin),
      },
      link: switch (_step) {
        0 => _Link('Explorar sin personalizar', () => _open('/explore')),
        3 => _Link('Cambiar mi intención', () => _go(1)),
        _ => null,
      },
      children: switch (_step) {
        0 => _intro(context),
        1 => _chooseIntention(context),
        2 => _rhythm(context),
        _ => _recommendation(context),
      },
    ),
  );

  List<Widget> _intro(BuildContext context) => [
    _title(context, 'Elige qué quieres\npracticar.', 32),
    const SizedBox(height: 13),
    _text(
      context,
      'Puedes personalizar las sugerencias o explorar directamente.',
      17,
      height: 1.45,
    ),
    const SizedBox(height: 8),
    Builder(
      builder: (context) {
        final stack =
            MediaQuery.sizeOf(context).width < 388 ||
            MediaQuery.textScalerOf(context).scale(17) > 21;
        final meditation = _Tile(
          'Meditaciones',
          description: 'Atiende al cuerpo o a tu respiración.',
          icon: Icons.self_improvement,
          minHeight: 114,
          color: const Color(0xFFE5EDF3),
          onTap: () => _open('/meditations'),
          vertical: true,
          titleSize: 17,
        );
        final guided = _Tile(
          'Prácticas guiadas',
          description: 'Explora intenciones, rituales y peticiones.',
          icon: Icons.auto_awesome_outlined,
          minHeight: 114,
          color: const Color(0xFFE8EFE0),
          onTap: () => _open('/explore'),
          vertical: true,
          titleSize: 17,
        );
        return stack
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [meditation, const SizedBox(height: 10), guided],
              )
            : Row(
                children: [
                  Expanded(child: meditation),
                  const SizedBox(width: 10),
                  Expanded(child: guided),
                ],
              );
      },
    ),
    const SizedBox(height: 5),
    SizedBox(
      height: 44,
      child: Center(child: _text(context, 'Puedes cambiarlo después.', 14)),
    ),
  ];

  List<Widget> _chooseIntention(BuildContext context) => [
    _title(context, '¿Qué quieres practicar?', 30),
    const SizedBox(height: 19),
    _text(context, 'Elige una intención. Puedes cambiarla después.', 17),
    const SizedBox(height: 10),
    for (final (label, description, icon) in _intentions) ...[
      _Tile(
        label,
        description: description,
        icon: icon,
        minHeight: 66,
        selected: _intention == label,
        onTap: () => setState(() => _intention = label),
      ),
      if (label != _intentions.last.$1) const SizedBox(height: 8),
    ],
  ];

  List<Widget> _rhythm(BuildContext context) => [
    _title(context, '¿Cuánto tiempo tienes?', 30),
    const SizedBox(height: 12),
    _text(context, 'Elige cuánto y cuándo prefieres practicar.', 17),
    const SizedBox(height: 24),
    _text(context, 'DURACIÓN', 12, weight: FontWeight.w700),
    const SizedBox(height: 12),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (minutes, hint) in const [
          (3, 'Una pausa\nbreve'),
          (8, 'Una sesión\nguiada'),
          (15, 'Más tiempo\npara mí'),
        ]) ...[
          if (minutes != 3) const SizedBox(width: 8),
          Expanded(
            child: _Selectable(
              selected: _minutes == minutes,
              onTap: () => setState(() => _minutes = minutes),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 4,
                ),
                child: Column(
                  children: [
                    _title(context, '$minutes', 28),
                    _text(context, 'MIN', 12, weight: FontWeight.w700),
                    const SizedBox(height: 4),
                    _text(
                      context,
                      hint,
                      12,
                      align: TextAlign.center,
                      height: 1.25,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    ),
    const SizedBox(height: 24),
    _text(context, 'CUÁNDO TE ENCAJA MEJOR', 12, weight: FontWeight.w700),
    const SizedBox(height: 12),
    for (final time in _moments) ...[
      _Tile(
        time,
        minHeight: 44,
        titleSize: 16,
        weight: FontWeight.w500,
        selected: _moment == time,
        onTap: () => setState(() => _moment = time),
      ),
      if (time != _moments.last) const SizedBox(height: 6),
    ],
    const SizedBox(height: 24),
    const _Tile(
      'Recordatorios opcionales',
      description: 'Puedes activarlos después.',
      icon: Icons.notifications_none,
      color: _note,
      minHeight: 64,
      titleSize: 13,
    ),
  ];

  List<Widget> _recommendation(BuildContext context) {
    final (title, copy) = switch (_intention) {
      'Dormir mejor' => (
        'Pendientes de mañana',
        'Deja por escrito un pendiente de mañana.',
      ),
      'Recuperar enfoque' => (
        'Concéntrate en una sola cosa',
        'Elige una sola cosa a la que prestar atención.',
      ),
      'Fortalecer confianza' => (
        'Háblate con más cariño',
        'Ensaya una forma más amable de hablarte.',
      ),
      'Prosperidad y dinero' => (
        'Una petición al universo',
        'Pon en palabras algo que deseas construir.',
      ),
      'Registrar sueños y emociones' => (
        'Escuchar mi mundo interior',
        'Anota algo que hayas soñado o sentido.',
      ),
      _ => ('Cuando piensas demasiado', 'Vuelve a la respiración y al cuerpo.'),
    };
    return [
      _title(context, 'Tu primera práctica', 30),
      const SizedBox(height: 15),
      _text(context, copy, 17),
      const SizedBox(height: 22),
      _Selectable(
        color: _selected,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFC7DFD6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: _text(
                    context,
                    'HOY',
                    12,
                    color: _ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              _title(context, title, 22),
              const SizedBox(height: 4),
              _text(context, 'Guía escrita · A tu ritmo', 12),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      _Tile(
        _intention ?? '',
        description: '$_minutes min disponibles · Sin recordatorio',
        icon: Icons.tune,
        minHeight: 54,
        titleSize: 16,
      ),
      if (_intention == 'Dormir mejor') ...[
        const SizedBox(height: 16),
        _Tile(
          'Anotar cómo descansaste',
          description: 'Opcional',
          icon: Icons.auto_awesome,
          color: _note,
          minHeight: 44,
          titleSize: 13,
          onTap: () => _open('/diary'),
        ),
      ],
    ];
  }
}

class PlanPreferencesScreen extends StatefulWidget {
  const PlanPreferencesScreen({
    super.key,
    required this.preferences,
    this.topics = false,
  });
  final Preferences preferences;
  final bool topics;

  @override
  State<PlanPreferencesScreen> createState() => _PlanPreferencesScreenState();
}

class _PlanPreferencesScreenState extends State<PlanPreferencesScreen> {
  late String? _energy = widget.preferences.energy;
  late final _topics = widget.preferences.topics.toSet();
  bool _saving = false;
  static const _levels = [
    ('Muy baja', 'Necesito empezar muy despacio', Icons.battery_0_bar),
    ('Baja', 'Me ayudan las pausas frecuentes', Icons.battery_2_bar),
    ('Variable', 'Mi energía cambia durante el día', Icons.waves),
    ('Estable', 'Puedo sostener un ritmo tranquilo', Icons.battery_4_bar),
    ('Alta', 'Prefiero una práctica con más actividad', Icons.bolt_outlined),
  ];
  static const _labels = [
    'Mi mente no para',
    'Tensión en el cuerpo',
    'Me cuesta enfocarme',
    'Repetir el mismo patrón',
    'Me cuesta dormir',
    'Sueños y emociones',
  ];

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      if (widget.topics) {
        await widget.preferences.saveTopics(_topics.toList());
      } else {
        await widget.preferences.saveEnergy(_energy!);
      }
      if (mounted) _back();
    } catch (_) {
      if (mounted) _showSaveError(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _back() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed('/plan');
    }
  }

  @override
  Widget build(BuildContext context) => _OnboardingPage(
    label: 'Opcional',
    onBack: _saving ? null : _back,
    insetImage: widget.topics ? 'topics' : 'energy',
    button: _Action(
      widget.topics ? 'Guardar mis temas' : 'Guardar mi preferencia',
      _saving || (!widget.topics && _energy == null) ? null : _save,
    ),
    optional: true,
    children: [
      _title(
        context,
        widget.topics ? '¿Qué temas\nte interesan?' : '¿Cómo está\ntu energía?',
        34,
      ),
      const SizedBox(height: 41),
      _text(
        context,
        widget.topics
            ? 'Elige hasta dos temas para tus sugerencias.'
            : 'Piensa en cómo te sentiste esta semana.',
        17,
        color: const Color(0xFF344E47),
      ),
      SizedBox(height: widget.topics ? 28 : 34),
      DecoratedBox(
        decoration: BoxDecoration(
          color: _line,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.topics)
                for (final (i, label) in _labels.indexed) ...[
                  if (i > 0) const SizedBox(height: 1),
                  _Tile(
                    label,
                    minHeight: 61,
                    titleSize: 17,
                    weight: FontWeight.w500,
                    square: true,
                    selected: _topics.contains(label),
                    onTap: _topics.length >= 2 && !_topics.contains(label)
                        ? null
                        : () => setState(() {
                            if (!_topics.remove(label)) _topics.add(label);
                          }),
                  ),
                ]
              else
                for (final (i, (label, description, icon))
                    in _levels.indexed) ...[
                  if (i > 0) const SizedBox(height: 1),
                  _Tile(
                    label,
                    description: description,
                    icon: icon,
                    minHeight: 74,
                    titleSize: 18,
                    descriptionSize: 14,
                    weight: FontWeight.w600,
                    square: true,
                    selected: _energy == label,
                    onTap: () => setState(() => _energy = label),
                  ),
                ],
            ],
          ),
        ),
      ),
      SizedBox(height: widget.topics ? 38 : 29),
      _text(
        context,
        widget.topics
            ? 'Puedes cambiar los temas después.'
            : 'Puedes cambiar esta preferencia después.',
        15,
      ),
    ],
  );
}

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key, required this.preferences});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferences,
    builder: (context, _) => _OnboardingPage(
      label: 'TU ESPACIO',
      onBack: () {
        final nav = Navigator.of(context);
        if (nav.canPop()) {
          nav.pop();
        } else {
          nav.pushReplacementNamed('/home');
        }
      },
      children: [
        _title(context, 'Mi plan', 34),
        const SizedBox(height: 16),
        _Tile(
          'Personalizar a mi ritmo',
          description:
              preferences.intention ?? 'Elige una intención y una duración',
          icon: Icons.tune,
          onTap: () => Navigator.pushNamed(context, '/personalize'),
        ),
        const SizedBox(height: 12),
        _Tile(
          'Energía',
          description: preferences.energy ?? 'Ajuste opcional',
          icon: Icons.bolt_outlined,
          onTap: () => Navigator.pushNamed(context, '/plan/energy'),
        ),
        const SizedBox(height: 12),
        _Tile(
          'Temas',
          description: preferences.topics.isEmpty
              ? 'Ajuste opcional'
              : preferences.topics.join(' · '),
          icon: Icons.interests_outlined,
          onTap: () => Navigator.pushNamed(context, '/plan/topics'),
        ),
      ],
    ),
  );
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    super.key,
    this.image,
    this.imageHeight = 0,
    this.insetImage,
    this.progress,
    this.label,
    this.button,
    this.link,
    this.optional = false,
    this.onExit,
    required this.onBack,
    required this.children,
  });
  final String? image, insetImage, label;
  final double imageHeight;
  final double? progress;
  final VoidCallback? onBack, onExit;
  final Widget? button, link;
  final bool optional;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final headerTop = safe.top > 56 ? safe.top + 8 : 64.0;
    final imageHeader = image != null;
    final exit = SizedBox(
      height: 44,
      child: TextButton(
        onPressed: onExit,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 2),
          backgroundColor: const Color(0xEBFFFFFF),
          foregroundColor: _mint,
        ),
        child: Text(context.t('Ir a Hoy')),
      ),
    );
    final mark = Container(
      width: imageHeader ? 68 : 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: imageHeader ? const Color(0xEBFFFFFF) : null,
        borderRadius: BorderRadius.circular(28),
      ),
      child: SvgPicture.asset(
        'assets/brand/welcome-mark.svg',
        width: 32,
        height: 32,
        semanticsLabel: 'Mantralia',
      ),
    );
    final back = IconButton(
      tooltip: 'Volver',
      onPressed: onBack,
      style: IconButton.styleFrom(
        backgroundColor: imageHeader ? const Color(0xEBFFFFFF) : _raised,
        foregroundColor: _mint,
        minimumSize: const Size.square(44),
      ),
      icon: const Icon(Icons.arrow_back, size: 20),
    );
    final header = SizedBox(
      height: 48,
      child: LayoutBuilder(
        builder: (context, row) {
          final width = (MediaQuery.textScalerOf(context).scale(15) * 5.2 + 20)
              .ceilToDouble();
          final compact =
              onExit != null && row.maxWidth < 48 + 8 + 120 + 16 + width;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                height: 48,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // The mark sits at the exact center of the bar; the
                    // controls float at the edges so their widths don't
                    // shift it.
                    Positioned.fill(child: Center(child: mark)),
                    Positioned(left: 0, child: back),
                    if (!compact)
                      Positioned(
                        right: 0,
                        child: SizedBox(width: width, child: exit),
                      ),
                  ],
                ),
              ),
              if (compact)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: SizedBox(width: width, child: exit),
                ),
            ],
          );
        },
      ),
    );
    final navigation = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _text(
              context,
              label!,
              optional ? 14 : 12,
              weight: optional ? FontWeight.w500 : FontWeight.w700,
            ),
          ),
      ],
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: imageHeader
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: LayoutBuilder(
                builder: (context, box) {
                  final height = (box.maxWidth * imageHeight / 430).clamp(
                    0.0,
                    imageHeight,
                  );
                  final footerInset = safe.bottom > 34 ? safe.bottom : 34.0;
                  final large = MediaQuery.textScalerOf(context).scale(17) > 21;
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (imageHeader)
                              SizedBox(
                                height: height,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    _photo(image!),
                                    const Align(
                                      alignment: Alignment.bottomCenter,
                                      child: SizedBox(
                                        height: 120,
                                        width: double.infinity,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topCenter,
                                              end: Alignment.bottomCenter,
                                              colors: [Color(0x00F2F6F3), _bg],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: headerTop,
                                      left: 24,
                                      right: 24,
                                      child: navigation,
                                    ),
                                  ],
                                ),
                              )
                            else
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  24,
                                  headerTop,
                                  24,
                                  0,
                                ),
                                child: navigation,
                              ),
                            if (progress != null) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  1,
                                  24,
                                  0,
                                ),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 4,
                                  color: _mint,
                                  backgroundColor: _raised,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              const SizedBox(height: 31),
                            ] else
                              SizedBox(height: imageHeader ? 24 : 27),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (insetImage != null) ...[
                                    if (large || box.maxWidth < 365)
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: _inset(insetImage!),
                                      )
                                    else
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(child: children.first),
                                          const SizedBox(width: 18),
                                          Transform.translate(
                                            offset: const Offset(0, -10),
                                            child: _inset(insetImage!),
                                          ),
                                        ],
                                      ),
                                  ],
                                  ...children.skip(
                                    insetImage != null &&
                                            !large &&
                                            box.maxWidth >= 365
                                        ? 1
                                        : 0,
                                  ),
                                ],
                              ),
                            ),
                            if (button != null) ...[
                              const SizedBox(height: 10),
                              const Spacer(),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  24,
                                  0,
                                  24,
                                  footerInset + (optional ? 6 : 0),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    button!,
                                    const SizedBox(height: 12),
                                    if (!optional)
                                      link ?? const SizedBox(height: 44),
                                  ],
                                ),
                              ),
                            ] else
                              const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _photo(String name) => Image.asset(
    '$_assets$name.webp',
    fit: BoxFit.cover,
    excludeFromSemantics: true,
  );
  Widget _inset(String name) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: SizedBox(width: 114, height: 109, child: _photo(name)),
  );
}

Widget _title(BuildContext context, String text, double size) => Semantics(
  header: true,
  child: _text(
    context,
    text,
    size,
    color: _ink,
    weight: FontWeight.w600,
    height: 1.16,
  ),
);

Text _text(
  BuildContext context,
  String text,
  double size, {
  Color color = _muted,
  FontWeight weight = FontWeight.w400,
  double height = 1.4,
  TextAlign? align,
}) => Text(
  context.t(text),
  textAlign: align,
  style: TextStyle(
    fontFamily: 'Manrope',
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color,
  ),
);

class _Action extends StatelessWidget {
  const _Action(this.label, this.onTap);
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xFF142C26),
      foregroundColor: Colors.white,
      disabledBackgroundColor: const Color(0xFFE4EAE5),
      disabledForegroundColor: const Color(0xFF58685E),
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
    ),
    child: Text(context.t(label), textAlign: TextAlign.center),
  );
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
    child: _text(context, label, 13, color: _mint, align: TextAlign.center),
  );
}

class _Selectable extends StatelessWidget {
  const _Selectable({
    required this.child,
    this.selected,
    this.onTap,
    this.color = Colors.white,
    this.square = false,
  });
  final Widget child;
  final bool? selected;
  final VoidCallback? onTap;
  final Color color;
  final bool square;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: onTap != null ? true : null,
    child: Material(
      color: selected == true ? _selected : color,
      borderRadius: square ? BorderRadius.zero : BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile(
    this.title, {
    this.description,
    this.icon,
    this.minHeight = 56,
    this.color = Colors.white,
    this.selected,
    this.onTap,
    this.vertical = false,
    this.square = false,
    this.titleSize = 15,
    this.descriptionSize = 13,
    this.weight = FontWeight.w700,
  });
  final String title;
  final String? description;
  final IconData? icon;
  final double minHeight, titleSize, descriptionSize;
  final Color color;
  final bool? selected;
  final bool vertical, square;
  final VoidCallback? onTap;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _text(
          context,
          title,
          titleSize,
          color: _ink,
          weight: weight,
          height: 1.2,
        ),
        if (description != null) ...[
          const SizedBox(height: 3),
          _text(context, description!, descriptionSize, height: 1.3),
        ],
      ],
    );
    final symbol = icon == null ? null : Icon(icon, color: _mint, size: 22);
    return _Selectable(
      selected: selected,
      onTap: onTap,
      color: color,
      square: square,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: vertical ? 10 : 6,
          ),
          child: vertical
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [?symbol, const SizedBox(height: 4), copy],
                )
              : Row(
                  children: [
                    if (symbol != null) ...[
                      SizedBox(width: 32, child: symbol),
                      const SizedBox(width: 12),
                    ],
                    Expanded(child: copy),
                    if (selected != null) ...[
                      const SizedBox(width: 8),
                      Icon(
                        selected!
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 19,
                        color: selected! ? _mint : _muted,
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

void _showSaveError(BuildContext context) => ScaffoldMessenger.of(context)
    .showSnackBar(
      SnackBar(
        content: Text(
          context.t('No pudimos guardar tus preferencias. Inténtalo de nuevo.'),
        ),
      ),
    );
