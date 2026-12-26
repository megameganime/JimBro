import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/main.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/weight_chart.dart' show WeightChart, WeightChartState;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> with RouteAware {
  int _selectedIndex = 0;
  String _recommendation = '';
  bool _isWeeklyView = false; // false = daily, true = weekly
  final GlobalKey<WeightChartState> _weightChartKey = GlobalKey<WeightChartState>();
 
  @override
  void initState() {
    super.initState();
    _loadRecommendation();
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
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // Called when another route is popped and this route becomes visible again
  @override
  void didPopNext() {
    // refresh charts when returning to Home
    _weightChartKey.currentState?.refresh();
    _loadRecommendation();
  }

  // Called when this route has been pushed and is now top
  @override
  void didPush() {
    // initial load/refresh (optional)
    _weightChartKey.currentState?.refresh();
  }

  // Sample data for charts
  final List<FlSpot> caloriesDataDaily = [
    FlSpot(0, 1800),
    FlSpot(1, 2100),
    FlSpot(2, 1950),
    FlSpot(3, 2300),
    FlSpot(4, 1750),
    FlSpot(5, 2050),
    FlSpot(6, 2200),
  ];

  final List<FlSpot> caloriesDataWeekly = [
    FlSpot(0, 14500),
    FlSpot(1, 15200),
    FlSpot(2, 14800),
    FlSpot(3, 15800),
  ];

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
        _buildNavButton(Icons.home, 'Home', 0),
        const SizedBox(width: 8),
        _buildNavButton(Icons.fitness_center, 'Workouts', 1),
        const SizedBox(width: 8),
        _buildNavButton(Icons.analytics, 'Stats', 2),
        const SizedBox(width: 8),
        _buildNavButton(Icons.settings, 'Settings', 3),
        const SizedBox(width: 16),
      ],
    );
  }

  PreferredSizeWidget _buildMobileAppBar() {
    return glassAppBar(
      context,
      title: _buildLogo(),
      actions: [
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings),
          onPressed: () => Navigator.of(context).pushNamed('/settings'),
        ),
      ],
    );
  }

  Widget _buildLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'JimBro logo',
          image: true,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: AppGradients.brand,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: const Color(0xFFFF2E7E).withValues(alpha: 0.35), blurRadius: 14, offset: const Offset(0, 4)),
              ],
            ),
            child: const Icon(Icons.fitness_center_rounded, color: Colors.white, size: 22),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Jim',
          style: TextStyle(color: context.palette.ink, fontWeight: FontWeight.bold, fontSize: 24, letterSpacing: -0.7),
        ),
        const GradientText('Bro', fontSize: 24, gradient: AppGradients.brand),
      ],
    );
  }

  Widget _buildNavButton(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    final color = isSelected ? context.palette.ink : context.palette.muted;
    return TextButton.icon(
      style: TextButton.styleFrom(
        backgroundColor: isSelected ? context.palette.soft : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onPressed: () {
        // don't set selection for navigation-only buttons like Settings (index 3)
        if (index == 3) {
          Navigator.of(context).pushNamed('/settings');
        } else {
          _onItemTapped(index);
        }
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
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildBody() {
    return Builder(
      builder: (context) => SingleChildScrollView(
        padding: glassPagePadding(context),
        child: Column(
          children: [
            _buildCaloriesChart(),
            const SizedBox(height: 16),
            // pass the GlobalKey so we can call refresh() from didPopNext
            WeightChart(key: _weightChartKey),
            const SizedBox(height: 16),
            _buildPlanOfTheDay(),
            const SizedBox(height: 16),
            _buildRecommendations(),
          ],
        ),
      ),
    );
  }

  Widget _buildCaloriesChart() {
    final labels = _isWeeklyView ? const ['W1', 'W2', 'W3', 'W4'] : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: SectionTitle('Calories Consumed', eyebrow: _isWeeklyView ? 'Weekly View' : 'Daily View'),
              ),
              Switch(
                value: _isWeeklyView,
                onChanged: (value) {
                  setState(() {
                    _isWeeklyView = value;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: chartHeight(context, 200),
            child: LineChart(
              LineChartData(
                gridData: chartGrid(context),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      minIncluded: false,
                      maxIncluded: false,
                      getTitlesWidget: (value, meta) => ChartLabel(value.toInt().toString()),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1, // one label per data point
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= labels.length) return const SizedBox.shrink();
                        return SideTitleWidget(
                          meta: meta,
                          child: ChartLabel(labels[index]),
                        );
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [gradientChartLine(context, _isWeeklyView ? caloriesDataWeekly : caloriesDataDaily)],
              ),
            ),
          ),
        ],
      ),
    );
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

  void _onItemTapped(int index) {
    const bottomNavItemCount = 3; // keep in sync with BottomNavigationBar items

    // Navigate to Workouts page when workouts item tapped
    if (index == 1) {
      Navigator.of(context).pushNamed('/workouts');
      return;
    }

    if (index >= 0 && index < bottomNavItemCount) {
      setState(() {
        _selectedIndex = index;
      });
      return;
    }

    // fallback for any non-bottom nav actions
    switch (index) {
      case 3:
        Navigator.of(context).pushNamed('/settings');
        break;
    }
  }
}
