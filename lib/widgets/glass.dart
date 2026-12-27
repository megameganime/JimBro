import 'dart:math';
import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:jim_bro/logic/formats.dart';
import 'package:jim_bro/theme/theme.dart';

/// Page scaffold with the colored backdrop. Content scrolls behind the frosted app bar
/// and bottom bar, so bodies should use [glassPagePadding].
class GlassScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottomNavigationBar;

  const GlassScaffold({super.key, this.appBar, required this.body, this.bottomNavigationBar});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _BackdropPainter(context.palette)))),
        // panels in a BackdropGroup share one blur pass, which keeps scrolling cheap
        BackdropGroup(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            extendBodyBehindAppBar: true,
            appBar: appBar,
            body: body,
            bottomNavigationBar: bottomNavigationBar,
          ),
        ),
      ],
    );
  }
}

/// Padding that clears the app and bottom bars and centers content on wide screens.
/// Call it with a context from inside the scaffold body.
EdgeInsets glassPagePadding(BuildContext context, {double maxWidth = 1180}) {
  final insets = MediaQuery.paddingOf(context);
  final side = max(16.0, (MediaQuery.sizeOf(context).width - maxWidth) / 2);
  return EdgeInsets.fromLTRB(side + insets.left, insets.top + 16, side + insets.right, insets.bottom + 16);
}

class _BackdropPainter extends CustomPainter {
  final AppPalette palette;

  _BackdropPainter(this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = palette.bg);

    // sunset wash fading down from the top
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF4B2386).withValues(alpha: palette.glow * 0.55),
            const Color(0xFFE0337F).withValues(alpha: palette.glow * 0.3),
            const Color(0xFFFF7A4D).withValues(alpha: palette.glow * 0.12),
            palette.bg.withValues(alpha: 0),
          ],
          stops: const [0, 0.35, 0.6, 0.85],
        ).createShader(rect),
    );

    void disc(double x, double y, double radius, List<Color> colors) {
      final circle = Rect.fromCircle(center: Offset(size.width * x, size.height * y), radius: radius);
      canvas.drawOval(
        circle,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [for (final color in colors) color.withValues(alpha: palette.glow)],
          ).createShader(circle),
      );
    }

    final unit = sqrt(size.width * size.height);
    disc(0.88, 0.2, unit * 0.2, const [Color(0xFFFFC56E), Color(0xFFFF5C6E), Color(0xFFFF2E7E)]);
    disc(0.06, 0.5, unit * 0.24, const [Color(0xFF7A5CFF), Color(0xFF2F8CFF)]);
    disc(0.95, 0.86, unit * 0.22, const [Color(0xFF00C2A8), Color(0xFF2F8CFF)]);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.palette != palette;
}

/// Frosted app bar.
AppBar glassAppBar(BuildContext context, {required Widget title, Widget? leading, List<Widget>? actions}) {
  final narrowWithBack = MediaQuery.sizeOf(context).width < 360 && (ModalRoute.of(context)?.canPop ?? false);
  return AppBar(
    // shrink a title that doesn't fit next to the buttons instead of cutting it off
    title: FittedBox(fit: BoxFit.scaleDown, child: title),
    titleSpacing: narrowWithBack ? 0 : null,
    leading: leading,
    actions: actions,
    flexibleSpace: const GlassBar(edge: AxisDirection.down),
  );
}

/// Frosted strip behind the app bar or bottom navigation, with a hairline on [edge].
class GlassBar extends StatelessWidget {
  final AxisDirection edge;
  final Widget? child;

  const GlassBar({super.key, required this.edge, this.child});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final line = BorderSide(color: p.glassLine);
    final strip = DecoratedBox(
      decoration: BoxDecoration(
        color: p.nav,
        border: edge == AxisDirection.down ? Border(bottom: line) : Border(top: line),
      ),
      child: child ?? const SizedBox.expand(),
    );
    if (p.solid) return strip;
    return ClipRect(
      child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16), child: strip),
    );
  }
}

