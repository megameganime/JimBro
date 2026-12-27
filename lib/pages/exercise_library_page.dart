import 'package:flutter/material.dart';
import 'package:jim_bro/data/exercise_library.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/exercise_info.dart';
import 'package:jim_bro/models/workout_models.dart';
import 'package:jim_bro/pages/exercise_page.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';
import 'package:jim_bro/widgets/suggest_field.dart';

/// All exercises, grouped by muscle and searchable. With [selecting], tapping an exercise
/// closes the page and returns it.
class ExerciseLibraryPage extends StatefulWidget {
  final bool selecting;
  final String? initialMuscle;

  const ExerciseLibraryPage({super.key, this.selecting = false, this.initialMuscle});

  @override
  State<ExerciseLibraryPage> createState() => _ExerciseLibraryPageState();
}

class _ExerciseLibraryPageState extends State<ExerciseLibraryPage> {
  final _searchController = TextEditingController();
  late String? _muscle = widget.initialMuscle;
  Equipment? _equipment;
  bool _onlyPossible = false;
  bool _onlyFavorites = false;
  ExerciseLibrary? _library;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final library = await StorageService.getExerciseLibrary();
    if (!mounted) return;
    setState(() {
      _library = library;
      // the user's last exercise for a muscle may be gone
      if (!library.muscles.contains(_muscle)) _muscle = null;
      if (library.owned.isEmpty) _onlyPossible = false;
    });
  }

  Future<void> _chooseEquipment(ExerciseLibrary library) async {
    final owned = await _askEquipment(context, library.owned);
    if (owned == null) return;
    await StorageService.saveEquipment(owned);
    await _load();
    if (mounted) setState(() => _onlyPossible = owned.isNotEmpty);
  }

  Future<void> _create(ExerciseLibrary library, {String name = ''}) async {
    final created = await showExerciseForm(context, library, name: name);
    if (created == null || !mounted) return;
    if (widget.selecting) {
      Navigator.of(context).pop(created);
    } else {
      await _load();
    }
  }

  Future<void> _showInfo(ExerciseInfo exercise) async {
    await openExercise(context, exercise.name);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final library = _library;
    return GlassScaffold(
      appBar: glassAppBar(
        context,
        title: Text(widget.selecting ? 'Choose exercise' : 'Exercise library'),
        actions: [
          IconButton(
            tooltip: 'New exercise',
            icon: const Icon(Icons.add),
            onPressed: library == null ? null : () => _create(library),
          ),
        ],
      ),
      body: library == null ? const SizedBox.shrink() : Builder(builder: (context) => _buildList(context, library)),
    );
  }

  Widget _buildList(BuildContext context, ExerciseLibrary library) {
    final query = _searchController.text.trim();
    final found = library.search(
      query,
      muscle: _muscle,
      equipment: _equipment,
      onlyPossible: _onlyPossible,
      onlyFavorites: _onlyFavorites,
    );
    final groups = [
      for (final muscle in library.muscles)
        if (found.any((exercise) => exercise.muscle == muscle))
          (muscle, found.where((exercise) => exercise.muscle == muscle).toList()),
    ];
    return ListView.builder(
      padding: glassPagePadding(context, maxWidth: 820),
      itemCount: groups.isEmpty ? 2 : groups.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _buildFilters(library);
        if (groups.isEmpty) return _buildNothingFound(library, query);
        final (muscle, exercises) = groups[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _buildGroup(library, muscle, exercises),
        );
      },
    );
  }

  Widget _buildFilters(ExerciseLibrary library) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: 'Search by exercise or muscle',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(_searchController.clear),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            FieldPair(
              DropdownButtonFormField<String?>(
                key: ValueKey(_muscle),
                isExpanded: true,
                initialValue: _muscle,
                decoration: const InputDecoration(labelText: 'Muscle group'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All muscles')),
                  for (final muscle in library.muscles)
                    DropdownMenuItem(value: muscle, child: Text(muscle, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (muscle) => setState(() => _muscle = muscle),
              ),
              DropdownButtonFormField<Equipment?>(
                isExpanded: true,
                initialValue: _equipment,
                decoration: const InputDecoration(labelText: 'Equipment'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('All equipment')),
                  for (final equipment in Equipment.values)
                    DropdownMenuItem(value: equipment, child: Text(equipment.label, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (equipment) => setState(() => _equipment = equipment),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilterChip(
                    // the check mark takes its place
                    avatar: _onlyFavorites ? null : const Icon(Icons.star_outline),
                    label: const Text('Favorites'),
                    selected: _onlyFavorites,
                    onSelected: (selected) => setState(() => _onlyFavorites = selected),
                  ),
                  FilterChip(
                    avatar: _onlyPossible ? null : const Icon(Icons.home_outlined),
                    label: const Text('What I have'),
                    selected: _onlyPossible,
                    onSelected: (selected) => selected && library.owned.isEmpty
                        ? _chooseEquipment(library)
                        : setState(() => _onlyPossible = selected),
                  ),
                  if (library.owned.isNotEmpty)
                    IconButton(
                      tooltip: 'Change what I have',
                      icon: const Icon(Icons.tune),
                      onPressed: () => _chooseEquipment(library),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNothingFound(ExerciseLibrary library, String query) {
    return GlassCard(
      child: Column(
        children: [
          const Text('No exercises found', style: TextStyle(fontSize: 18), textAlign: TextAlign.center),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Create exercise'),
            onPressed: () => _create(library, name: query),
          ),
        ],
      ),
    );
  }

  Widget _buildGroup(ExerciseLibrary library, String muscle, List<ExerciseInfo> exercises) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
            child: SectionTitle(muscle, eyebrow: exercises.length == 1 ? '1 exercise' : '${exercises.length} exercises'),
          ),
          for (final exercise in exercises)
            ListTile(
              contentPadding: const EdgeInsets.only(left: 20, right: 8),
              title: Text(exercise.name),
              subtitle: exercise.isCustom
                  ? const Text('Your exercise')
                  : exercise.area == null || exercise.area == muscle
                      ? null
                      : Text(exercise.area!),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FavoriteButton(exercise, library, onChanged: _load),
                  widget.selecting
                      ? IconButton(
                          tooltip: 'About ${exercise.name}',
                          icon: const Icon(Icons.info_outline),
                          onPressed: () => _showInfo(exercise),
                        )
                      : const Padding(padding: EdgeInsets.only(right: 12), child: Icon(Icons.chevron_right)),
                ],
              ),
              onTap: () => widget.selecting ? Navigator.of(context).pop(exercise) : _showInfo(exercise),
            ),
        ],
      ),
    );
  }
}

