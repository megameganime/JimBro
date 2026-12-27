import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/pages/activity_page.dart';
import 'package:jim_bro/pages/exercise_library_page.dart';
import 'package:jim_bro/pages/food_choices_page.dart';
import 'package:jim_bro/pages/food_page.dart';
import 'package:jim_bro/pages/home_page.dart';
import 'package:jim_bro/pages/meals_page.dart';
import 'package:jim_bro/pages/measurements_page.dart';
import 'package:jim_bro/pages/plan_page.dart';
import 'package:jim_bro/pages/settings_page.dart';
import 'package:jim_bro/pages/setup_page.dart';
import 'package:jim_bro/pages/stats_page.dart';
import 'package:jim_bro/pages/weight_edit_page.dart';
import 'package:jim_bro/pages/workouts_page.dart';
import 'package:provider/provider.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/glass.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  Formats.follow(binding.platformDispatcher.locale);
  final isNew = await StorageService.needsSetup().catchError((Object error) {
    debugPrint('Setup not checked: $error');
    return false;
  });
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: MyApp(isNew: isNew),
    ),
  );
  await Reminders.instance.update();
  await HealthSync.instance.start();
  await Updates.instance.cleanUp();
}

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

class MyApp extends StatelessWidget {
  /// Whether to start with the pages for new users.
  final bool isNew;

  const MyApp({super.key, this.isNew = false});

  @override
  Widget build(BuildContext context) {
    final themes = Provider.of<ThemeProvider>(context);
    return MaterialApp(
      title: 'JimBro',
      theme: themes.theme,
      highContrastTheme: themes.highContrastTheme,
      home: isNew ? const SetupPage() : const HomePage(),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: Formats.calendars,
      localeResolutionCallback: (device, _) {
        if (device != null) Formats.follow(device);
        return Formats.calendar;
      },
      scrollBehavior: const GlassScrollBehavior(),
      navigatorObservers: [routeObserver], // register observer
      routes: {
      '/settings': (ctx) => SettingsPage(),
      '/weight-edit': (ctx) => WeightEditPage(),
      '/workouts': (ctx) => WorkoutsPage(),
      '/exercises': (ctx) => const ExerciseLibraryPage(),
      '/stats': (ctx) => const StatsPage(),
      '/measurements': (ctx) => const MeasurementsPage(),
      '/meals': (ctx) => const MealsPage(),
      '/food': (ctx) => const FoodPage(),
      '/food-choices': (ctx) => const FoodChoicesPage(),
      '/activity': (ctx) => const ActivityPage(),
      '/plan': (ctx) => const PlanPage(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