/// Lets pages bounce at their ends on Android too. Its usual stretching draws the page in a layer of
/// its own, where the glass can't blur the background.
class GlassScrollBehavior extends MaterialScrollBehavior {
  const GlassScrollBehavior();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => getPlatform(context) == TargetPlatform.android
      ? const BouncingScrollPhysics(parent: RangeMaintainingScrollPhysics())
      : super.getScrollPhysics(context);
}

/// Frosted glass panel.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(24);
    final panel = DecoratedBox(
      decoration: BoxDecoration(color: p.glass, borderRadius: radius, border: Border.all(color: p.glassLine)),
      child: Material(type: MaterialType.transparency, child: Padding(padding: padding, child: child)),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        // outer style keeps the shadow from showing through the translucent panel
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 24, blurStyle: BlurStyle.outer)],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: p.solid
            ? panel
            : BackdropFilter.grouped(filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22), child: panel),
      ),
    );
  }
}

/// Like [showDialog], but the page behind the dialog is blurred, or darker when the cards are solid.
Future<T?> showGlassDialog<T>({required BuildContext context, required WidgetBuilder builder, bool barrierDismissible = true}) {
  final solid = context.palette.solid;
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black.withValues(alpha: solid ? 0.6 : 0.35),
    builder: (ctx) => solid
        ? Builder(builder: builder)
        : BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Builder(builder: builder),
          ),
  );
}

/// Dialog that stays usable on small screens: title and content scroll together above the
/// buttons, and it moves closer to the screen edges when there is little height, for
/// example in landscape or while the keyboard is open.
class GlassDialog extends StatelessWidget {
  final Widget title;
  final Widget content;
  final List<Widget> actions;

  const GlassDialog({super.key, required this.title, required this.content, required this.actions});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = media.size.height - media.viewInsets.bottom;
    final compact = height < 420;
    final narrow = media.size.width < 360;
    final side = narrow ? 16.0 : 24.0;
    // no room to keep the buttons in view, so they scroll with the content
    final tiny = height < MediaQuery.textScalerOf(context).scale(140);
    return Padding(
      // The dialog's own padding follows the keyboard with a delay, which leaves the field
      // being typed in out of view.
      padding: media.viewInsets + EdgeInsets.symmetric(horizontal: narrow ? 10 : 20, vertical: compact ? 6 : 24),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeLeft: true,
        removeTop: true,
        removeRight: true,
        removeBottom: true,
        child: AlertDialog(
          scrollable: true,
          insetPadding: EdgeInsets.zero,
          titlePadding: EdgeInsets.fromLTRB(side, 24, side, 0),
          contentPadding: EdgeInsets.fromLTRB(side, 16, side, 24),
          actionsPadding: EdgeInsets.fromLTRB(side, compact ? 4 : 0, side, compact ? 8 : 24),
          title: title,
          // suggestions need to know where the keyboard is, or they open behind it
          content: MediaQuery(
            data: media,
            // the content keeps its place in the tree, so typing isn't interrupted when the keyboard opens
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                content,
                if (tiny)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: OverflowBar(
                      alignment: MainAxisAlignment.end,
                      overflowAlignment: OverflowBarAlignment.end,
                      spacing: 8,
                      children: actions,
                    ),
                  ),
              ],
            ),
          ),
          actions: tiny ? null : actions,
        ),
      ),
    );
  }
}

/// Icon at the start of a setting. There is none when the words need the room.
Widget? tileIcon(BuildContext context, IconData icon, {Color? color}) => _isNarrow(context) ? null : Icon(icon, color: color);

bool _isNarrow(BuildContext context) => MediaQuery.sizeOf(context).width < MediaQuery.textScalerOf(context).scale(240);

/// Settings below each other, with lines between them.
class TileList extends StatelessWidget {
  final List<Widget> tiles;

  const TileList(this.tiles, {super.key});

