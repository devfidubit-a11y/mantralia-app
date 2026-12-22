import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/auth_service.dart';
import 'core/content.dart';
import 'core/design.dart';
import 'core/preferences.dart';
import 'features/account.dart';
import 'features/journeys.dart';
import 'features/paywall.dart';
import 'features/checkin.dart';
import 'features/entry_preview.dart';
import 'features/first_practice.dart';
import 'features/immersive.dart';
import 'features/alarms.dart';
import 'features/onboarding.dart';
import 'features/opening_video.dart';
import 'features/practices.dart';
import 'features/programs.dart';
import 'features/program_session.dart' show ProgramJournalEntry;
import 'features/program_journal.dart';
import 'features/requests.dart';
import 'features/routines.dart';
import 'features/shell.dart';
import 'features/symbols.dart';
import 'features/welcome.dart';
import 'features/wellness/wellness.dart';

class MantraliaApp extends StatelessWidget {
  const MantraliaApp({
    super.key,
    required this.preferences,
    this.initialRoute,
    this.authService,
    this.navigatorKey,
  });
  final Preferences preferences;
  final String? initialRoute;
  final AuthService? authService;
  final GlobalKey<NavigatorState>? navigatorKey;

  AuthService get auth => authService ?? _defaultAuth;
  static final _defaultAuth = AuthService();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: preferences,
    builder: (context, _) => MaterialApp(
      title: 'Mantralia',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: m3Theme(),
      locale: Locale(preferences.language),
      supportedLocales: const [Locale('es'), Locale('pt', 'BR'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      initialRoute: initialRoute ??
          (preferences.onboardingDone
              ? '/home'
              : preferences.firstRunCheckinStep != null
                  ? '/onboarding'
                  : preferences.welcomeSeen
                      ? '/onboarding/reminder'
                      : '/launch'),
      onGenerateInitialRoutes: (name) {
        final names = [name];
        for (var parent = _entryParent(name);
            parent != null;
            parent = _entryParent(parent)) {
          names.add(parent);
        }
        return [
          for (final route in names.reversed)
            _route(RouteSettings(name: route), this),
        ];
      },
      onGenerateRoute: (settings) => _route(settings, this),
    ),
  );
}

// Entrar desde un enlace no tiene historial. Reconstruye el regreso a la sección.
String? _entryParent(String name) => switch (name) {
  '/' || '/launch' || '/intro' || '/splash' || '/splash/bruma' ||
  '/splash/bosque' || '/home' || '/welcome' => null,
  '/welcome/umbral' || '/welcome/intencion' || '/welcome/paisaje' ||
  '/intro-video' || '/login' || '/register' || '/onboarding' => '/welcome',
  '/recover' => '/login',
  _ when name.startsWith('/recover/') => '/recover',
  '/alarms' || '/language' || '/subscription' || '/reflections' ||
  '/checkin' => '/profile',
  '/alarm/new' => '/alarms',
  _ when name.startsWith('/checkin/') => '/profile',
  '/bienestar/reservas' => '/bienestar',
  '/first-practice/session' => '/first-practice',
  '/onboarding/oferta' || '/onboarding/paywall' || '/onboarding/premium' =>
    '/first-practice',
  _ when name.startsWith('/onboarding/') => '/onboarding',
  '/paywall/anual' => '/paywall',
  '/paywall/anual-b/detalle' => '/paywall/anual-b',
  '/paywall' => '/subscription',
  _ when name.startsWith('/paywall/') => '/subscription',
  '/immersive/prepare' || '/immersive/player' || '/immersive/close' =>
    '/explore/meditations',
  '/programs' || '/silva' || '/explore/moment' || '/explore/meditations' ||
  '/explore/breathing' || '/queue' || '/player' || '/plans' ||
  '/anxiety' || '/frequencies' || '/chakras' || '/lunar' => '/practices',
  '/program/deja' || '/programs/deja/intro' || '/programs/silva/intro' =>
    '/programs',
  '/program/deja/week' || '/program/deja/player' ||
  '/program/deja/completed' || '/diary' => '/program/deja',
  '/program/silva' || '/silva/journey' || '/silva/visual' ||
  '/silva/sessions' => '/silva',
  '/silva/player' || '/silva/diary' || '/silva/completed' => '/silva/sessions',
  '/requests' || '/mirror' || '/tarot' || '/codes' || '/astro' ||
  '/affirmations' => '/signals',
  '/tarot/card' => '/tarot/question',
  '/tarot/question' || '/tarot/reflect' => '/tarot',
  _ when name.startsWith('/codes/') => '/codes',
  _ when name.startsWith('/astro/') => '/astro',
  _ when name.startsWith('/mirror/') => '/mirror',
  '/wishes' || '/wishes/map' || '/manifest' || '/prosper' => '/requests',
  '/wishes/step' => '/wishes/map',
  '/mantra' => '/affirmations',
  '/gratitude/write' => '/gratitude',
  '/pause/anxiety' || '/pause/stress' => '/anxiety',
  _ when name.startsWith('/pause/') => '/explore/moment',
  '/tao/guide' => '/tao',
  _ when name.startsWith('/actions/') => '/actions',
  _ when name.startsWith('/entrada/') => '/entrada',
  _ => '/home',
};

Widget pageFor(String name, Object? args, MantraliaApp app) {
  final preferences = app.preferences;
  final auth = app.auth;
  if (journeyRoutes.contains(name)) return journeyFor(preferences, name, args);
  if (entryPreviewEnabled && entryPreviewRoutes.contains(name)) {
    return entryPreviewPage(name, preferences);
  }
  return switch (name) {
    '/launch' => LaunchScreen(nextRoute: app.initialRoute == '/launch' ? '/intro' : '/splash'),
    '/splash' || '/intro' => SplashScreen(
      preferences: preferences,
      replayIntro: name == '/intro' || app.initialRoute == '/splash',
      waitForContinue: name == '/intro',
    ),
    '/splash/bruma' => SplashScreen(preferences: preferences, variant: SplashVariant.bruma),
    '/splash/bosque' => SplashScreen(preferences: preferences, variant: SplashVariant.bosque),
    '/intro-video' => OpeningVideoScreen.forRoute(args),
    '/welcome' => WelcomeScreen(preferences: preferences, auth: auth),
    '/welcome/umbral' => WelcomeScreen(preferences: preferences, auth: auth, initialPage: 1),
    '/welcome/intencion' => WelcomeScreen(preferences: preferences, auth: auth, initialPage: 2),
    '/welcome/paisaje' => WelcomeScreen(preferences: preferences, auth: auth, initialPage: 3),
    '/login' => LoginScreen(preferences: preferences, auth: auth),
    '/register' => RegisterScreen(preferences: preferences, auth: auth),
    '/recover' => RecoverScreen(preferences: preferences, auth: auth),
    '/recover/check' => RecoverCheckScreen(preferences: preferences, auth: auth, email: args is String ? args : ''),
    '/recover/new-password' => RecoverNewPasswordScreen(preferences: preferences),
    '/recover/confirm' => RecoverConfirmScreen(preferences: preferences),
    '/recover/expired' => RecoverExpiredScreen(preferences: preferences, auth: auth),
    '/home' => TabShell(preferences: preferences, initialTab: 0),
    '/practices' => TabShell(preferences: preferences, initialTab: 1),
    '/signals' => TabShell(preferences: preferences, initialTab: 2),
    '/profile' => TabShell(preferences: preferences, initialTab: 3),
    '/alarms' => AlarmsScreen(preferences: preferences),
    '/alarm/new' => NewAlarmScreen(preferences: preferences),
    '/player' => PlayerScreen(
        preferences: preferences,
        practice: args is PracticeItem ? args : practices.first,
      ),
    '/queue' => QueueScreen(preferences: preferences, returnSelection: args == true),
    '/spin' => EmotionalSpinScreen(preferences: preferences),
    '/plans' => PlansScreen(preferences: preferences),
    '/bienestar' => const WellnessCatalog(),
    '/bienestar/reservas' => const WellnessReservations(),
    '/tarot' => SymbolHub(preferences: preferences, tarot: true),
    '/tarot/question' => TarotQuestionScreen(question: args is String ? args : null),
    '/tarot/card' => TarotCardScreen(question: args is String ? args : null),
    '/tarot/reflect' => SymbolJournal(preferences: preferences, tarot: true, summary: args is String ? args : null),
    '/codes' => SymbolHub(preferences: preferences, tarot: false),
    '/codes/setup' => CodesSetupScreen(code: args is String ? args : null),
    '/codes/count' => CodesCountScreen(session: args is CodeSession ? args : null),
    '/codes/integrate' => SymbolJournal(preferences: preferences, tarot: false, summary: args is String ? args : null),
    '/mirror' => MirrorHoursScreen(preferences: preferences),
    '/mirror/affirmations' => MirrorAffirmationsScreen(preferences: preferences),
    '/chakras' => MethodScreen(preferences: preferences, method: methodById('chakras')),
    '/frequencies' => MethodScreen(preferences: preferences, method: methodById('frecuencias')),
    '/lunar' => MethodScreen(preferences: preferences, method: methodById('lunar')),
    '/silva' => SilvaHubScreen(preferences: preferences),
    '/silva/visual' => SilvaVisualScreen(preferences: preferences),
    '/subscription' => SubscriptionScreen(preferences: preferences),
    '/language' => LanguageScreen(preferences: preferences),
    '/paywall' => PaywallScreen(preferences: preferences),
    '/paywall/anual-a' => PaywallOfferScreen(preferences: preferences, hero: 'entry_annual'),
    '/onboarding/oferta' => PaywallOfferScreen(preferences: preferences, firstRun: true),
    '/paywall/anual' => PaywallAnnualDetailScreen(preferences: preferences),
    '/paywall/anual-b' => PaywallOfferScreen(preferences: preferences, variantB: true, hero: 'entry_annual_b'),
    '/paywall/anual-b/detalle' => PaywallAnnualDetailScreen(preferences: preferences, variantB: true),
    '/paywall/mensual' => PaywallOfferScreen(preferences: preferences, initialPlan: 'mensual', hero: 'entry_monthly'),
    '/paywall/unico' => PaywallOfferScreen(preferences: preferences, initialPlan: 'unico', showOneTime: true, hero: 'entry_lifetime'),
    '/paywall/regreso' => PaywallReturnScreen(preferences: preferences),
    '/programs' => ProgramsExploreScreen(preferences: preferences),
    '/program/deja' => Program4WeekScreen(preferences: preferences),
    '/program/deja/week' => ProgramWeekScreen(
        preferences: preferences,
        weekIndex: args is int ? args : 0,
      ),
    '/program/silva' => SilvaSessionsScreen(preferences: preferences),
    '/diary' => ProgramDiaryScreen(
      preferences: preferences,
      dayIndex: args is ProgramJournalEntry ? args.dayIndex : null,
      finished: args is ProgramJournalEntry && args.finished,
    ),
    '/program/deja/completed' => ProgramCompletedScreen(preferences: preferences),
    '/requests' => UniverseRequestsScreen(preferences: preferences),
    '/anxiety' => AnxietyStressScreen(preferences: preferences),
    '/programs/deja/intro' => ProgramIntroScreen(preferences: preferences, program: 'deja'),
    '/programs/silva/intro' => ProgramIntroScreen(preferences: preferences, program: 'silva'),
    '/onboarding/priorities' => OnboardingPrioritiesScreen(preferences: preferences),
    '/onboarding/duration' => OnboardingDurationScreen(preferences: preferences),
    '/onboarding/mood' => OnboardingMoodScreen(preferences: preferences),
    '/onboarding/story' => OnboardingStoryScreen(preferences: preferences, index: 0),
    '/onboarding/intention' => OnboardingStoryScreen(preferences: preferences, index: 4),
    '/onboarding/clarity' => OnboardingStoryScreen(preferences: preferences, index: 1),
    '/onboarding/purpose' => OnboardingStoryScreen(preferences: preferences, index: 2),
    '/onboarding/practice' => OnboardingStoryScreen(preferences: preferences, index: 3),
    '/onboarding/pause' => OnboardingStoryScreen(preferences: preferences, index: 5),
    '/onboarding/reminder' => OnboardingReminderScreen(preferences: preferences),
    '/onboarding/paywall' => OnboardingPaywallScreen(preferences: preferences),
    '/onboarding/premium' => OnboardingPremiumScreen(preferences: preferences),
    '/onboarding/ready' => OnboardingReadyScreen(preferences: preferences),
    '/immersive/prepare' => ImmersivePrepareScreen(
      item: args is GuidedSession ? args : shelfMeditations.first,
    ),
    '/immersive/player' => ImmersivePlayerScreen(
      preferences: preferences,
      item: args is (GuidedSession, int) ? args.$1 : shelfMeditations.first,
      minutes: args is (GuidedSession, int) ? args.$2 : shelfMeditations.first.minutes,
    ),
    '/immersive/close' => ImmersiveCloseScreen(
      item: args is (GuidedSession, int, bool) ? args.$1 : shelfMeditations.first,
      minutes: args is (GuidedSession, int, bool) ? args.$2 : shelfMeditations.first.minutes,
      completed: args is (GuidedSession, int, bool) ? args.$3 : false,
    ),
    '/explore/moment' => const PracticeShelfScreen(
      title: 'Un momento para ti',
      items: shelfPractices,
    ),
    '/explore/breathing' => const PracticeShelfScreen(
      title: 'Respiración',
      items: shelfBreathing,
    ),
    '/explore/meditations' => const PracticeShelfScreen(
      title: 'Meditaciones',
      items: shelfMeditations,
    ),
    '/silva/journey' => SilvaJourneyScreen(preferences: preferences),
    '/silva/sessions' => SilvaJourneyScreen(preferences: preferences, sessions: true),
    '/onboarding' => DailyMeditationScreen(
      preferences: preferences,
      step: preferences.onboardingDone ? 0 : preferences.firstRunCheckinStep ?? 0,
      firstRun: true,
    ),
    '/first-practice' => FirstPracticeHome(preferences),
    '/first-practice/session' => FirstPracticeSession(preferences),
    '/first-practice/completed' => FirstPracticeCompleted(preferences),
    '/checkin' => DailyMeditationScreen(preferences: preferences, step: 0),
    '/checkin/energy' => DailyMeditationScreen(preferences: preferences, step: 1),
    '/checkin/patterns' => DailyMeditationScreen(preferences: preferences, step: 2),
    '/checkin/support' => DailyMeditationScreen(preferences: preferences, step: 3),
    '/checkin/routine' => DailyMeditationScreen(preferences: preferences, step: 4),
    '/checkin/plan' => DailyMeditationScreen(preferences: preferences, step: 5),
    _ => TabShell(preferences: preferences, initialTab: 0),
  };
}

Route<dynamic> _route(RouteSettings settings, MantraliaApp app) => PageRouteBuilder<dynamic>(
  settings: settings,
  transitionDuration: const Duration(milliseconds: 240),
  reverseTransitionDuration: const Duration(milliseconds: 200),
  pageBuilder: (context, _, _) =>
      pageFor(settings.name ?? '/home', settings.arguments, app),
);
