import 'dart:async';
import 'dart:ui';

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
import 'package:jim_bro/pages/unreadable_page.dart';
import 'package:jim_bro/pages/weight_edit_page.dart';
import 'package:jim_bro/pages/workouts_page.dart';
import 'package:provider/provider.dart';
import 'package:jim_bro/services/auto_backup.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/data_problem.dart';
import 'package:jim_bro/widgets/glass.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  Formats.follow(binding.platformDispatcher.locale);
  PlatformDispatcher.instance.onError = (error, _) {
    noticeProblem(error);
    return false; // it's still written to the log
  };
  final app = await MyApp.open();
  runApp(ChangeNotifierProvider(create: (context) => ThemeProvider(), child: app));
  await Updates.instance.cleanUp();
  if (app.isReadable) await startServices();
}

/// Starts what runs next to the pages, once the data can be read.
Future<void> startServices() async {
  await Reminders.instance.update();
  await HealthSync.instance.start();
  await AutoBackup.instance.start();
}

final _navigatorKey = GlobalKey<NavigatorState>();

/// Tells the user when [error] means that something wasn't saved and nobody took care of it.
void noticeProblem(Object error) {
  final context = _navigatorKey.currentContext;
  if (context != null && isDataProblem(error)) unawaited(showDataProblem(context));
}

final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();

class MyApp extends StatelessWidget {
  /// Whether to start with the pages for new users.
  final bool isNew;

  /// Whether the data could be opened.
  final bool isReadable;

  const MyApp({super.key, this.isNew = false, this.isReadable = true});

  /// Opens the data to find out which page comes first.
  static Future<MyApp> open() async {
    try {
      return MyApp(isNew: await StorageService.needsSetup());
    } catch (error) {
      debugPrint('Data not opened: $error');
      return const MyApp(isReadable: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themes = Provider.of<ThemeProvider>(context);
    return MaterialApp(
      title: 'JimBro',
      theme: themes.theme,
      highContrastTheme: themes.highContrastTheme,
      navigatorKey: _navigatorKey,
      home: !isReadable
          ? const UnreadablePage()
          : isNew
              ? const SetupPage()
              : const HomePage(),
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
