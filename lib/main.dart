import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/journeys.dart';
import 'features/entry_preview.dart';
import 'core/design.dart';
import 'core/preferences.dart';
import 'core/reminders.dart';
import 'core/wishes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: M3.bg,
    ),
  );
  runApp(const Bootstrap());
}

class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});
  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<Preferences> loading;
  String? previewRoute;
  final navigatorKey = GlobalKey<NavigatorState>();
  (String, int)? pendingRoute;
  Preferences? localJournal;
  final timers = <int, Timer>{};

  void openReminder(String route, int id) {
    if (!mounted) return;
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      pendingRoute = (route, id);
    } else {
      navigator.pushNamed(route, arguments: id);
    }
  }

  void watchWishes() {
    final pending = <int>{};
    final now = DateTime.now();
    for (final row in localJournal!.wishes) {
      final id = row['id'];
      final date = reminderDate(row);
      if (id is! int || date == null || !date.isAfter(now)) continue;
      pending.add(id);
      timers.putIfAbsent(
        id,
        () => Timer(date.difference(now), () {
          final context = navigatorKey.currentContext;
          if (context == null) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Es hora de retomar tu compromiso.'),
              action: SnackBarAction(
                label: 'Ver mi paso',
                onPressed: () => openReminder('/wishes/step', id),
              ),
            ),
          );
        }),
      );
    }
    timers.removeWhere((id, timer) {
      if (pending.contains(id)) return false;
      timer.cancel();
      return true;
    });
  }

  @override
  void dispose() {
    localJournal?.removeListener(watchWishes);
    for (final timer in timers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  static const previews = {
    ...journeyRoutes,
    '/launch',
    '/first-practice',
    '/first-practice/session',
    '/first-practice/completed',
    '/onboarding',
    '/intro',
    '/intro-video',
    '/splash',
    '/splash/bruma',
    '/splash/bosque',
    '/welcome',
    '/welcome/umbral',
    '/welcome/intencion',
    '/welcome/paisaje',
    '/login',
    '/register',
    '/recover',
    '/recover/check',
    '/recover/new-password',
    '/recover/confirm',
    '/recover/expired',
    '/home',
    '/practices',
    '/signals',
    '/alarms',
    '/profile',
    '/player',
    '/queue',
    '/spin',
    '/tarot',
    '/tarot/question',
    '/tarot/card',
    '/tarot/reflect',
    '/codes',
    '/codes/setup',
    '/codes/count',
    '/codes/integrate',
    '/plans',
    '/bienestar',
    '/bienestar/reservas',
    '/mirror',
    '/mirror/affirmations',
    '/chakras',
    '/frequencies',
    '/lunar',
    '/silva',
    '/silva/visual',
    '/alarm/new',
    '/subscription',
    '/language',
    '/paywall',
    '/paywall/anual-a',
    '/onboarding/oferta',
    '/paywall/anual',
    '/paywall/anual-b',
    '/paywall/anual-b/detalle',
    '/paywall/mensual',
    '/paywall/unico',
    '/paywall/regreso',
    '/programs',
    '/program/deja',
    '/program/deja/week',
    '/program/silva',
    '/programs/deja/intro',
    '/programs/silva/intro',
    '/onboarding/priorities',
    '/onboarding/duration',
    '/onboarding/mood',
    '/onboarding/story',
    '/onboarding/intention',
    '/onboarding/clarity',
    '/onboarding/purpose',
    '/onboarding/practice',
    '/onboarding/pause',
    '/onboarding/reminder',
    '/onboarding/paywall',
    '/onboarding/premium',
    '/onboarding/ready',
    '/immersive/prepare',
    '/immersive/player',
    '/immersive/close',
    '/explore/moment',
    '/explore/breathing',
    '/explore/meditations',
    '/silva/journey',
    '/silva/sessions',
    '/checkin',
    '/checkin/energy',
    '/checkin/patterns',
    '/checkin/support',
    '/checkin/routine',
    '/checkin/plan',
    '/requests',
    '/anxiety',
    '/diary',
    '/program/deja/completed',
  };

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // El enlace de vista previa puede llegar como parámetro o como ruta hash.
      final uri = Uri.base;
      final route =
          uri.queryParameters['route'] ?? uri.fragment.split('?').first;
      if (previews.contains(route) ||
          (entryPreviewEnabled && entryPreviewRoutes.contains(route))) {
        previewRoute = route;
      } else if (entryPreviewEnabled && (route.isEmpty || route == '/')) {
        previewRoute = '/launch';
      }
    }
    final reset = kIsWeb && Uri.base.queryParameters['reset'] == '1';
    loading = SharedPreferences.getInstance().then((prefs) async {
      if (reset) {
        await prefs.remove('welcomeSeen');
        await prefs.remove('onboardingDone');
      }
      final reminders = LocalReminders.supported
          ? LocalReminders(
              (hour) => openReminder('/mirror/mandala', hour),
              onWish: (id) => openReminder('/wishes/step', id),
            )
          : null;
      try {
        await reminders?.initialize();
      } catch (_) {
        // A failed plugin must not prevent startup. Saving retries initialization.
        debugPrint('No se pudieron iniciar los avisos locales.');
      }
      final preferences = Preferences(prefs, reminders: reminders);
      if (reset && preferences.firstRunCheckinStep != null) {
        await preferences.saveCheckin({'first_run_checkin_step': null});
      }
      if (mounted && reminders == null) {
        localJournal = preferences;
        preferences.addListener(watchWishes);
        watchWishes();
      }
      return preferences;
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Preferences>(
    future: loading,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        if (pendingRoute case (final route, final id)) {
          pendingRoute = null;
          previewRoute = '/home';
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => openReminder(route, id),
          );
        }
        return MantraliaApp(
          navigatorKey: navigatorKey,
          preferences: snapshot.requireData,
          initialRoute: previewRoute,
        );
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: m3Theme(),
        home: const Celestial(
          child: Center(child: CircularProgressIndicator(color: M3.accent)),
        ),
      );
    },
  );
}
