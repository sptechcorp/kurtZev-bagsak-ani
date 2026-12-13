import 'dart:async';

import 'package:flutter/material.dart';

import '../localization/l10n.dart';
import '../services/read_aloud/read_aloud_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'guide_progress.dart';
import 'tour_target.dart';

/// Opens the screen a step explains. Never awaits the pushed route.
typedef GuideOpen = FutureOr<void> Function(NavigatorState nav);

class GuideStep {
  const GuideStep({
    required this.text,
    this.clipId,
    this.target,
    this.fallback = const [],
    this.keepExample = false,
    this.screen,
    this.open,
    this.example,
    this.irreversible = false,
  });

  /// The plain-words label, in the app's language.
  final String Function() text;

  /// Recorded voice clip id (`assets/voice/<lang>/<clipId>.mp3`).
  final String? clipId;

  /// The [TourTarget] id to light up. When it is not on screen (an empty list),
  /// the [example] card is shown instead.
  final String? target;

  /// Tried in order when [target] is not on screen (for example an empty
  /// list): the step still points at something real.
  final List<String> fallback;

  /// Shows the [example] card next to the lit-up part (a step about a later
  /// screen, pointed at where it starts).
  final bool keepExample;

  /// Steps with the same screen share one navigation; null = where the guide started.
  final String? screen;
  final GuideOpen? open;
  final Widget Function(BuildContext context)? example;

  /// A button that sends, pays or records: lit up, never pressed.
  final bool irreversible;
}

class Guide {
  const Guide({required this.id, required this.role, required this.title, required this.icon, required this.steps});

  final String id;
  final String role; // buyer | farmer | own_vehicle
  final String Function() title;
  final IconData icon;
  final List<GuideStep> steps;
}

/// The part the current step lights up (tests only).
@visibleForTesting
Rect? debugGuideHole;

OverlayEntry? _activeGuideEntry;
OverlayState? _activeGuideOverlay;

/// Starts a guide over whatever is on screen. Completes when it is closed.
Future<void> startGuide(
  BuildContext context,
  Guide guide, {
  GuideProgress? progress,
  void Function(String text)? speak,
  Duration settle = const Duration(milliseconds: 450),
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  if (_activeGuideEntry != null && _activeGuideOverlay == overlay && overlay.mounted) {
    return Future<void>.value();
  }
  final nav = Navigator.of(context);
  final start = ModalRoute.of(context);
  final done = Completer<void>();
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => GuideOverlay(
      guide: guide,
      navigator: nav,
      startRoute: start,
      progress: progress ?? guideProgress,
      speak: speak,
      settle: settle,
      onClose: () {
        if (_activeGuideEntry == entry) {
          _activeGuideEntry = null;
          _activeGuideOverlay = null;
        }
        if (entry.mounted) entry.remove();
        if (!done.isCompleted) done.complete();
      },
      onDisposed: () {
        if (_activeGuideEntry == entry) {
          _activeGuideEntry = null;
          _activeGuideOverlay = null;
        }
      },
    ),
  );
  _activeGuideEntry = entry;
  _activeGuideOverlay = overlay;
  overlay.insert(entry);
  return done.future;
}

class GuideOverlay extends StatefulWidget {
  const GuideOverlay({
    super.key,
    required this.guide,
    required this.navigator,
    required this.startRoute,
    required this.progress,
    required this.onClose,
    this.onDisposed,
    this.speak,
    this.settle = const Duration(milliseconds: 450),
  });

  final Guide guide;
  final NavigatorState navigator;
  final Route<dynamic>? startRoute;
  final GuideProgress progress;
  final VoidCallback onClose;
  final VoidCallback? onDisposed;
  final void Function(String text)? speak;
  final Duration settle;

  @override
  State<GuideOverlay> createState() => _GuideOverlayState();
}

class _GuideOverlayState extends State<GuideOverlay> {
  int _index = 0;
  Rect? _hole;

  /// The step's own target was missing and a fallback is lit instead.
  bool _onFallback = false;
  bool _moving = true;
  String? _screen;
  int _gen = 0;

