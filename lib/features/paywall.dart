import 'package:flutter/material.dart';

import '../core/design.dart';
import '../core/preferences.dart';

const _pwBg = Color(0xFF101819);
const _pwText = Color(0xFFFBFAF6);
const _pwBody = Color(0xFFC6D4D3);
const _pwGold = Color(0xFFEBC187);
const _pwMint = Color(0xFFC3E8C7);

void _showPurchaseUnavailable(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Las compras no están disponibles en esta versión.'),
    ),
  );
}

/// Marco común de los paywalls: fondo sólido y columna de app centrada.
class _PwFrame extends StatelessWidget {
  const _PwFrame({required this.background, required this.child});
  final Color background;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: background,
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ClipRect(
            child: SizedBox(width: double.infinity, child: child),
          ),
        ),
      ),
    ),
  );
}

/// Firma de cabecera premium: símbolo + «Mantralia» (NkSnC).
class _PremiumLockup extends StatelessWidget {
  const _PremiumLockup();
  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Mark(size: 30, light: true),
      SizedBox(width: 8),
      Flexible(
        child: Text(
          'Mantralia',
          style: TextStyle(
            color: Color(0xFFF7F5F2),
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.85,
            height: 1.2,
          ),
        ),
      ),
    ],
  );
}

/// Botón circular de cabecera (cerrar / volver).
class _PwRoundButton extends StatelessWidget {
  const _PwRoundButton({required this.icon, required this.label, this.onTap});
  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap ?? () => Navigator.maybePop(context),
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xE6121B22),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0x80F7ECD4)),
        ),
        child: Glyph(icon, color: const Color(0xFFFFF9EF), size: 18),
      ),
    ),
  );
}

/// CTA dorado de los paywalls (gradiente #F5D7A6 → #EBC187).
class _GoldAction extends StatelessWidget {
  const _GoldAction({required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final String? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: onPressed,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0x7AFFFFFF)),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF5D7A6), Color(0xFFEBC187)],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF101819),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Glyph(icon!, color: const Color(0xFF101819), size: 18),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Portada recortada a 315 px con degradado hacia el fondo (Portada surreal · Plan).
class _OfferHero extends StatelessWidget {
  const _OfferHero({
    required this.image,
    required this.bottom,
    required this.child,
  });
  final String image;
  final Color bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: Image.asset('assets/m3/$image.jpg', fit: BoxFit.cover),
      ),
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xCF071518),
                const Color(0x70071518),
                const Color(0x00071518),
                bottom.withValues(alpha: 0.19),
                bottom.withValues(alpha: 0.93),
                bottom,
              ],
              stops: const [0, 0.24, 0.48, 0.66, 0.89, 1],
            ),
          ),
        ),
      ),
      child,
    ],
  );
}

// ---------------------------------------------------------------------------
// Oferta · o4Fqeo (Anual A) / esYkT / LpCNO (Mensual) / sFOKH (Pago único) / z6CvnN (Anual B)

class PaywallOfferScreen extends StatefulWidget {
  const PaywallOfferScreen({
    super.key,
    required this.preferences,
    this.initialPlan = 'anual',
    this.variantB = false,
    this.showOneTime = false,
    this.hero = 'entry_offer',
    this.firstRun = false,
  });
  final Preferences preferences;
  final String initialPlan;
  final bool variantB;
  final bool showOneTime;
  final String hero;
  final bool firstRun;

  @override
  State<PaywallOfferScreen> createState() => _PaywallOfferScreenState();
}

class _PaywallOfferScreenState extends State<PaywallOfferScreen> {
  late String subscriptionPlan = widget.initialPlan == 'unico'
      ? 'anual'
      : widget.initialPlan;
  String get plan => showOneTime ? 'unico' : subscriptionPlan;
  late bool showOneTime = widget.showOneTime || widget.initialPlan == 'unico';

  String get annualPrice => widget.variantB ? '\$39.99 USD' : '\$49.99 USD';
  String get annualPer => widget.variantB
      ? '≈ \$3.33 USD al mes'
      : '≈ \$4.17 USD al mes';
  String get annualBadge => widget.variantB ? 'AHORRA 67 %' : 'AHORRA 58 %';

  String get ctaLabel => switch (plan) {
    'mensual' => 'Consultar compra mensual',
    'unico' => 'Consultar pago único',
    _ => 'Ver detalle del plan anual',
  };

