import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/logic/calorie_plan.dart';
import 'package:jim_bro/models/activity_entry.dart';
import 'package:jim_bro/models/length_unit.dart';
import 'package:jim_bro/models/weight_unit.dart';
import 'package:jim_bro/pages/home_page.dart';
import 'package:jim_bro/pages/plan_page.dart';
import 'package:jim_bro/pages/workouts_page.dart';
import 'package:jim_bro/services/health_apps.dart';
import 'package:jim_bro/services/health_sync.dart';
import 'package:jim_bro/services/reminders.dart';
import 'package:jim_bro/theme/theme_provider.dart';
import 'package:jim_bro/widgets/activity_form.dart';
import 'package:jim_bro/widgets/backup_tiles.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/health_tiles.dart';
import 'package:jim_bro/widgets/logo.dart';
import 'package:jim_bro/widgets/profile_form.dart';
import 'package:jim_bro/widgets/reminder_tiles.dart';
import 'package:provider/provider.dart';

enum _Step {
  welcome('Welcome'),
  body('Body details'),
  training('Your usual week'),
  reminders('Reminders'),
  ready('Ready');

  const _Step(this.title);

  final String title;
}

/// Asks new users for the things that make the app useful from the first day. All of it is optional.
class SetupPage extends StatefulWidget {
  const SetupPage({super.key});

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final _body = GlobalKey<ProfileFieldsState>();
  _Step _step = _Step.welcome;
  WeightUnit _unit = WeightUnit.kg;
  CaloriePlan? _plan;
  bool _hasHealthApps = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await StorageService.setUnit(WeightUnit.usedIn(WidgetsBinding.instance.platformDispatcher.locale.countryCode));
    final hasHealthApps = await HealthSync.instance.apps.access() != HealthAccess.unsupported;
    if (mounted) setState(() => _hasHealthApps = hasHealthApps);
    await _load();
  }

  Future<void> _load() async {
    final unit = await StorageService.getUnit();
    final plan = await StorageService.getCaloriePlan();
    if (!mounted) return;
    setState(() {
      _unit = unit;
      _plan = plan;
    });
  }

  Future<void> _setUnit(WeightUnit unit) async {
    await StorageService.setUnit(unit);
    await _load();
  }

  Future<void> _go(int steps) async {
    if (_isBusy) return;
    _isBusy = true;
    try {
      if (_step == _Step.body && steps > 0 && !await _body.currentState!.save()) return;
      await _load();
      if (mounted) setState(() => _step = _Step.values[_step.index + steps]);
    } finally {
      _isBusy = false;
    }
  }

  /// Opens the home page, with [next] on top of it.
  Future<void> _finish([Widget? next]) async {
    await StorageService.finishSetup();
    if (!mounted) return;
    final navigator = Navigator.of(context);
    navigator.pushReplacement(MaterialPageRoute<void>(builder: (_) => const HomePage()));
    if (next != null) navigator.push(MaterialPageRoute<void>(builder: (_) => next));
  }

  Future<void> _restore() async {
    final themes = Provider.of<ThemeProvider>(context, listen: false);
    if (!await openBackup(context)) return;
    await themes.load();
    await Reminders.instance.update();
    await _finish();
  }

  Future<void> _editTraining([TrainingEntry? entry]) async {
    final change = await showTrainingForm(context, analysis: _plan!.analysis, unit: LengthUnit.matching(_unit), entry: entry);
    if (change != null) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan, isLast = _step == _Step.ready;
    return PopScope(
      canPop: _step == _Step.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(-1);
      },
      child: GlassScaffold(
        appBar: glassAppBar(
          context,
          title: Text(_step.title),
          leading: _step == _Step.welcome ? null : BackButton(onPressed: () => _go(-1)),
          actions: [
            if (!isLast) TextButton(onPressed: _finish, child: const Text('Skip')),
            const SizedBox(width: 8),
          ],
        ),
        body: plan == null
            ? const Center(child: CircularProgressIndicator())
            : Builder(
                builder: (context) => ListView(
                  key: ValueKey(_step), // starts at the top
                  padding: glassPagePadding(context, maxWidth: 560),
                  children: switch (_step) {
                    _Step.welcome => [_buildWelcome()],
                    _Step.body => [
                        GlassCard(child: ProfileFields(key: _body, analysis: plan.analysis, unit: _unit, isFirst: true)),
                      ],
                    _Step.training => [_buildTraining(plan)],
                    _Step.reminders => [
                        if (_hasHealthApps) ...[_tiles(const HealthTiles()), const SizedBox(height: 16)],
                        _tiles(const ReminderTiles()),
                      ],
                    _Step.ready => [_buildReady()],
                  },
                ),
              ),
        bottomNavigationBar: isLast
            ? null
            : GlassBar(
                edge: AxisDirection.up,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Center(
                      heightFactor: 1,
                      child: SizedBox(
                        width: 528,
                        child: ElevatedButton(onPressed: () => _go(1), child: const Text('Next')),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _tiles(Widget tiles) => GlassCard(padding: const EdgeInsets.symmetric(vertical: 6), child: tiles);

  Widget _buildWelcome() => GlassCard(
        child: Column(
          children: [
            const SizedBox(width: double.infinity, height: 8),
            const Logo(size: 88),
            const SizedBox(height: 20),
            const Text(
              'Everything you enter stays on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            SegmentedButton<WeightUnit>(
              showSelectedIcon: false,
              segments: [for (final unit in WeightUnit.values) ButtonSegment(value: unit, label: Text(unit.label))],
              selected: {_unit},
              onSelectionChanged: (selected) => _setUnit(selected.single),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              icon: const Icon(Icons.settings_backup_restore, size: 18),
              label: const Text('I have a backup'),
              onPressed: _restore,
            ),
          ],
        ),
      );

  Widget _buildTraining(CaloriePlan plan) => GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: SizedBox(width: double.infinity, child: Text('What do you do in a usual week?', style: TextStyle(fontSize: 16))),
            ),
            for (final entry in plan.analysis.trainingWeek)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(entry.activity.name),
                subtitle: Text('${entry.timesPerWeek} × ${entry.minutes} min a week'),
                trailing: const Icon(Icons.edit, size: 20),
                onTap: () => _editTraining(entry),
              ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add training'),
              onPressed: _editTraining,
            ),
          ],
        ),
      );

  Widget _buildReady() => GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('How do you want to start?'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.fitness_center, size: 18),
              label: const Text('Start a workout'),
              onPressed: () => _finish(const WorkoutsPage(create: true)),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_calendar, size: 18),
              label: const Text('Plan the week'),
              onPressed: () => _finish(const PlanPage()),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.home, size: 18),
              label: const Text('Look around'),
              onPressed: _finish,
            ),
          ],
        ),
      );
}