  List<GuideStep> get _steps => widget.guide.steps;
  int get _total => _steps.length + 1; // + "Done!"
  bool get _isDoneStep => _index >= _steps.length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _go(0));
  }

  @override
  void dispose() {
    _gen++;
    readAloud.stop();
    widget.onDisposed?.call();
    super.dispose();
  }

  void _toStart() {
    final start = widget.startRoute;
    if (start != null && start.isActive) {
      widget.navigator.popUntil((r) => r == start);
    }
  }

  Future<void> _go(int i) async {
    final gen = ++_gen;
    readAloud.stop();
    setState(() {
      _moving = true;
      _index = i;
      _hole = null;
    });
    if (i >= _steps.length) {
      setState(() => _moving = false);
      return;
    }
    final step = _steps[i];
    if (step.screen != _screen) {
      _toStart();
      _screen = step.screen;
      if (step.open != null) {
        // A step may load something first (the farmer's first product). Never wait
        // longer than 3 seconds, so a pushed route's own future cannot hold the guide.
        await Future.any([
          Future.sync(() => step.open!(widget.navigator)),
          Future<void>.delayed(const Duration(seconds: 3)),
        ]);
      }
      await Future<void>.delayed(widget.settle);
    }
    Rect? rect;
    var litIndex = -1;
    final ids = [?step.target, ...step.fallback];
    for (final (n, id) in ids.indexed) {
      // Screens load their data: look for the main target for up to 2
      // seconds; by then a fallback is already laid out.
      final maxTries = n == 0 ? 20 : 3;
      for (var tries = 0; tries < maxTries && gen == _gen; tries++) {
        final ctx = TourTargets.contextOf(id);
        if (ctx != null && ctx.mounted) {
          try {
            await Scrollable.ensureVisible(ctx, alignment: 0.35, duration: const Duration(milliseconds: 200));
          } catch (_) {}
          await Future<void>.delayed(const Duration(milliseconds: 50));
          rect = TourTargets.rectOf(id);
          if (rect != null) {
            litIndex = n;
            break;
          }
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      if (rect != null || gen != _gen) break;
    }
    if (!mounted || gen != _gen) return;
    setState(() {
      _hole = rect;
      _onFallback = litIndex > 0 || (litIndex == 0 && step.target == null);
      debugGuideHole = rect;
      _moving = false;
    });
  }

  Future<void> _close({required bool finished}) async {
    _gen++;
    readAloud.stop();
    if (finished) {
      await widget.progress.markDone(widget.guide.id);
    } else {
      await widget.progress.markLater(widget.guide.role);
    }
    if (_screen != null) _toStart();
    widget.onClose();
  }

  String get _text => _isDoneStep ? l10n.guideDone : _steps[_index].text();

  String? get _clipId => _isDoneStep ? 'guide.done' : _steps[_index].clipId;

  void _readAloud() {
    final say = widget.speak;
    if (say != null) {
      say(_text);
      return;
    }
    final id = _clipId;
    if (id != null) {
      readAloud.speak([PhrasePart(id, (_) => _text)]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final hole = _hole;
    final cardOnTop = hole != null && hole.center.dy > size.height / 2;
    final step = _isDoneStep ? null : _steps[_index];
    final showExample = step?.example != null && (step!.keepExample || hole == null || _onFallback) && !_moving;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Every tap is caught here: nothing under the guide is ever pressed.
          Positioned.fill(
            child: GestureDetector(
              key: const Key('guide-barrier'),
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: CustomPaint(
                painter: _HolePainter(
                  hole,
                  AppColors.shadow.withValues(alpha: AppColors.isDark ? 0.78 : 0.64),
                  AppColors.brightAccent,
                ),
              ),
            ),
          ),
          if (_moving)
            Center(
              child: Material(
                color: AppColors.surface,
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  side: BorderSide(color: AppColors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.md),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ),
            )
          else
            Align(
              alignment: cardOnTop ? Alignment.topCenter : Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.md),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 520, maxHeight: size.height * 0.6),
                    child: _card(context, step, showExample),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, GuideStep? step, bool showExample) {
    final progressValue = (_index + 1) / _total;
    return Material(
      key: const Key('guide-card'),
      color: AppColors.surface,
      elevation: 10,
      shadowColor: AppColors.shadow.withValues(alpha: 0.28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(color: AppColors.border),
      ),
      // The buttons stay in view; only the words and the example scroll (large text).
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                key: const Key('guide-progress'),
                value: progressValue,
                minHeight: 5,
                backgroundColor: AppColors.elevatedSurface,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.elevatedSurface,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            l10n.guideStepOf('${_index + 1}', '$_total'),
                            key: const Key('guide-step-count'),
                            style: TextStyle(
                              color: AppColors.primaryGreen,
                              fontWeight: FontWeight.w700,
                              fontSize: AppTextSize.small,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (widget.speak != null || (readAloud.enabled && readAloud.hasVoiceForCurrentLanguage))
                          IconButton(
                            key: const Key('guide-read-aloud'),
                            tooltip: l10n.readAloud,
                            iconSize: 26,
                            color: AppColors.primaryGreen,
                            icon: const Icon(Icons.volume_up_rounded),
                            onPressed: _readAloud,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isDoneStep) ...[
                          Padding(
                            padding: const EdgeInsets.only(top: 2, right: AppSpace.sm),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.success,
                              size: 28,
                            ),
                          ),
                        ],
                        Expanded(
                          child: Text(
                            _text,
                            key: const Key('guide-text'),
                            style: TextStyle(
                              fontSize: AppTextSize.headline,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryText,
                              height: 1.25,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (step?.irreversible ?? false) ...[
                      const SizedBox(height: AppSpace.sm),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.shield_outlined, size: 18, color: AppColors.primaryGreen),
                          const SizedBox(width: AppSpace.xs),
                          Expanded(
                            child: Text(
                              l10n.guideWeWontPress,
                              style: TextStyle(color: AppColors.secondaryText),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (showExample) ...[
                      const SizedBox(height: AppSpace.md),
                      Container(
                        key: const Key('guide-example'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpace.md),
                        decoration: BoxDecoration(
                          color: AppColors.elevatedSurface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.guideExample.toUpperCase(),
                              style: TextStyle(
                                fontSize: AppTextSize.caption,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            step!.example!(context),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSpace.sm,
              runSpacing: AppSpace.xs,
              children: [
                if (!_isDoneStep)
                  TextButton(
                    key: const Key('guide-skip'),
                    onPressed: () => _close(finished: false),
                    style: TextButton.styleFrom(foregroundColor: AppColors.secondaryText),
                    child: Text(l10n.guideSkip),
                  ),
                if (_index > 0)
                  OutlinedButton(
                    key: const Key('guide-back'),
                    onPressed: () => _go(_index - 1),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: BorderSide(color: AppColors.primaryGreen, width: 1.5),
                    ),
                    child: Text(l10n.back),
                  ),
                if (_isDoneStep)
                  ElevatedButton(
                    key: const Key('guide-finish'),
                    onPressed: () => _close(finished: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: AppColors.onPrimary,
                    ),
                    child: Text(l10n.guideFinish),
                  )
                else
                  ElevatedButton(
                    key: const Key('guide-next'),
                    onPressed: () => _go(_index + 1),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: AppColors.onPrimary,
                    ),
                    child: Text(l10n.next),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  _HolePainter(this.hole, this.color, this.ring);

  final Rect? hole;
  final Color color;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    RRect? r;
    if (hole != null) {
      r = RRect.fromRectAndRadius(hole!.inflate(6), const Radius.circular(14));
      path
        ..addRRect(r)
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
    if (r != null) {
      canvas.drawRRect(
        r.inflate(2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..color = ring.withValues(alpha: 0.30),
      );
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(_HolePainter old) => old.hole != hole || old.color != color || old.ring != ring;
}
