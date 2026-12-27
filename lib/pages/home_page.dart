import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/logic/reminder_plan.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/models/home_card.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/burned_card.dart';
import 'package:jim_bro/widgets/calories_chart.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/logo.dart';
import 'package:jim_bro/widgets/reorder_dialog.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightChart, WeightChartState;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> with RouteAware {
  String _recommendation = '';
  final GlobalKey<WeightChartState> _weightChartKey = GlobalKey<WeightChartState>();
  CaloriePlan? _plan;
  ReminderSettings _reminders = const ReminderSettings();
  bool? _healthApps; // whether other apps are read, or null where there are none
  List<HomeCard> _order = HomeCard.values;

  @override
  void initState() {
    super.initState();
    _load();
    HealthSync.instance.addListener(_load);
  }

  /// Everything the cards show, except for the weights.
  Future<void> _load() async {
    final plan = await StorageService.getCaloriePlan();
    final reminders = await StorageService.getReminders();
    final hasHealthApps = await HealthSync.instance.apps.access() != HealthAccess.unsupported;
    final healthApps = hasHealthApps ? await StorageService.getHealthApps() : null;
    final order = await StorageService.getHomeOrder();
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _reminders = reminders;
      _healthApps = healthApps;
      _order = order;
    });
    await _loadRecommendation();
  }

  // Suggests a bit more weight than the heaviest set of the latest workout
  Future<void> _loadRecommendation() async {
    final unit = await StorageService.getUnit();
    final top = await StorageService.getLatestTopSet();
    if (!mounted) return;
    setState(() {
      _recommendation = top == null
          ? 'Log a workout with weights to get a suggestion for your next one.'
          : 'Last time your best set of ${top.exercise} was ${top.set.reps} reps with ${unit.format(top.set.weightKg)}. '
              'Try ${unit.format(unit.nextStep(top.set.weightKg))} next. Focus on proper form and controlled movements.';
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
    HealthSync.instance.removeListener(_load);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // Called when another route is popped and this route becomes visible again
  @override
  void didPopNext() {
    // refresh charts when returning to Home
    _weightChartKey.currentState?.refresh();
    _load();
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
    final theme = Provider.of<ThemeProvider>(context), isDark = theme.isDarkMode();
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
        HomeCard.weight => WeightChart(key: _weightChartKey, reminders: _reminders, onChanged: _load),
        HomeCard.plan => _buildPlanOfTheDay(),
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

  Widget _buildPlanOfTheDay() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Plan of the day'),
          const SizedBox(height: 2),
          const GradientText('Chest', fontSize: 34),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWorkoutIcon(Icons.fitness_center, 'Bench Press', const Color(0xFF7A5CFF)),
              _buildWorkoutIcon(Icons.trending_up, 'Incline Press', const Color(0xFFFF2E7E)),
              _buildWorkoutIcon(Icons.accessibility_new, 'Push-ups', const Color(0xFFFF8A3D)),
              _buildWorkoutIcon(Icons.sports_gymnastics, 'Dips', const Color(0xFF00C2A8)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutIcon(IconData icon, String label, Color tone) {
    // lighten or darken the tone so the icon stands out on its tinted tile
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = Color.lerp(tone, isDark ? Colors.white : Colors.black, isDark ? 0.35 : 0.2)!;
    return Expanded(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: tone.withValues(alpha: 0.35)),
                ),
                child: Icon(icon, color: iconColor, size: 30),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: context.palette.ink2),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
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
              Expanded(child: SectionTitle('Today\'s Recommendation')),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _recommendation,
            style: TextStyle(fontSize: 16, color: context.palette.ink2, height: 1.4),
          ),
        ],
      ),
    );
  }
}