  String get calmLine => switch (plan) {
    'mensual' => 'Hoy pagas \$9.99 USD. Se renueva cada mes.',
    'unico' => 'Hoy pagas \$129.99 USD. Un solo pago, sin renovación automática.',
    _ => 'Hoy pagas $annualPrice por el año completo.',
  };

  String get legal => switch (plan) {
    'mensual' =>
      'Cancela cuando quieras en Ajustes.\nTérminos   ·   Privacidad',
    'unico' => 'Acceso permanente con esta cuenta.\nTérminos   ·   Privacidad',
    _ =>
      'Renovación automática. Cancela en Ajustes.\nTérminos   ·   Privacidad',
  };

  String get firstStep => switch (plan) {
    'mensual' => 'Un mes para descubrir tu ritmo.',
    'unico' => '',
    _ => 'Un año de meditaciones y respiración guiada.',
  };

  String get annualArt =>
      const {'entry_offer', 'entry_monthly'}.contains(widget.hero)
      ? '${widget.hero}_monthly'
      : '${widget.hero}_annual';
  String get monthlyArt =>
      const {'entry_offer', 'entry_monthly'}.contains(widget.hero)
      ? '${widget.hero}_annual'
      : '${widget.hero}_monthly';

  Future<void> continueFree() async {
    try {
      final preferences = widget.preferences;
      if (preferences.journey['first_practice_start'] == null) {
        await preferences.saveJourney({
          'first_practice_start': DateUtils.dateOnly(DateTime.now())
              .toIso8601String(),
        });
      }
      await preferences.finishOnboarding();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/first-practice',
          (_) => false,
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No pudimos guardar tu recorrido. Inténtalo de nuevo.',
            ),
          ),
        );
      }
    }
  }

  void buy() {
    if (plan == 'anual') {
      Navigator.pushNamed(
        context,
        widget.variantB ? '/paywall/anual-b/detalle' : '/paywall/anual',
      );
    } else {
      _showPurchaseUnavailable(context);
    }
  }

  @override
  Widget build(BuildContext context) => _PwFrame(
    background: _pwBg,
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OfferHero(
            image: widget.hero,
            bottom: _pwBg,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: _pwText,
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                          ),
                          onPressed: () => ScaffoldMessenger.of(context)
                              .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'El servicio de compras no está disponible en esta compilación.',
                                  ),
                                ),
                              ),
                          child: const Text('Restaurar'),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(child: Center(child: _PremiumLockup())),
                        const SizedBox(width: 8),
                        _PwRoundButton(
                          icon: 'close',
                          label: 'Cerrar',
                          onTap: () => Navigator.maybePop(context),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: (MediaQuery.sizeOf(context).height * .065).clamp(
                        28,
                        75,
                      ),
                    ),
                    const Text(
                      'MANTRALIA PREMIUM',
                      style: TextStyle(
                        color: _pwGold,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Tres minutos para ti antes del café.',
                      style: TextStyle(
                        color: _pwText,
                        fontSize: 27,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showOneTime) ...[
                  _PlanCard(
                    title: 'Para siempre',
                    detail: 'Un solo pago',
                    price: '\$129.99 USD',
                    period: 'único',
                    image: 'entry_once',
                    selected: true,
                  ),
                  TextButton(
                    onPressed: () => setState(() => showOneTime = false),
                    child: const Text('Ver planes de suscripción'),
                  ),
                ] else ...[
                  _PlanCard(
                    title: 'Anual',
                    detail: annualPer,
                    price: annualPrice,
                    period: '/ año',
                    image: annualArt,
                    selected: plan == 'anual',
                    badge: annualBadge,
                    onTap: () => setState(() => subscriptionPlan = 'anual'),
                  ),
                  const SizedBox(height: 8),
                  _PlanCard(
                    title: 'Mensual',
                    detail: 'Sin compromiso anual',
                    price: '\$9.99 USD',
                    period: '/ mes',
                    image: monthlyArt,
                    selected: plan == 'mensual',
                    onTap: () => setState(() => subscriptionPlan = 'mensual'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => showOneTime = true),
                    child: const Text('Ver pago único'),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Glyph('event', color: _pwMint, size: 17),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        calmLine,
                        style: const TextStyle(
                          color: _pwText,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _GoldAction(
                  label: ctaLabel,
                  icon: 'arrow_forward',
                  onPressed: buy,
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    PaywallBenefits(
                      items: [
                        'Prácticas de bienestar',
                        'Respiración guiada',
                        if (firstStep.isNotEmpty) firstStep,
                      ],
                    ),
                    if (widget.firstRun) ...[
                      TextButton(
                        onPressed: continueFree,
                        child: const Text('Ahora no'),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/register'),
                        child: const Text('Crear cuenta'),
                      ),
                    ],
                  ],
                ),
                Text(
                  legal,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _pwBody,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class PaywallBenefits extends StatelessWidget {
  const PaywallBenefits({super.key, required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Qué incluye el plan'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [for (final item in items) Text(item)],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    ),
    child: const Text('Qué incluye'),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.detail,
    required this.price,
    required this.period,
    required this.image,
    required this.selected,
    this.onTap,
    this.badge,
  });
  final String title;
  final String detail;
  final String price;
  final String period;
  final String image;
  final bool selected;
  final VoidCallback? onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? _pwMint : _pwBody;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: '$title, $price $period, $detail',
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 78),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? const Color(0xFFADDCB8)
                  : const Color(0xFF394949),
              width: selected ? 1.6 : 1,
            ),
            color: selected ? null : _pwSurfaceFor(title),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF263F37), Color(0xFF183437)],
                  )
                : null,
          ),
          child: Row(
            children: [
              if (MediaQuery.sizeOf(context).width >= 360 &&
                  MediaQuery.textScalerOf(context).scale(14) < 21)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/m3/$image.jpg',
                    width: 45,
                    height: 45,
                    fit: BoxFit.cover,
                  ),
                ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (badge != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _pwGold,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              badge!,
                              style: const TextStyle(
                                color: _pwBg,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Text(
                      title,
                      style: const TextStyle(
                        color: _pwText,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      detail,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.tight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      price,
                      style: const TextStyle(
                        color: _pwText,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      period,
                      style: TextStyle(
                        color: foreground,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? _pwMint : Colors.transparent,
                  border: Border.all(
                    color: selected ? _pwMint : const Color(0xFF96ACA7),
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? const Glyph('check', size: 13, color: Color(0xFF112E23))
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _pwSurfaceFor(String title) =>
      title == 'Para siempre' ? const Color(0xFF222225) : M3.surface;
}

// ---------------------------------------------------------------------------
// Tu plan anual · Encl0 (A) / lI4Vn (B)

class PaywallAnnualDetailScreen extends StatelessWidget {
  const PaywallAnnualDetailScreen({
    super.key,
    required this.preferences,
    this.variantB = false,
  });
  final Preferences preferences;
  final bool variantB;

  String get price => variantB ? '\$39.99 USD' : '\$49.99 USD';
  String get hero => variantB ? 'entry_detail_b' : 'entry_detail';
  String get note => variantB
      ? 'Como un café de \$3.33 USD al mes.\nRenovación automática: \$39.99 USD al año.'
      : 'Equivale a \$4.17 USD al mes.\nRenovación automática: \$49.99 USD al año.';

  @override
  Widget build(BuildContext context) => _PwFrame(
    background: _pwBg,
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OfferHero(
            image: hero,
            bottom: _pwBg,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _PwRoundButton(icon: 'arrow_back', label: 'Volver'),
                      const SizedBox(width: 12),
                      const Expanded(child: _PremiumLockup()),
                    ],
                  ),
                  SizedBox(
                    height: (MediaQuery.sizeOf(context).height * .08).clamp(
                      32,
                      80,
                    ),
                  ),
                  const Text(
                    'MANTRALIA PREMIUM · PLAN ANUAL',
                    style: TextStyle(
                      color: _pwGold,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tu año en Mantralia',
                    style: TextStyle(
                      color: _pwText,
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: M3.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFF394949)),
                  ),
                  child: Column(
                    children: [
                      _TimelineRow(
                        icon: 'lock_open',
                        title: 'Hoy pagas $price',
                        detail: 'Acceso completo durante un año.',
                      ),
                      const Divider(
                        color: Color(0xFF394949),
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                      _TimelineRow(
                        icon: 'notifications_active',
                        title: 'Renovación automática',
                        detail: 'Cada año se cobrarán $price.',
                      ),
                      const Divider(
                        color: Color(0xFF394949),
                        height: 1,
                        indent: 16,
                        endIndent: 16,
                      ),
                      const _TimelineRow(
                        icon: 'star',
                        title: 'Tú decides si renuevas',
                        detail: 'Cancela la renovación desde Ajustes.',
                      ),
                    ],
                  ),
                ),
                if (MediaQuery.sizeOf(context).height >= 1000) ...[
                  const SizedBox(height: 18),
                  const Text(
                    'ELIGE TU PRIMERA PRÁCTICA',
                    style: TextStyle(
                      color: _pwMint,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _UnlockTile(
                          title: 'Meditaciones guiadas',
                          meta: 'Prácticas breves',
                          image: variantB
                              ? 'entry_detail_b_1'
                              : 'entry_detail_1',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _UnlockTile(
                          title: 'Método Silva',
                          meta: 'Programa de 10 pasos',
                          image: variantB
                              ? 'entry_detail_b_2'
                              : 'entry_detail_2',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _UnlockTile(
                          title: 'Biblioteca sonora',
                          meta: '432 · 528 Hz',
                          image: variantB
                              ? 'entry_detail_b_3'
                              : 'entry_detail_3',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _UnlockTile(
                          title: 'Tu plan personal',
                          meta: 'Se adapta a ti',
                          image: variantB
                              ? 'entry_detail_b_4'
                              : 'entry_detail_4',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                ] else
                  const PaywallBenefits(
                    items: [
                      'Meditaciones y respiración guiada',
                      'Método Silva · 10 sesiones',
                      'Biblioteca sonora · 432 y 528 Hz',
                      'Plan de práctica personal',
                    ],
                  ),
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _pwText,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                _GoldAction(
                  label: 'Consultar compra anual',
                  onPressed: () => _showPurchaseUnavailable(context),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Gestiona tu suscripción en Ajustes.\nTérminos   ·   Privacidad',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _pwBody,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.icon,
    required this.title,
    required this.detail,
  });
  final String icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF29453D),
            shape: BoxShape.circle,
          ),
          child: Glyph(icon, color: _pwMint, size: 21),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: _pwText,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: const TextStyle(
                  color: _pwBody,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _UnlockTile extends StatelessWidget {
  const _UnlockTile({
    required this.title,
    required this.meta,
    required this.image,
  });
  final String title;
  final String meta;
  final String image;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 80),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      image: DecorationImage(
        image: AssetImage('assets/m3/$image.jpg'),
        fit: BoxFit.cover,
      ),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00080D09), Color(0x99080D09), Color(0xFA080D09)],
          stops: [0, 0.5, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: _pwText,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              meta,
              style: const TextStyle(
                color: _pwText,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Oferta de regreso · V14pNj

class PaywallReturnScreen extends StatelessWidget {
  const PaywallReturnScreen({super.key, required this.preferences});
  final Preferences preferences;

  @override
  Widget build(BuildContext context) => _PwFrame(
    background: const Color(0xFF211A15),
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: (MediaQuery.sizeOf(context).height * .13).clamp(80, 132),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset('assets/m3/entry_return.jpg', fit: BoxFit.cover),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xCF071518),
                        Color(0x70071518),
                        Color(0x00071518),
                        Color(0x30211A15),
                        Color(0xEE211A15),
                        Color(0xFF211A15),
                      ],
                      stops: [0, 0.24, 0.48, 0.66, 0.89, 1],
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Center(child: _PremiumLockup()),
                          Align(
                            alignment: Alignment.centerRight,
                            child: _PwRoundButton(
                              icon: 'close',
                              label: 'Cerrar',
                              onTap: () => Navigator.maybePop(context),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD29A),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'OFERTA DE REGRESO',
                      style: TextStyle(
                        color: Color(0xFF462506),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Retoma tu ritual.\nAhorra un 40%.',
                  style: TextStyle(
                    color: _pwText,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Vuelve a tu ritmo con una pausa de tres minutos.',
                  style: TextStyle(
                    color: Color(0xFFEADCCD),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFEDBD84),
                      width: 1.6,
                    ),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF3A2A1C), Color(0xFF2B1E14)],
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/m3/entry_return_plan.jpg',
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Plan anual · Primer año',
                              style: TextStyle(
                                color: _pwText,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.end,
                              children: [
                                Text(
                                  'Antes \$49.99 USD',
                                  style: TextStyle(
                                    color: Color(0xFFFFD49B),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                Text(
                                  '\$29.99 USD',
                                  style: TextStyle(
                                    color: _pwText,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Ahorras \$20 USD el primer año',
                              style: TextStyle(
                                color: Color(0xFFFFD49B),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Hoy pagas \$29.99 USD. Se renueva por \$49.99 USD al año hasta que canceles en Ajustes.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFEADCCD),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                _GoldAction(
                  label: 'Consultar oferta',
                  onPressed: () => _showPurchaseUnavailable(context),
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.maybePop(context),
                    child: const Text(
                      'Ahora no',
                      style: TextStyle(
                        color: Color(0xFFFFD49B),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Restaurar compras    ·    Términos    ·    Privacidad',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFEADCCD),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