/// Star that adds [exercise] to the favorites or removes it.
class FavoriteButton extends StatelessWidget {
  final ExerciseInfo exercise;
  final ExerciseLibrary library;
  final Future<void> Function() onChanged;

  const FavoriteButton(this.exercise, this.library, {super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isFavorite = library.isFavorite(exercise);
    return IconButton(
      tooltip: '${isFavorite ? 'Remove' : 'Add'} ${exercise.name} ${isFavorite ? 'from' : 'to'} favorites',
      isSelected: isFavorite,
      icon: const Icon(Icons.star_outline),
      selectedIcon: const Icon(Icons.star, color: Color(0xFFF5B301)),
      onPressed: () async {
        await StorageService.setFavorite(exercise.id, !isFavorite);
        await onChanged();
      },
    );
  }
}

/// Lets the user choose what they can train with. Null if cancelled.
Future<Set<Equipment>?> _askEquipment(BuildContext context, Set<Equipment> owned) {
  final chosen = {...owned};
  return showGlassDialog<Set<Equipment>>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => GlassDialog(
        title: const Text('What I have'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // body weight is always there
            for (final equipment in Equipment.values)
              if (equipment != Equipment.bodyWeight)
                FilterChip(
                  label: Text(equipment.label),
                  selected: chosen.contains(equipment),
                  onSelected: (selected) =>
                      setDialogState(() => selected ? chosen.add(equipment) : chosen.remove(equipment)),
                ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(chosen), child: const Text('Save')),
        ],
      ),
    ),
  );
}

/// Opens the library to look around, optionally with the exercises for one [muscle].
Future<void> openLibrary(BuildContext context, {String? muscle}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ExerciseLibraryPage(initialMuscle: muscle)));

/// Opens the library to pick an exercise.
Future<ExerciseInfo?> pickExercise(BuildContext context, {String? muscle}) => Navigator.of(context).push<ExerciseInfo>(
      MaterialPageRoute(builder: (_) => ExerciseLibraryPage(selecting: true, initialMuscle: muscle)),
    );

/// Lets the user replace [exercise] with one that trains the same muscles.
Future<ExerciseInfo?> pickReplacement(BuildContext context, ExerciseInfo exercise, ExerciseLibrary library) async {
  final alternatives = library.alternativesFor(exercise);
  if (alternatives.isEmpty) return pickExercise(context, muscle: exercise.muscle);
  var browse = false;
  final picked = await showGlassDialog<ExerciseInfo>(
    context: context,
    builder: (ctx) => GlassDialog(
      title: Text('Swap ${exercise.name}'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 380),
          for (final alternative in alternatives)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.swap_horiz),
              title: Text(alternative.name),
              subtitle: alternative.equipment == null ? null : Text(alternative.equipment!.label),
              onTap: () => Navigator.of(ctx).pop(alternative),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
        OutlinedButton(
          onPressed: () {
            browse = true;
            Navigator.of(ctx).pop();
          },
          child: Text('More for ${exercise.muscle.toLowerCase()}'),
        ),
      ],
    ),
  );
  if (!browse || !context.mounted) return picked;
  return pickExercise(context, muscle: exercise.muscle);
}

