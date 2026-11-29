import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../ui/design.dart';

/// Interactive 3D coin-flip widget for deciding first serve.
///
/// Renders a two-sided embossed sports coin in each team's jersey color,
/// tossing upward along a smooth arc while rotating in 3D perspective.
class CoinToss extends StatefulWidget {
  final List<String> names;
  final List<int> colors;
  final int selected;
  final bool haptics;
  final ValueChanged<int> onResult;
  final double size;

  const CoinToss({
    super.key,
    required this.names,
    required this.colors,
    required this.selected,
    required this.haptics,
    required this.onResult,
    this.size = 96,
  });

  @override
  State<CoinToss> createState() => _CoinTossState();
}

class _CoinTossState extends State<CoinToss>
    with SingleTickerProviderStateMixin {
  final _rng = math.Random();
  late final AnimationController _controller;

  double _startAngle = 0;
  double _endAngle = 0;
  int? _pendingWinner;
  bool _hasTossed = false;

  @override
  void initState() {
    super.initState();
    _startAngle = widget.selected == 0 ? 0 : math.pi;
    _endAngle = _startAngle;
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 900),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed && _pendingWinner != null) {
            final winner = _pendingWinner!;
            _pendingWinner = null;
            if (widget.haptics) HapticFeedback.mediumImpact();
            setState(() {
              _hasTossed = true;
              _startAngle = winner == 0 ? 0 : math.pi;
              _endAngle = _startAngle;
            });
            widget.onResult(winner);
          }
        });
  }

  @override
  void didUpdateWidget(covariant CoinToss oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync coin face if user manually picks a team while idle.
    if (!_controller.isAnimating && oldWidget.selected != widget.selected) {
      _startAngle = widget.selected == 0 ? 0 : math.pi;
      _endAngle = _startAngle;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toss() {
    if (_controller.isAnimating) return;
    final winner = _rng.nextInt(2);
    _pendingWinner = winner;
    if (widget.haptics) HapticFeedback.lightImpact();

    final currentFace = widget.selected == 0 ? 0.0 : math.pi;
    // Spin 3 full rotations, plus half a turn if switching faces.
    final fullSpins = 6 * math.pi;
    final flipDelta = (winner == widget.selected) ? 0.0 : math.pi;

    setState(() {
      _startAngle = currentFace;
      _endAngle = currentFace + fullSpins + flipDelta;
    });
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeTeam = widget.selected;
    final activeName = widget.names[activeTeam].trim().isEmpty
        ? 'Team ${activeTeam == 0 ? 'A' : 'B'}'
        : widget.names[activeTeam].trim();
    final activeColor = Color(widget.colors[activeTeam]);

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: 'Toss coin for first serve',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _toss,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                final spinT = Curves.easeOutCubic.transform(t);
                final angle = _startAngle + (_endAngle - _startAngle) * spinT;

                // Smooth parabolic lift upward while tossing
                final lift = _controller.isAnimating
                    ? math.sin(t * math.pi) * 32.0
                    : 0.0;
                final scale = _controller.isAnimating
                    ? 1.0 + math.sin(t * math.pi) * 0.14
                    : 1.0;

                // Determine which side faces the viewer
                final normalized = angle % (2 * math.pi);
                final showingBack =
                    normalized > (math.pi / 2) && normalized < (3 * math.pi / 2);
                final team = showingBack ? 1 : 0;

                // Shadow softens & narrows as coin rises
                final shadowScale = 1.0 - (lift / 90.0);
                final shadowAlpha =
                    (context.isDark ? 0.45 : 0.22) * (1.0 - lift / 55.0);

                return SizedBox(
                  width: widget.size + 44,
                  height: widget.size + 52,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      // Soft ground shadow
                      Positioned(
                        bottom: 4,
                        child: Transform.scale(
                          scale: shadowScale.clamp(0.45, 1.0),
                          child: Container(
                            width: widget.size * 0.78,
                            height: 12,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: Colors.black.withValues(
                                alpha: shadowAlpha.clamp(0.05, 0.5),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Tossed 3D coin
                      Positioned(
                        bottom: 14 + lift,
                        child: Transform.scale(
                          scale: scale,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0022)
                              ..rotateX(angle),
                            child: Transform(
                              alignment: Alignment.center,
                              // Flip back face vertically so its text reads right-side up
                              transform: showingBack
                                  ? (Matrix4.identity()..rotateX(math.pi))
                                  : Matrix4.identity(),
                              child: _CoinFace(
                                size: widget.size,
                                code: team == 0 ? 'A' : 'B',
                                label: widget.names[team],
                                color: Color(widget.colors[team]),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              _controller.isAnimating
                  ? 'Tossing...'
                  : _hasTossed
                  ? '$activeName wins the toss'
                  : 'Tap coin to toss',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _controller.isAnimating
                    ? p.textMuted
                    : _hasTossed
                    ? activeColor
                    : p.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoinFace extends StatelessWidget {
  final double size;
  final String code;
  final String label;
  final Color color;

  const _CoinFace({
    required this.size,
    required this.code,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final rimLight = Color.lerp(color, Colors.white, 0.45)!;
    final rimDark = Color.lerp(color, Colors.black, 0.25)!;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [rimLight, color, rimDark],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(5),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.55),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  code,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label.trim().isEmpty ? 'Team $code' : label.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
