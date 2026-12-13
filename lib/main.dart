import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/design.dart';
import 'core/preferences.dart';
import 'features/welcome.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: openingBackground,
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
  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      final route = Uri.base.fragment;
      if (const {
        '/splash',
        '/splash/bruma',
        '/splash/bosque',
        '/welcome/1',
        '/welcome/2',
        '/welcome/3',
        '/welcome/4',
        '/welcome/5',
        '/personalize',
        '/welcome/personalize',
        '/home',
        '/explore',
        '/steps',
        '/steps/notes',
        '/diary',
        '/profile',
        '/progress',
        '/mood',
        '/mood/activity',
        '/plan',
      }.contains(route)) {
        previewRoute = route;
      }
    }
    loading = SharedPreferences.getInstance().then(Preferences.new);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Preferences>(
    future: loading,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return MantraliaApp(
          preferences: snapshot.requireData,
          initialRoute:
              previewRoute ??
              (!snapshot.requireData.welcomeSeen &&
                      WelcomeSplash.configured != WelcomeSplash.standard
                  ? '/welcome/4'
                  : null),
        );
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: mantraliaTheme(),
        themeMode: ThemeMode.light,
        home: WelcomeFrame(
          splash: WelcomeSplash.configured,
          onRetry: snapshot.hasError
              ? () => setState(() {
                  loading = SharedPreferences.getInstance().then(
                    Preferences.new,
                  );
                })
              : null,
        ),
      );
    },
  );
}