  @override
  Widget build(BuildContext context) {
    final column = Column(
      children: [
        for (final (i, tile) in tiles.indexed) ...[
          if (i > 0) const Divider(indent: 16, endIndent: 16),
          // screen readers read each setting on its own
          Semantics(container: true, child: tile),
        ],
      ],
    );
    // long words need the room
    return _isNarrow(context) ? ListTileTheme.merge(horizontalTitleGap: 6, child: column) : column;
  }
}

/// Shows a part of the settings on top of the page it belongs to.
Future<void> showSettingsDialog(BuildContext context, {required String title, required Widget tiles}) => showGlassDialog(
      context: context,
      builder: (ctx) => GlassDialog(
        title: Text(title),
        content: SizedBox(
          width: 440,
          child: ListTileTheme.merge(contentPadding: EdgeInsets.zero, child: tiles),
        ),
        actions: [ElevatedButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Done'))],
      ),
    );

/// Says that [name] was deleted and offers to bring it back, until the page of [context] closes.
void offerUndo(BuildContext context, String name, Future<void> Function() undo) => showUndo(context, 'Deleted $name', undo);

/// Says what was done and offers to [undo] it, until the page of [context] closes.
void showUndo(BuildContext context, String text, Future<void> Function() undo) {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  final message = messenger.showSnackBar(SnackBar(
    content: Text(text),
    persist: false,
    action: SnackBarAction(label: 'Undo', onPressed: undo),
  ));
  var isOpen = true;
  message.closed.then((_) => isOpen = false);
  // the page below wouldn't show what came back
  ModalRoute.of(context)?.popped.then((_) {
    if (isOpen) message.close();
  });
}

/// Row with a [day] that can be changed to any other day up to today.
class DayTile extends StatelessWidget {
  final DateTime day;
  final ValueChanged<DateTime> onChanged;

  const DayTile({super.key, required this.day, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Future<void> pick() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: day,
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
      );
      if (picked != null) onChanged(picked);
    }

    return ListTile(
      title: Text(Formats.date(day)),
      trailing: IconButton(tooltip: 'Pick date', icon: const Icon(Icons.calendar_today), onPressed: pick),
    );
  }
}

/// Two fields next to each other, or below each other when there is little room.
class FieldPair extends StatelessWidget {
  final Widget first;
  final Widget second;

  /// The least width of the screen for both next to each other.
  final double minWidth;

  const FieldPair(this.first, this.second, {super.key, this.minWidth = 340});

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.sizeOf(context).width < MediaQuery.textScalerOf(context).scale(minWidth);
    return stacked
        ? Column(children: [first, const SizedBox(height: 10), second])
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: first), const SizedBox(width: 10), Expanded(child: second)],
          );
  }
}

/// Height for a chart that is [normal] on a regular phone or larger screen, less on short ones.
double chartHeight(BuildContext context, double normal) =>
    min(normal, max(150, MediaQuery.sizeOf(context).height * normal / 760));

/// Paints [child] (text or an icon) with a gradient.
class GradientMask extends StatelessWidget {
  final Gradient gradient;
  final Widget child;

  const GradientMask({super.key, this.gradient = AppGradients.accent, required this.child});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(blendMode: BlendMode.srcIn, shaderCallback: gradient.createShader, child: child);
  }
}

class GradientText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Gradient? gradient;

  const GradientText(this.text, {super.key, required this.fontSize, this.gradient});

  @override
  Widget build(BuildContext context) {
    return GradientMask(
      gradient: gradient ?? AppGradients.accentText(context),
      child: Text(
        text,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold, letterSpacing: -fontSize * 0.03, color: Colors.white),
      ),
    );
  }
}

/// Small uppercase label above a heading or value.
class Eyebrow extends StatelessWidget {
  final String text;

  /// Whether it stands on the colored background instead of a card.
  final bool onBackdrop;

  const Eyebrow(this.text, {super.key, this.onBackdrop = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.9, color: onBackdrop ? context.palette.ink : context.palette.muted),
    );
  }
}

