import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/auth_service.dart';
import 'core/design.dart';
import 'core/preferences.dart';
import 'features/welcome.dart';
import 'features/personalization.dart';
import 'features/auth.dart';
import 'features/home.dart';
import 'features/dashboard.dart';
import 'features/actions.dart';
import 'features/practice.dart';
import 'features/purpose.dart';

class MantraliaApp extends StatefulWidget {
  const MantraliaApp({
    super.key,
    required this.preferences,
    this.initialRoute,
    this.authService,
  });
  final Preferences preferences;
  final String? initialRoute;
  final AuthService? authService;
  @override
  State<MantraliaApp> createState() => _MantraliaAppState();
}

class _MantraliaAppState extends State<MantraliaApp> {
  static final _defaultAuth = AuthService();
  final _main = _MainNavigation();
  Preferences get preferences => widget.preferences;
  AuthService get _auth => widget.authService ?? _defaultAuth;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferences,
    builder: (context, _) => _app(),
  );

  Widget _app() => MaterialApp(
    title: 'Mantralia',
    debugShowCheckedModeBanner: false,
    theme: mantraliaTheme(),
    themeMode: ThemeMode.light,
    locale: Locale(preferences.language),
    supportedLocales: const [Locale('es'), Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    initialRoute:
        widget.initialRoute ??
        (preferences.welcomeSeen ? '/home' : '/welcome/1'),
    navigatorObservers: [_main],
    onGenerateInitialRoutes: (name) => [route(name)],
    onGenerateRoute: (settings) => route(settings.name ?? '/home'),
  );

  Route<void> route(String name) {
    final tab = _mainTabs[name];
    if (tab != null) return _MainRoute(name, preferences, tab);
    return PageRouteBuilder<void>(
      settings: RouteSettings(name: name),
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondary) => switch (name) {
        '/splash' => const WelcomeFrame(),
        '/splash/bruma' => const WelcomeFrame(splash: WelcomeSplash.bruma),
        '/splash/bosque' => const WelcomeFrame(splash: WelcomeSplash.bosque),
        '/welcome/petition' => WelcomePetition(preferences: preferences),
        '/welcome/1' => WelcomeScreen(page: 1, preferences: preferences),
        '/welcome/2' => WelcomeScreen(page: 2, preferences: preferences),
        '/welcome/3' => WelcomeScreen(page: 3, preferences: preferences),
        '/welcome/4' => WelcomeScreen(page: 4, preferences: preferences),
        '/welcome/5' => WelcomeScreen(page: 5, preferences: preferences),
        '/welcome/minute' => WrittenGuide(
          practice: welcomeMinutePractice,
          preferences: preferences,
        ),
        '/welcome/body' => WrittenGuide(
          practice: welcomeBodyPractice,
          preferences: preferences,
        ),
        '/personalize' => PersonalizationScreen(preferences: preferences),
        '/welcome/personalize' => PersonalizationScreen(
          preferences: preferences,
          fromWelcome: true,
        ),
        '/plan' => PlanScreen(preferences: preferences),
        '/plan/energy' => PlanPreferencesScreen(preferences: preferences),
        '/plan/topics' => PlanPreferencesScreen(
          preferences: preferences,
          topics: true,
        ),
        '/login' => AuthScreen(
          mode: AuthMode.login,
          preferences: preferences,
          service: _auth,
        ),
        '/register' => AuthScreen(
          mode: AuthMode.register,
          service: _auth,
          preferences: preferences,
        ),
        '/recover' => AuthScreen(
          mode: AuthMode.recover,
          service: _auth,
          preferences: preferences,
        ),
        '/mood' => MoodScreen(preferences: preferences),
        '/mood/activity' => MoodScreen(
          preferences: preferences,
          byActivity: true,
        ),
        '/meditations' => MeditationLibrary(preferences: preferences),
        '/calm' => PracticeDetail(
          practice: practiceById('rwVgo'),
          preferences: preferences,
        ),
        '/calm/guide' => WrittenGuide(
          practice: practiceById('rwVgo'),
          preferences: preferences,
        ),
        '/calm/close' => PracticeClose(preferences: preferences),
        '/purpose' => PurposeFlow(preferences: preferences),
        '/welcome/manifestation' => PurposeFlow(
          preferences: preferences,
          initialStep: PurposeStep.belief,
          returnFromFirstStep: true,
        ),
        '/metaphysics' => PurposeFlow(
          preferences: preferences,
          initialStep: PurposeStep.belief,
        ),
        '/ikigai' => PurposeFlow(
          preferences: preferences,
          initialStep: PurposeStep.ikigai,
        ),
        '/actions' => ExperiencePicker(preferences: preferences),
        '/experiences' => ExperiencePicker(
          preferences: preferences,
          program: true,
        ),
        _ => const Scaffold(
          body: Center(child: Text('Pantalla no disponible.')),
        ),
      },
      transitionsBuilder: (context, animation, secondary, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}

Future<void> enterApp(
  BuildContext context,
  Preferences preferences, {
  String destination = '/home',
}) async {
  try {
    await preferences.finishWelcome();
    if (context.mounted) {
      await openMain(context, destination, clearHistory: true);
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No pudimos guardar tu progreso. Inténtalo de nuevo.'),
        ),
      );
    }
  }
}

const _mainTabs = {
  '/': 0,
  '/home': 0,
  '/explore': 1,
  '/progress': 2,
  '/diary': 3,
  '/steps': 3,
  '/steps/notes': 5,
  '/profile': 4,
};

class _MainRoute extends MaterialPageRoute<void> {
  _MainRoute(String name, Preferences preferences, int initialTab)
    : this._(name, preferences, ValueNotifier(initialTab));

  _MainRoute._(String name, Preferences preferences, this.tab)
    : super(
        settings: RouteSettings(name: name),
        builder: (_) =>
            HomeScreen(preferences: preferences, navigationTab: tab),
      );

  final ValueNotifier<int> tab;

  @override
  void dispose() {
    tab.dispose();
    super.dispose();
  }
}

class _MainNavigation extends NavigatorObserver {
  final routes = <Route<dynamic>>[];
  _MainRoute? get current => routes.whereType<_MainRoute>().lastOrNull;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    routes.add(route);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _remove(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = routes.indexWhere((route) => identical(route, oldRoute));
    if (index < 0) return;
    if (newRoute == null) {
      routes.removeAt(index);
    } else {
      routes[index] = newRoute;
    }
  }

  void _remove(Route<dynamic>? route) {
    routes.remove(route);
  }
}

Future<void> openMain(
  BuildContext context,
  String destination, {
  bool clearHistory = false,
}) async {
  final nav = Navigator.of(context);
  final observer = nav.widget.observers
      .whereType<_MainNavigation>()
      .firstOrNull;
  final existing = observer?.current;
  if (existing != null && existing.isActive) {
    existing.tab.value = _mainTabs[destination]!;
    nav.popUntil((route) => identical(route, existing));
    if (clearHistory) {
      for (final previous
          in observer!.routes
              .takeWhile((route) => !identical(route, existing))
              .toList()
              .reversed) {
        nav.removeRoute(previous);
      }
    }
    return;
  }
  if (clearHistory) {
    nav.pushNamedAndRemoveUntil(destination, (_) => false);
  } else {
    await nav.pushNamed(destination);
  }
}
