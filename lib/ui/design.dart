import 'package:flutter/material.dart';

/// Midnight Court color tokens — a cohesive stadium-inspired dark palette.
abstract final class CourtsideColors {
  static const ink = Color(0xff0B101B);
  static const panel = Color(0xff131B2E);
  static const elevated = Color(0xff1B2640);
  static const border = Color(0xff253352);
  static const electric = Color(0xff2EE59D);
  static const onElectric = Color(0xff061912);
  static const amber = Color(0xffFFB84D);
  static const coral = Color(0xffFF6B7A);
  static const muted = Color(0xff94A3C0);
  static const chalk = Color(0xffF4F7FF);
}

// Convenient top-level aliases used across feature screens.
const ink = CourtsideColors.ink;
const panel = CourtsideColors.panel;
const elevated = CourtsideColors.elevated;
const borderSubtle = CourtsideColors.border;
const electric = CourtsideColors.electric;
const amber = CourtsideColors.amber;
const coral = CourtsideColors.coral;
const muted = CourtsideColors.muted;
const chalk = CourtsideColors.chalk;

/// High-contrast jersey color options for team identity.
class TeamColorOption {
  final String name;
  final int value;
  const TeamColorOption(this.name, this.value);
}

const teamPalette = [
  TeamColorOption('blue', 0xff6CA8FF),
  TeamColorOption('amber', 0xffFFB84D),
  TeamColorOption('rose', 0xffFF6B8B),
  TeamColorOption('violet', 0xffA78BFA),
  TeamColorOption('mint', 0xff2EE59D),
  TeamColorOption('slate', 0xff94A3B8),
];

ThemeData courtsideTheme() => ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: const ColorScheme.dark(
    primary: electric,
    onPrimary: CourtsideColors.onElectric,
    secondary: amber,
    onSecondary: ink,
    error: coral,
    onError: ink,
    surface: panel,
    onSurface: chalk,
    onSurfaceVariant: muted,
    outline: borderSubtle,
    outlineVariant: Color(0xff1E2A44),
    secondaryContainer: elevated,
    onSecondaryContainer: chalk,
  ),
  scaffoldBackgroundColor: ink,
  appBarTheme: const AppBarTheme(
    backgroundColor: ink,
    foregroundColor: chalk,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    elevation: 0,
    titleTextStyle: TextStyle(
      color: chalk,
      fontSize: 17,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.6,
    ),
  ),
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontSize: 14, height: 1.5, color: chalk),
    bodySmall: TextStyle(fontSize: 12, height: 1.4, color: muted),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      color: chalk,
    ),
    headlineSmall: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
      color: chalk,
    ),
    titleLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: chalk,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: chalk,
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: elevated.withValues(alpha: 0.65),
    labelStyle: const TextStyle(color: muted, fontWeight: FontWeight.w500),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: electric, width: 1.5),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 54),
      backgroundColor: electric,
      foregroundColor: CourtsideColors.onElectric,
      textStyle: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 48),
      foregroundColor: chalk,
      side: const BorderSide(color: borderSubtle),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
  segmentedButtonTheme: SegmentedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return electric.withValues(alpha: 0.18);
        }
        return elevated.withValues(alpha: 0.5);
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return electric;
        return muted;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return BorderSide(color: electric.withValues(alpha: 0.6));
        }
        return const BorderSide(color: borderSubtle);
      }),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      textStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
    ),
  ),
  cardTheme: CardThemeData(
    color: panel,
    elevation: 0,
    margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: borderSubtle),
    ),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: borderSubtle),
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: elevated,
    contentTextStyle: const TextStyle(color: chalk),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    behavior: SnackBarBehavior.floating,
  ),
  dividerTheme: const DividerThemeData(color: borderSubtle, thickness: 1),
);

/// A vector court illustration that stays crisp at every display density.
class CourtArt extends StatelessWidget {
  const CourtArt({super.key});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 2.2,
      child: CustomPaint(painter: _CourtPainter()),
    ),
  );
}