/// Creates or edits one of the user's own exercises and returns it once saved.
Future<ExerciseInfo?> showExerciseForm(
  BuildContext context,
  ExerciseLibrary library, {
  ExerciseInfo? existing,
  String name = '',
}) {
  return showGlassDialog<ExerciseInfo>(
    context: context,
    barrierDismissible: false, // a stray tap outside must not discard typed text
    builder: (_) => _ExerciseForm(library: library, existing: existing, name: name),
  );
}

class _ExerciseForm extends StatefulWidget {
  final ExerciseLibrary library;
  final ExerciseInfo? existing;
  final String name;

  const _ExerciseForm({required this.library, this.existing, required this.name});

  @override
  State<_ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<_ExerciseForm> {
  late final _name = TextEditingController(text: widget.existing?.name ?? widget.name);
  late final _muscle = TextEditingController(text: widget.existing?.muscle);
  late final _description = TextEditingController(text: widget.existing?.description);
  late final _video = TextEditingController(text: widget.existing?.videoUrl);
  late Equipment? _equipment = widget.existing?.equipment;
  late ExerciseKind _kind = widget.existing?.kind ?? ExerciseKind.weight;
  String? _nameError, _muscleError, _videoError;
  List<String> _usedNames = [];

  @override
  void initState() {
    super.initState();
    _loadUsedNames();
  }

  /// Exercises from the user's workouts that aren't in the library yet.
  Future<void> _loadUsedNames() async {
    final names = await StorageService.getUsedExerciseNames();
    if (mounted) setState(() => _usedNames = names.where((name) => widget.library.find(name) == null).toList());
  }

  @override
  void dispose() {
    for (final controller in [_name, _muscle, _description, _video]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// The link with https:// added if it was left out, or null if it isn't a web address.
  static String? _webAddress(String text) {
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    if (uri == null || !const {'http', 'https'}.contains(uri.scheme)) return null;
    return uri.host.contains('.') && !text.contains(' ') ? uri.toString() : null;
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final typedMuscle = _muscle.text.trim();
    final link = _video.text.trim();
    final videoUrl = link.isEmpty ? null : _webAddress(link);
    final sameName = widget.library.find(name);
    setState(() {
      _nameError = name.isEmpty
          ? 'Enter a name'
          : sameName != null && sameName.id != widget.existing?.id
              ? 'Already in the library'
              : null;
      _muscleError = typedMuscle.isEmpty ? 'Choose or type a muscle' : null;
      _videoError = link.isNotEmpty && videoUrl == null ? 'Enter a web address' : null;
    });
    if (_nameError != null || _muscleError != null || _videoError != null) return;

    final exercise = ExerciseInfo(
      id: widget.existing?.id ?? Exercise.create(name).id,
      name: name,
      // 'chest' joins the existing 'Chest' group
      muscle: widget.library.muscles.firstWhere(
        (muscle) => muscle.toLowerCase() == typedMuscle.toLowerCase(),
        orElse: () => typedMuscle,
      ),
      description: _description.text.trim(),
      videoUrl: videoUrl,
      equipment: _equipment,
      kind: _kind,
      isCustom: true,
    );
    await StorageService.saveCustomExercise(exercise);
    if (mounted) Navigator.of(context).pop(exercise);
  }

  @override
  Widget build(BuildContext context) {
    return GlassDialog(
      title: Text(widget.existing == null ? 'New exercise' : 'Edit exercise'),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 420),
          SuggestField(
            controller: _name,
            options: _usedNames,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Name', errorText: _nameError),
          ),
          const SizedBox(height: 10),
          SuggestField(
            controller: _muscle,
            options: widget.library.muscles,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Muscle', errorText: _muscleError),
          ),
          const SizedBox(height: 8),
          Text('Type any muscle or choose one:', style: TextStyle(color: context.palette.muted, fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final muscle in widget.library.muscles)
                ActionChip(
                  label: Text(muscle),
                  onPressed: () => setState(() {
                    _muscle.text = muscle;
                    _muscleError = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<ExerciseKind>(
            isExpanded: true,
            initialValue: _kind,
            decoration: const InputDecoration(labelText: 'What to log'),
            items: [
              for (final kind in ExerciseKind.values) DropdownMenuItem(value: kind, child: Text(kind.label)),
            ],
            onChanged: (kind) => _kind = kind!,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<Equipment?>(
            isExpanded: true,
            initialValue: _equipment,
            decoration: const InputDecoration(labelText: 'Equipment (optional)'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Not set')),
              for (final equipment in Equipment.values) DropdownMenuItem(value: equipment, child: Text(equipment.label)),
            ],
            onChanged: (equipment) => _equipment = equipment,
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _description,
            textCapitalization: TextCapitalization.sentences,
            minLines: 1,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _video,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: InputDecoration(labelText: 'Video link (optional)', errorText: _videoError),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
