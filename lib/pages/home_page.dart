import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/logic/training_plan.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/models/app_release.dart';
import 'package:jim_bro/models/backup_status.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/home_card.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/exercise_page.dart';
import 'package:jim_bro/pages/unreadable_page.dart';
import 'package:jim_bro/services/auto_backup.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/updates.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/backup_tiles.dart' show BackupHint;
import 'package:jim_bro/widgets/burned_card.dart';
import 'package:jim_bro/widgets/calories_chart.dart';
import 'package:jim_bro/widgets/day_change.dart';
import 'package:jim_bro/widgets/exercise_editor.dart' show describeSet;
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/logo.dart';
import 'package:jim_bro/widgets/plan_card.dart';
import 'package:jim_bro/widgets/reorder_dialog.dart';
import 'package:jim_bro/widgets/update_tile.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightChart, WeightChartState;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> with RouteAware, DayChange {
  List<({String exercise, ExerciseKind kind, SetEntry set})> _suggestions = [];
  WeightUnit _unit = WeightUnit.kg;
  final GlobalKey<WeightChartState> _weightChartKey = GlobalKey<WeightChartState>();
  CaloriePlan? _plan;
  PlanOfTheDay? _planOfTheDay;
  WorkoutInstance? _late;
  BackupStatus? _backup; // when the user should do something about it
  ExerciseLibrary _library = ExerciseLibrary();
  ReminderSettings _reminders = const ReminderSettings();
  bool? _healthApps; // whether other apps are read, or null where there are none
  List<HomeCard> _order = HomeCard.values;

  late final AppLifecycleListener _lifecycle;
  bool _isOfferingUpdate = false;
  AppRelease? _update; // found while another page was open

  @override
  void initState() {
    super.initState();
    _loadFirst();
    HealthSync.instance.addListener(_loadAll);
    AutoBackup.instance.addListener(_load);
    // phones keep an app open for days, so coming back to it counts too
    _lifecycle = AppLifecycleListener(onResume: _offerUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerUpdate());
  }

  /// Asks the user once a day to install a newer version, but never on top of something else.
  Future<void> _offerUpdate() async {
    bool isInFront() => mounted && (ModalRoute.of(context)?.isCurrent ?? false);
    if (_isOfferingUpdate || !isInFront()) return;
    _isOfferingUpdate = true;
    try {
      final release = _update ?? await Updates.instance.checkDaily();
      _update = release;
      if (release == null || !mounted || !isInFront()) return;
      _update = null;
      await showUpdate(context, release);
    } finally {
      _isOfferingUpdate = false;
    }
  }

  @override
  WorkoutInstance? get lateWorkout => _late;

  @override
  void onNewDay(DateTime lastDay) => _loadAll();

  /// The start of the app only checks whether the database opens. Some of it may still be damaged.
  Future<void> _loadFirst() async {
    try {
      await _load();
    } catch (error) {
      debugPrint('Home page not loaded: $error');
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const UnreadablePage()));
    }
  }

  void _loadAll() {
    _load();
    _weightChartKey.currentState?.refresh();
  }

  /// Everything the cards show, except for the weights.
  Future<void> _load() async {
    final plan = await StorageService.getCaloriePlan();
    final reminders = await StorageService.getReminders();
    final hasHealthApps = await HealthSync.instance.apps.access() != HealthAccess.unsupported;
    final healthApps = hasHealthApps ? await StorageService.getHealthApps() : null;
    final order = await StorageService.getHomeOrder();
    final planOfTheDay = await StorageService.getPlanOfTheDay();
    final late = await StorageService.getLateWorkout();
    final suggestions = await StorageService.getSuggestions(planOfTheDay);
    final unit = await StorageService.getUnit();
    final library = await StorageService.getExerciseLibrary();
    final backup = await StorageService.getBackupStatus();
    final showsBackup = backup.failed || await AutoBackup.instance.shouldRemind();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _reminders = reminders;
      _healthApps = healthApps;
      _order = order;
      _planOfTheDay = planOfTheDay;
      _late = late;
      _backup = showsBackup ? backup : null;
      _suggestions = suggestions;
      _unit = unit;
      _library = library;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modal = ModalRoute.of(context);
    if (modal != null) routeObserver.subscribe(this, modal);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    HealthSync.instance.removeListener(_loadAll);
    AutoBackup.instance.removeListener(_load);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // Called when another route is popped and this route becomes visible again
  @override
  void didPopNext() {
    // refresh charts when returning to Home
    _loadAll();
    _offerUpdate();
  }

  // Called when this route has been pushed and is now top
  @override
  void didPush() {
    // initial load/refresh (optional)
    _weightChartKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return GlassScaffold(
      appBar: isWideScreen ? _buildWideScreenAppBar() : _buildMobileAppBar(),
      body: _buildBody(),
      bottomNavigationBar: !isWideScreen ? _buildMobileBottomNav() : null,
    );
  }

  PreferredSizeWidget _buildWideScreenAppBar() {
    return glassAppBar(
      context,
      title: _buildLogo(),
      actions: [
        _buildNavButton(Icons.home, 'Home', null),
        const SizedBox(width: 8),
        _buildNavButton(Icons.fitness_center, 'Workouts', '/workouts'),
        const SizedBox(width: 8),
        _buildNavButton(Icons.analytics, 'Stats', '/stats'),
        const SizedBox(width: 8),
        _buildNavButton(Icons.settings, 'Settings', '/settings'),
        _buildThemeButton(),
        const SizedBox(width: 16),
      ],
    );
  }

  PreferredSizeWidget _buildMobileAppBar() {
    return glassAppBar(
      context,
      title: _buildLogo(),
      actions: [
        _buildThemeButton(),
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings),
          onPressed: () => Navigator.of(context).pushNamed('/settings'),
        ),
      ],
    );
  }

  Widget _buildThemeButton() {
    final theme = Provider.of<ThemeProvider>(context), isDark = theme.isDarkMode;
    return IconButton(
      tooltip: isDark ? 'Light theme' : 'Dark theme',
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      onPressed: () => theme.toggleTheme(!isDark),
    );
  }

  Widget _buildLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Logo(size: 38),
        const SizedBox(width: 10),
        Text(
          'Jim',
          style: TextStyle(color: context.palette.ink, fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: -0.7),
        ),
        const GradientText('Bro', fontSize: 24, gradient: AppGradients.brand),
      ],
    );
  }

  /// Opens [route]; the current page has none.
  Widget _buildNavButton(IconData icon, String label, String? route) {
    final isSelected = route == null;
    final color = isSelected ? context.palette.ink : context.palette.muted;
    return TextButton.icon(
      style: TextButton.styleFrom(
        backgroundColor: isSelected ? context.palette.soft : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onPressed: () {
        if (route != null) Navigator.of(context).pushNamed(route);
      },
      icon: isSelected ? GradientMask(child: Icon(icon, color: Colors.white)) : Icon(icon, color: color),
      label: Text(
        label,
        style: TextStyle(color: color, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
      ),
    );
  }

  Widget _buildMobileBottomNav() {
    BottomNavigationBarItem item(IconData icon, String label) => BottomNavigationBarItem(
          icon: Icon(icon),
          activeIcon: GradientMask(child: Icon(icon, color: Colors.white)),
          label: label,
        );
    return GlassBar(
      edge: AxisDirection.up,
      child: BottomNavigationBar(
        items: [
          item(Icons.home, 'Home'),
          item(Icons.fitness_center, 'Workouts'),
          item(Icons.analytics, 'Stats'),
        ],
        onTap: (index) {
          final route = const [null, '/workouts', '/stats'][index];
          if (route != null) Navigator.of(context).pushNamed(route);
        },
      ),
    );
  }

  Widget _buildBody() {
    final plan = _plan;
    return Builder(
      builder: (context) => SingleChildScrollView(
        padding: glassPagePadding(context),
        child: Column(
          children: [
            if (plan == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (_backup case final backup?)
                Padding(padding: const EdgeInsets.only(bottom: 16), child: BackupHint(status: backup, onChanged: _load)),
              for (final card in _order)
                Padding(
                  key: ValueKey(card),
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildCard(card, plan),
                ),
              TextButton.icon(
                icon: const Icon(Icons.swap_vert),
                label: const Text('Change order'),
                onPressed: _changeOrder,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCard(HomeCard card, CaloriePlan plan) => switch (card) {
        HomeCard.burned => BurnedCard(
            plan: plan,
            reminders: _reminders,
            healthApps: _healthApps,
            onChanged: _load,
            onLogWeight: () => _weightChartKey.currentState?.showLogDialog(),
          ),
        HomeCard.eaten => CaloriesChart(plan: plan, reminders: _reminders, onChanged: _load),
        // pass the GlobalKey so we can call refresh() from didPopNext
        HomeCard.weight => WeightChart(key: _weightChartKey, analysis: plan.analysis, reminders: _reminders, onChanged: _load),
        HomeCard.plan => PlanCard(plan: _planOfTheDay!, late: _late, library: _library, reminders: _reminders, onChanged: _load),
        HomeCard.recommendation => _buildRecommendations(),
      };

  Future<void> _changeOrder() async {
    final order = await showReorderDialog(
      context,
      title: 'Change order',
      labels: [for (final card in _order) card.label],
    );
    if (order == null) return;
    await StorageService.saveHomeOrder([for (final index in order) _order[index]]);
    await _load();
  }

  Widget _buildRecommendations() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              GradientMask(gradient: AppGradients.brand, child: Icon(Icons.lightbulb, color: Colors.white, size: 24)),
              SizedBox(width: 8),
              Expanded(child: SectionTitle('What to lift next')),
            ],
          ),
          const SizedBox(height: 12),
          if (_suggestions.isEmpty)
            Text(
              'Log exercises that have a target to see suggestions.',
              style: TextStyle(fontSize: 16, color: context.palette.ink2, height: 1.4),
            ),
          for (final suggestion in _suggestions)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => openExercise(context, suggestion.exercise),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 16,
                    children: [
                      Text(suggestion.exercise, style: TextStyle(color: context.palette.ink2)),
                      Text(
                        describeSet(suggestion.set, _unit, suggestion.kind),
                        style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.ink),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