class _CourtPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 182);

    // Stadium spotlight glow
    final backdrop = Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.05, -0.25),
        radius: 1.05,
        colors: [Color(0xff1E335E), Color(0xff11192C), Color(0xff0C1220)],
      ).createShader(const Rect.fromLTWH(0, 0, 400, 182));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 400, 182), backdrop);

    Offset point(double x, double y) =>
        Offset(42 + x * 276 + y * 40, 152 - y * 108);

    // Outer court perimeter apron
    final floor = Path()..moveTo(point(0, 0).dx, point(0, 0).dy);
    for (final p in [point(1, 0), point(1, 1), point(0, 1)]) {
      floor.lineTo(p.dx, p.dy);
    }
    floor.close();

    // Floor gradient
    final floorPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff1D3258), Color(0xff152442)],
      ).createShader(const Rect.fromLTWH(40, 40, 320, 115));
    canvas.drawPath(floor, floorPaint);

    // Subtle front-zone highlight
    final frontZone = Path()
      ..moveTo(point(1 / 3, 0).dx, point(1 / 3, 0).dy)
      ..lineTo(point(2 / 3, 0).dx, point(2 / 3, 0).dy)
      ..lineTo(point(2 / 3, 1).dx, point(2 / 3, 1).dy)
      ..lineTo(point(1 / 3, 1).dx, point(1 / 3, 1).dy)
      ..close();
    canvas.drawPath(
      frontZone,
      Paint()..color = electric.withValues(alpha: 0.06),
    );

    // Court boundary lines
    canvas.drawPath(
      floor,
      Paint()
        ..color = electric.withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Attack lines (3m lines)
    for (final x in [1 / 3, 2 / 3]) {
      canvas.drawLine(
        point(x, 0),
        point(x, 1),
        Paint()
          ..color = electric.withValues(alpha: 0.42)
          ..strokeWidth = 1.1,
      );
    }

    // Center line beneath net
    final near = point(0.5, 0), far = point(0.5, 1);
    canvas.drawLine(
      near,
      far,
      Paint()
        ..color = chalk.withValues(alpha: 0.25)
        ..strokeWidth = 1,
    );

    // Net poles & top tape
    final pole = Paint()
      ..color = chalk.withValues(alpha: 0.85)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(near + const Offset(0, 7), near - const Offset(0, 44), pole);
    canvas.drawLine(far + const Offset(0, 2), far - const Offset(0, 44), pole);

    // Net mesh
    for (var i = 0; i <= 10; i++) {
      final p = Offset.lerp(near, far, i / 10)!;
      canvas.drawLine(
        p - const Offset(0, 18),
        p - const Offset(0, 40),
        Paint()
          ..color = electric.withValues(alpha: 0.35)
          ..strokeWidth = 0.8,
      );
    }
    for (final y in [18.0, 25.0, 32.0]) {
      canvas.drawLine(
        near - Offset(0, y),
        far - Offset(0, y),
        Paint()
          ..color = electric.withValues(alpha: 0.35)
          ..strokeWidth = 0.8,
      );
    }
    // Crisp white top tape
    canvas.drawLine(
      near - const Offset(0, 40),
      far - const Offset(0, 40),
      Paint()
        ..color = chalk
        ..strokeWidth = 2.2,
    );

    // Soft volleyball shadow on floor
    canvas.drawOval(
      const Rect.fromLTWH(268, 102, 34, 8),
      Paint()..color = ink.withValues(alpha: 0.55),
    );

    // Subtle warm halo behind volleyball
    canvas.drawCircle(
      const Offset(285, 68),
      26,
      Paint()
        ..shader = RadialGradient(
          colors: [amber.withValues(alpha: 0.24), amber.withValues(alpha: 0)],
        ).createShader(const Rect.fromLTWH(259, 42, 52, 52)),
    );

    // Volleyball body
    canvas.drawCircle(
      const Offset(285, 68),
      16,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffFFF0C9), amber, Color(0xffE58A28)],
        ).createShader(const Rect.fromLTWH(269, 52, 32, 32)),
    );

    // Volleyball seam arcs
    final seam = Paint()
      ..color = const Color(0xff8E531A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawArc(const Rect.fromLTWH(273, 52, 22, 32), -0.8, 2.7, false, seam);
    canvas.drawArc(const Rect.fromLTWH(269, 59, 32, 18), 0.1, 2.8, false, seam);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_CourtPainter oldDelegate) => false;
}

/// Consistent uppercase eyebrow label for grouping form and screen sections.
class SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  const SectionLabel(this.text, {super.key, this.color = muted});

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: TextStyle(
      color: color,
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 1.5,
    ),
  );
}

/// Compact pill badge with optional leading icon or status dot.
class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  final bool filled;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: filled ? color : color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(999),
      border: filled ? null : Border.all(color: color.withValues(alpha: 0.35)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 12, color: filled ? ink : color),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: filled ? ink : color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Elevated dark card with rounded corners and subtle border.
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: backgroundColor ?? panel,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: borderColor ?? borderSubtle),
    ),
    child: child,
  );
}

/// Navigation row card used on the Home screen.
class HomeLink extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final String? badge;
  final VoidCallback onTap;

  const HomeLink({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: borderSubtle),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: electric.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: electric.withValues(alpha: 0.25)),
                ),
                child: Icon(icon, color: electric, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: elevated,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right_rounded, color: muted, size: 20),
            ],
          ),
        ),
      ),
    ),
  );
}
