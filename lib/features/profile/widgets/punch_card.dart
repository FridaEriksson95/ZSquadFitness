import 'package:flutter/material.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/shared/ui/theme/app_assets.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';

/// Punched slots on the card currently in use; an empty card counts as full
int punchedSlots(int clips) => clips <= 0 ? 10 : 10 - ((clips - 1) % 10 + 1);

/// The Z Squad 10-card. When clips have gone down since [seenClips], the new
/// punches are animated once the card is on screen and [onSeen] is called.
class PunchCard extends StatefulWidget {
  final int clips;
  final int? seenClips;
  final ValueChanged<int>? onSeen;

  const PunchCard({
    super.key,
    required this.clips,
    this.seenClips,
    this.onSeen,
  });

  @override
  State<PunchCard> createState() => _PunchCardState();
}

// Positions from the printed card, which is 336 x 192
const double _cardWidth = 336;
const double _cardHeight = 192;
const List<double> _slotCentersX = [35, 103, 171, 238, 306];
const double _slotHeight = 60;
const double _slotWidth = 43;
const double _bottomRowTop = 124;

class _PunchCardState extends State<PunchCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _punch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );
  late int _shownPunched;
  int? _animatingSlot;
  bool _pending = false;
  bool _running = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(PunchCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clips != widget.clips ||
        oldWidget.seenClips != widget.seenClips) {
      if (!_running) _prepare();
      _maybeStart();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeStart();
  }

  void _maybeStart() {
    if (_pending && TickerMode.valuesOf(context).enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  void _prepare() {
    final seen = widget.seenClips;
    if (seen != null && widget.clips < seen) {
      _shownPunched = punchedSlots(seen);
      _pending = true;
    } else {
      _shownPunched = punchedSlots(widget.clips);
      _pending = false;
      if (seen != widget.clips) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => widget.onSeen?.call(widget.clips),
        );
      }
    }
  }

  Future<void> _start() async {
    if (_running || !_pending || !mounted) return;
    _running = true;
    _pending = false;
    final target = punchedSlots(widget.clips);
    // A new card was started: finish punching the old one first
    final last = target > _shownPunched ? target : 10;

    await Future.delayed(const Duration(milliseconds: 500));
    for (var slot = _shownPunched; slot < last && mounted; slot++) {
      setState(() => _animatingSlot = slot);
      await _punch.forward(from: 0);
      if (!mounted) return;
      setState(() {
        _shownPunched = slot + 1;
        _animatingSlot = null;
      });
    }
    if (last != target && mounted) {
      await Future.delayed(const Duration(milliseconds: 900));
      if (mounted) {
        setState(() {
          _shownPunched = target;
          _generation++;
        });
      }
    }
    _running = false;
    widget.onSeen?.call(widget.clips);
  }

  @override
  void dispose() {
    _punch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _cardWidth / _cardHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final s = constraints.maxWidth / _cardWidth;
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: Container(
              key: ValueKey(_generation),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(14 * s),
                border: Border.all(
                  color: AppColors.neonGreen.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonGreen.withValues(alpha: 0.18),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 92 * s,
                    top: 36 * s,
                    width: 158 * s,
                    height: 94 * s,
                    child: Image.asset(
                      AppAssets.cardPhoto,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                  _label(s, centerX: 47),
                  _label(s, centerX: 290),
                  for (var i = 0; i < 10; i++) _slot(i, s),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _label(double s, {required double centerX}) {
    return Positioned(
      left: (centerX - 40) * s,
      width: 80 * s,
      top: 66 * s,
      child: Text(
        AppStrings.tenCardLabel,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Geist',
          fontSize: 19 * s,
          height: 1.15,
          letterSpacing: 3 * s,
          color: const Color(0xFFD9FFB0),
          shadows: [
            Shadow(color: AppColors.neonGreen, blurRadius: 6 * s),
            Shadow(color: AppColors.neonGreen, blurRadius: 14 * s),
          ],
        ),
      ),
    );
  }

  Widget _slot(int index, double s) {
    final column = index % 5;
    final top = index < 5 ? 0.0 : _bottomRowTop;
    final punched = index < _shownPunched;
    final animating = index == _animatingSlot;

    final logo = Image.asset(
      AppAssets.cardLogo,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    return Positioned(
      left: (_slotCentersX[column] - _slotWidth / 2) * s,
      top: top * s,
      width: _slotWidth * s,
      height: _slotHeight * s,
      child: animating
          ? AnimatedBuilder(
              animation: _punch,
              builder: (context, _) =>
                  _punchedLogo(logo, s, progress: _punch.value),
            )
          : punched
          ? _punchedLogo(logo, s, progress: 1)
          : logo,
    );
  }

  /// Darkens the logo and cuts a hole through the heart; [progress] 0..1
  Widget _punchedLogo(Widget logo, double s, {required double progress}) {
    final hole = Curves.elasticOut.transform((progress * 1.3).clamp(0.0, 1.0));
    final dim = 1 - 0.6 * Curves.easeOut.transform(progress);
    final flash = progress < 0.5 ? 1 - progress * 2 : 0.0;
    final holeSize = 20 * s;

    return Stack(
      clipBehavior: Clip.none,
      alignment: const Alignment(-0.1, 0.05),
      children: [
        Positioned.fill(
          child: ColorFiltered(
            colorFilter: ColorFilter.matrix([
              dim, 0, 0, 0, 0, //
              0, dim, 0, 0, 0, //
              0, 0, dim, 0, 0, //
              0, 0, 0, 1, 0, //
            ]),
            child: logo,
          ),
        ),
        if (flash > 0)
          Container(
            width: holeSize * (1 + 1.6 * (1 - flash)),
            height: holeSize * (1 + 1.6 * (1 - flash)),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.neonPink.withValues(alpha: flash),
                width: 2 * s,
              ),
            ),
          ),
        Transform.scale(
          scale: hole,
          child: Container(
            width: holeSize,
            height: holeSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black,
              border: Border.all(color: AppColors.neonPink, width: 1.5 * s),
              boxShadow: [
                BoxShadow(
                  color: AppColors.neonPink.withValues(alpha: 0.6),
                  blurRadius: 6 * s,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
