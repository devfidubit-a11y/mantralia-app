import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../app.dart';
import '../core/auth_service.dart';
import '../core/preferences.dart';
import '../l10n/app_text.dart';

enum AuthMode { login, register, recover }

const _bg = Color(0xFFF2F6F3);
const _ink = Color(0xFF192F2B);
const _muted = Color(0xFF4C655C);
const _link = Color(0xFF166451);
const _raised = Color(0xFFE4ECE7);

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.mode,
    required this.preferences,
    required this.service,
    this.initialEmail = '',
    this.initialPassword = '',
    this.pending,
  });
  final AuthMode mode;
  final Preferences preferences;
  final AuthService service;
  final String initialEmail, initialPassword;
  final AuthResult? pending;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  late final _password = TextEditingController(text: widget.initialPassword);
  bool _obscure = true, _busy = false;
  String? _message;
  bool get _register => widget.mode == AuthMode.register;
  bool get _recover => widget.mode == AuthMode.recover;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _back() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed(_recover ? '/login' : '/welcome/1');
    }
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _message = null;
    });
    final address = _email.text.trim();
    try {
      if (_recover) {
        await widget.service.recover(address);
        if (mounted) {
          setState(
            () => _message = 'Si hay una cuenta con este correo, recibirás un enlace para cambiar tu contraseña. Revisa también el correo no deseado.',
          );
        }
        return;
      }
      final result = _register
          ? await widget.service.register(
              address,
              _password.text,
              ticket: widget.pending?.pendingTicket,
            )
          : await widget.service.signIn(address, _password.text);
      if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
      if (result.pendingTicket == null) {
        await enterApp(context, widget.preferences);
      } else if (widget.pending != null) {
        Navigator.of(context).pop(result);
      } else {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => _VerificationScreen(
              pending: result,
              service: widget.service,
              preferences: widget.preferences,
              initialPassword: _register ? _password.text : '',
            ),
          ),
        );
      }
    } on AuthFailure catch (error) {
      if (!mounted) return;
      setState(
        () => _message = switch (error.status) {
          0 =>
            _recover
                ? 'La recuperación no está disponible. No se ha enviado ningún correo.'
                : 'El acceso con cuenta no está disponible. Puedes explorar sin cuenta.',
          401 when !_recover => 'No pudimos iniciar sesión con esos datos. Revísalos o recupera tu acceso.',
          429 =>
            'Demasiados intentos. Espera un momento y vuelve a intentarlo.',
          _ => 'No pudimos completar la solicitud. Inténtalo de nuevo.',
        },
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: _AuthFrame(
      headerTop: 64,
      onBack: _busy ? null : _back,
      footer: _recover ? _guest() : null,
      child: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: _recover ? 136 : 48),
              _heading(
                context,
                _recover
                    ? 'Recupera tu acceso'
                    : _register
                    ? 'Crea tu cuenta'
                    : 'Inicia sesión',
                _recover ? 32 : 30,
              ),
              SizedBox(height: _recover ? 14 : 13),
              _copy(
                context,
                _recover
                    ? 'Recibe un enlace para crear otra contraseña.'
                    : _register
                    ? 'Guarda tus prácticas, notas y favoritos.'
                    : 'Tus prácticas, notas y favoritos.',
                size: 17,
              ),
              if (!_recover) ...[
                const SizedBox(height: 32),
                _provider('Apple', 'apple', Colors.black, Colors.white),
                const SizedBox(height: 12),
                _provider('Google', 'google', _raised, _ink),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(child: Divider(color: Colors.white)),
                    const SizedBox(width: 14),
                    Flexible(
                      flex: 3,
                      child: _copy(
                        context,
                        'o con tu correo',
                        size: 13,
                        color: _muted,
                        align: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(child: Divider(color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 22),
              ] else
                const SizedBox(height: 36),
              _copy(
                context,
                'Correo electrónico',
                weight: FontWeight.w600,
                color: _ink,
              ),
              const SizedBox(height: 7),
              TextFormField(
                controller: _email,
                enabled: !_busy,
                autofocus: widget.pending != null,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                textInputAction: _recover
                    ? TextInputAction.done
                    : TextInputAction.next,
                decoration: _field(
                  'nombre@correo.com',
                  Icons.mail_outline,
                  minHeight: _recover ? 60 : 56,
                ),
                validator: (value) =>
                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(value?.trim() ?? '')
                    ? null
                    : 'Introduce un correo válido.',
                onFieldSubmitted: _recover ? (_) => _submit() : null,
              ),
              if (!_recover) ...[
                const SizedBox(height: 16),
                _copy(
                  context,
                  'Contraseña',
                  weight: FontWeight.w600,
                  color: _ink,
                ),
                const SizedBox(height: 7),
                TextFormField(
                  controller: _password,
                  enabled: !_busy,
                  obscureText: _obscure,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: [
                    _register
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  textInputAction: TextInputAction.done,
                  decoration:
                      _field(
                        _register
                            ? 'Crea una contraseña'
                            : 'Introduce tu contraseña',
                        Icons.lock_outline,
                      ).copyWith(
                        suffixIcon: IconButton(
                          tooltip: _obscure
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                            color: _muted,
                          ),
                        ),
                      ),
                  validator: (value) => (value ?? '').isEmpty
                      ? 'Introduce tu contraseña.'
                      : _register && value!.length < 8
                      ? 'Usa al menos 8 caracteres.'
                      : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 12),
                if (_register)
                  Center(
                    child: _copy(
                      context,
                      'Al continuar aceptas los términos de uso\ny la política de privacidad.',
                      size: 13,
                      color: _muted,
                      align: TextAlign.center,
                    ),
                  )
                else
                  Align(
                    alignment: Alignment.centerRight,
                    child: _actionLink(
                      '¿Olvidaste tu contraseña?',
                      _busy
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AuthScreen(
                                  mode: AuthMode.recover,
                                  preferences: widget.preferences,
                                  service: widget.service,
                                  initialEmail: _email.text.trim(),
                                ),
                              ),
                            ),
                    ),
                  ),
                const SizedBox(height: 30),
                _guest(),
              ] else
                const SizedBox(height: 28),
              if (_message != null) ...[
                const SizedBox(height: 8),
                _status(context, _message!),
              ],
              if (!_recover) const SizedBox(height: 24),
              _primary(
                _busy
                    ? 'Un momento…'
                    : _recover
                    ? 'Enviar enlace'
                    : widget.pending != null
                    ? 'Actualizar correo'
                    : _register
                    ? 'Crear mi cuenta'
                    : 'Iniciar sesión',
                _busy ? null : _submit,
                arrow: widget.mode != AuthMode.login,
              ),
              const SizedBox(height: 12),
              if (widget.pending == null)
                _actionLink(
                  _recover
                      ? 'Volver a iniciar sesión'
                      : _register
                      ? '¿Ya tienes cuenta? Iniciar sesión'
                      : '¿No tienes cuenta? Crear cuenta',
                  _busy
                      ? null
                      : () {
                          final nav = Navigator.of(context);
                          if (_recover && nav.canPop()) {
                            nav.pop();
                          } else {
                            nav.pushReplacementNamed(
                              _register || _recover ? '/login' : '/register',
                            );
                          }
                        },
                ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _guest() => _actionLink(
    'Explorar sin cuenta',
    _busy
        ? null
        : () {
            widget.service.clearSession();
            enterApp(context, widget.preferences);
          },
    color: _recover
        ? _muted
        : _register
        ? _link
        : _ink,
  );

  Widget _provider(String label, String asset, Color background, Color text) =>
      OutlinedButton(
        onPressed: _busy
            ? null
            : () => setState(
                () => _message = 'El acceso con $label aún no está disponible.',
              ),
        style: OutlinedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: text,
          minimumSize: const Size(44, 56),
          side: BorderSide.none,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          children: [
            Image.asset(
              'assets/brand/auth-$asset.png',
              width: 22,
              height: 22,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _copy(
                context,
                'Continuar con $label',
                size: 16,
                color: text,
                align: TextAlign.center,
                weight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 32),
          ],
        ),
      );
}

class _VerificationScreen extends StatefulWidget {
  const _VerificationScreen({
    required this.pending,
    required this.service,
    required this.preferences,
    this.initialPassword = '',
  });
  final AuthResult pending;
  final AuthService service;
  final Preferences preferences;
  final String initialPassword;

  @override
  State<_VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<_VerificationScreen>
    with WidgetsBindingObserver {
  late AuthResult _pending = widget.pending;
  Timer? _ticker;
  DateTime? _until;
  bool _busy = false;
  String? _message;
  int get _remaining =>
      ((_until?.difference(DateTime.now()).inMilliseconds ?? 0) / 1000)
          .ceil()
          .clamp(0, 86400);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cooldown(_pending.retryAfter);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ModalRoute.of(context)?.isCurrent == true) {
      unawaited(_check());
    }
  }

  void _cooldown(Duration? duration) {
    _ticker?.cancel();
    _until = duration == null ? null : DateTime.now().add(duration);
    if (duration != null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remaining == 0) timer.cancel();
        setState(() {});
      });
    }
  }

  Future<void> _check() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = 'Comprobando confirmación…';
    });
    try {
      final verified = await widget.service.verify(_pending);
      if (!mounted) return;
      if (verified) {
        await enterApp(context, widget.preferences);
      } else {
        setState(
          () => _message = 'Tu correo aún no está confirmado. Abre el mensaje y toca el enlace.',
        );
      }
    } on AuthFailure {
      if (mounted) {
        setState(
          () => _message =
              'No pudimos comprobar la confirmación. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    if (_busy || _remaining > 0) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final delay = await widget.service.resend(_pending);
      if (mounted) {
        setState(() {
          _cooldown(delay);
          _message = 'Correo reenviado a ${_pending.email}.';
        });
      }
    } on AuthFailure catch (error) {
      if (mounted) {
        setState(() {
          if (error.retryAfter != null) _cooldown(error.retryAfter);
          _message = 'No pudimos reenviar el correo. Inténtalo de nuevo.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeEmail() async {
    final result = await Navigator.of(context).push<AuthResult>(
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          mode: AuthMode.register,
          preferences: widget.preferences,
          service: widget.service,
          pending: _pending,
          initialEmail: _pending.email,
          initialPassword: widget.initialPassword,
        ),
      ),
    );
    if (mounted && result != null) {
      setState(() {
        _pending = result;
        _message = null;
        _cooldown(result.retryAfter);
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: _AuthFrame(
      headerTop: 46,
      margins: 26,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _primary('Comprobar mi correo', _busy ? null : _check, arrow: true),
          const SizedBox(height: 12),
          _actionLink(
            'Explorar sin cuenta',
            _busy
                ? null
                : () {
                    widget.service.clearSession();
                    enterApp(context, widget.preferences);
                  },
            color: _muted,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          const Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              Icons.mark_email_unread_outlined,
              size: 48,
              color: _link,
            ),
          ),
          const SizedBox(height: 10),
          _heading(context, 'Revisa tu correo', 38),
          const SizedBox(height: 10),
          _copy(
            context,
            'Te enviamos un enlace de confirmación a esta dirección.',
            size: 17,
          ),
          const SizedBox(height: 24),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _copy(
                    context,
                    _pending.email,
                    size: 19,
                    color: _ink,
                    weight: FontWeight.w600,
                  ),
                  _actionLink(
                    'Cambiar correo',
                    _busy ? null : _changeEmail,
                    icon: Icons.edit_outlined,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _copy(
            context,
            'Abre el enlace del mensaje de Mantralia. Después, vuelve aquí para comprobar tu correo.',
            size: 17,
            color: _ink,
            weight: FontWeight.w500,
          ),
          const SizedBox(height: 24),
          _status(
            context,
            _message ?? 'Si el mensaje tarda, revisa el correo no deseado.',
          ),
          if (_remaining > 0)
            _copy(
              context,
              'Podrás reenviarlo en $_remaining s.',
              color: _muted,
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: _actionLink(
              'Reenviar correo',
              _busy || _remaining > 0 ? null : _resend,
              icon: Icons.refresh,
            ),
          ),
        ],
      ),
    ),
  );
}

class _AuthFrame extends StatelessWidget {
  const _AuthFrame({
    required this.child,
    required this.headerTop,
    this.footer,
    this.onBack,
    this.margins = 24,
  });
  final Widget child;
  final Widget? footer;
  final double headerTop, margins;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.dark,
    child: Theme(
      data: ThemeData.light().copyWith(
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Manrope',
          bodyColor: _ink,
        ),
        colorScheme: ColorScheme.fromSeed(seedColor: _link),
      ),
      child: Scaffold(
        backgroundColor: _bg,
        body: SafeArea(
          top: false,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, box) {
              final safe = MediaQuery.paddingOf(context);
              return SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 430,
                      minHeight: box.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          margins,
                          headerTop < safe.top + 8 ? safe.top + 8 : headerTop,
                          margins,
                          safe.bottom > 28 ? safe.bottom : 28,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 44,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 52,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SvgPicture.asset(
                                            'assets/brand/welcome-mark.svg',
                                            width: 34,
                                            height: 34,
                                            excludeFromSemantics: true,
                                          ),
                                          const SizedBox(width: 8),
                                          _copy(
                                            context,
                                            'mantralia',
                                            size: 24,
                                            color: _ink,
                                            weight: FontWeight.w600,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (onBack != null)
                                    Positioned(
                                      left: 0,
                                      child: IconButton(
                                        onPressed: onBack,
                                        tooltip: 'Volver',
                                        icon: const Icon(
                                          Icons.arrow_back,
                                          size: 20,
                                        ),
                                        style: IconButton.styleFrom(
                                          backgroundColor: _raised,
                                          foregroundColor: _ink,
                                          minimumSize: const Size.square(44),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            child,
                            if (footer != null) ...[
                              const SizedBox(height: 24),
                              const Spacer(),
                              footer!,
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

InputDecoration _field(String hint, IconData icon, {double minHeight = 56}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _muted, fontSize: 16),
      filled: true,
      fillColor: _raised,
      constraints: BoxConstraints(minHeight: minHeight),
      prefixIcon: Icon(icon, size: 20, color: _muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _link),
      ),
    );

Widget _heading(BuildContext context, String text, double size) => Semantics(
  header: true,
  child: _copy(
    context,
    text,
    size: size,
    color: _ink,
    weight: FontWeight.w600,
    height: 1.16,
  ),
);
Widget _status(BuildContext context, String message) =>
    Semantics(liveRegion: true, child: _copy(context, message, color: _muted));
Widget _copy(
  BuildContext context,
  String text, {
  double size = 15,
  Color color = const Color(0xFF344E47),
  FontWeight weight = FontWeight.w400,
  double height = 1.4,
  TextAlign? align,
}) => Text(
  context.t(text),
  textAlign: align,
  style: TextStyle(
    fontFamily: 'Manrope',
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: height,
  ),
);

Widget _primary(String label, VoidCallback? onPressed, {bool arrow = false}) =>
    FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF142C26),
        foregroundColor: Colors.white,
        minimumSize: const Size(44, 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: Text(label, textAlign: TextAlign.center)),
          if (arrow) ...[
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward, size: 20),
          ],
        ],
      ),
    );

Widget _actionLink(
  String label,
  VoidCallback? onPressed, {
  Color color = _link,
  IconData? icon,
}) => TextButton(
  onPressed: onPressed,
  style: TextButton.styleFrom(
    minimumSize: const Size(44, 44),
    foregroundColor: color,
    textStyle: const TextStyle(
      fontFamily: 'Manrope',
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
      Flexible(child: Text(label, textAlign: TextAlign.center)),
    ],
  ),
);