/// Card heading with an optional eyebrow above it.
class SectionTitle extends StatelessWidget {
  final String? eyebrow;
  final String title;

  const SectionTitle(this.title, {super.key, this.eyebrow});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null) ...[Eyebrow(eyebrow!), const SizedBox(height: 4)],
        Text(title, style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, letterSpacing: -0.5, color: context.palette.ink)),
      ],
    );
  }
}

/// Pill-shaped progress bar. The gradient spans the full track and is revealed up to
/// [value] (0 to 1). [segments] draws dividers, for example one segment per set.
class GradientBar extends StatelessWidget {
  final double value;
  final double height;
  final int segments;
  final String semanticLabel;

  const GradientBar({super.key, required this.value, required this.semanticLabel, this.height = 14, this.segments = 1});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      label: semanticLabel,
      value: '${(target * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, shown, _) => CustomPaint(
          size: Size(double.infinity, height),
          painter: _BarPainter(value: shown, segments: segments, track: p.track, divider: p.surface),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  final double value;
  final int segments;
  final Color track;
  final Color divider;

  _BarPainter({required this.value, required this.segments, required this.track, required this.divider});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.height / 2);
    canvas.clipRRect(RRect.fromRectAndRadius(rect, radius));
    canvas.drawRect(rect, Paint()..color = track);
    if (value > 0) {
      final fill = Rect.fromLTWH(0, 0, max(size.width * value, size.height), size.height);
      canvas.drawRRect(RRect.fromRectAndRadius(fill, radius), Paint()..shader = AppGradients.accent.createShader(rect));
    }
    final dividerPaint = Paint()
      ..color = divider
      ..strokeWidth = 2;
    for (var i = 1; i < segments; i++) {
      final x = size.width * i / segments;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), dividerPaint);
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value || old.segments != segments || old.track != track || old.divider != divider;
}

/// Gradient line with a soft fill underneath, shared by all charts.
LineChartBarData gradientChartLine(BuildContext context, List<FlSpot> spots, {bool showDots = true}) {
  final p = context.palette;
  return LineChartBarData(
    spots: spots,
    isCurved: true,
    preventCurveOverShooting: true,
    gradient: AppGradients.accent,
    barWidth: 4,
    isStrokeCapRound: true,
    dotData: FlDotData(
      show: showDots,
      getDotPainter: (spot, percent, bar, index) =>
          FlDotCirclePainter(radius: 4.5, color: p.surface, strokeWidth: 3, strokeColor: const Color(0xFF2F8CFF)),
    ),
    belowBarData: BarAreaData(
      show: true,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFF2F8CFF).withValues(alpha: 0.28), const Color(0xFF7A5CFF).withValues(alpha: 0)],
      ),
    ),
  );
}

/// Horizontal hairlines only. Pass the left axis [interval] when it is set explicitly.
FlGridData chartGrid(BuildContext context, {double? interval}) {
  final line = FlLine(color: context.palette.track, strokeWidth: 1);
  return FlGridData(drawVerticalLine: false, horizontalInterval: interval, getDrawingHorizontalLine: (_) => line);
}

/// Shown instead of a chart without data.
class EmptyChart extends StatelessWidget {
  const EmptyChart({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: chartHeight(context, 200) / 2,
        child: Center(child: Text('Nothing logged yet', style: TextStyle(color: context.palette.muted))),
      );
}

/// Axis label. Grows only a little with the system text size, because the space around a
/// chart is fixed.
class ChartLabel extends StatelessWidget {
  final String text;

  const ChartLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(color: context.palette.muted, fontSize: 10),
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
      );
}

/// Show every n-th of [count] date labels, so they don't run into each other.
int chartLabelStep(BuildContext context, int count) {
  final chartWidth = MediaQuery.sizeOf(context).width - 112; // page, card and left axis
  final labelWidth = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2).scale(32);
  return max(1, (count * labelWidth / max(chartWidth, 1)).ceil());
}
