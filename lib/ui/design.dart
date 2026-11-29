import 'package:flutter/material.dart';

/// Semantic blueish palette exposed via [ThemeExtension] for clean
/// Light and Dark mode support across every screen.
@immutable
class CourtsidePalette extends ThemeExtension<CourtsidePalette> {
  final Color background;
  final Color surface;
  final Color surfaceSubtle;
  final Color hairline;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color textPrimary;
  final Color textMuted;
  final Color warning;
  final Color danger;

  const CourtsidePalette({
    required this.background,
    required this.surface,
    required this.surfaceSubtle,
    required this.hairline,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.textPrimary,
    required this.textMuted,
    required this.warning,
    required this.danger,
  });

  static const light = CourtsidePalette(
    background: Color(0xffF3F6FB),
    surface: Color(0xffFFFFFF),
    surfaceSubtle: Color(0xffE7EFFB),
    hairline: Color(0xffD8E2F0),
    primary: Color(0xff2563EB),
    onPrimary: Color(0xffFFFFFF),
    primarySoft: Color(0xffEAF1FF),
    textPrimary: Color(0xff0F172A),
    textMuted: Color(0xff5B6B82),
    warning: Color(0xffD97706),
    danger: Color(0xffDC2626),
  );

  static const dark = CourtsidePalette(
    background: Color(0xff0E1525),
    surface: Color(0xff162033),
    surfaceSubtle: Color(0xff1E2D47),
    hairline: Color(0xff263652),
    primary: Color(0xff3B82F6),
    onPrimary: Color(0xffFFFFFF),
    primarySoft: Color(0xff1B2F52),
    textPrimary: Color(0xffF1F5FA),
    textMuted: Color(0xff8FA2BE),
    warning: Color(0xffF5B041),
    danger: Color(0xffF06464),
  );

  @override
  CourtsidePalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSubtle,
    Color? hairline,
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? textPrimary,
    Color? textMuted,
    Color? warning,
    Color? danger,
  }) => CourtsidePalette(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
    hairline: hairline ?? this.hairline,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primarySoft: primarySoft ?? this.primarySoft,
    textPrimary: textPrimary ?? this.textPrimary,
    textMuted: textMuted ?? this.textMuted,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
  );

  @override
  CourtsidePalette lerp(ThemeExtension<CourtsidePalette>? other, double t) {
    if (other is! CourtsidePalette) return this;
    return CourtsidePalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension CourtsideThemeContext on BuildContext {
  CourtsidePalette get palette =>
      Theme.of(this).extension<CourtsidePalette>() ?? CourtsidePalette.dark;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

/// Clean jersey colors that stay readable on both Light and Dark courts.
class TeamColorOption {
  final String name;
  final int value;
  const TeamColorOption(this.name, this.value);
}

const teamPalette = [
  TeamColorOption('blue', 0xff2563EB),
  TeamColorOption('red', 0xffE5484D),
  TeamColorOption('amber', 0xffE59A1A),
  TeamColorOption('teal', 0xff0D9488),
  TeamColorOption('indigo', 0xff6366F1),
  TeamColorOption('slate', 0xff64748B),
];

ThemeData _buildTheme(Brightness brightness, CourtsidePalette p) {
  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.primary,
    onPrimary: p.onPrimary,
    secondary: p.warning,
    onSecondary: Colors.white,
    error: p.danger,
    onError: Colors.white,
    surface: p.surface,
    onSurface: p.textPrimary,
    onSurfaceVariant: p.textMuted,
    outline: p.hairline,
    outlineVariant: p.hairline,
    secondaryContainer: p.surfaceSubtle,
    onSecondaryContainer: p.textPrimary,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [p],
    scaffoldBackgroundColor: p.background,
    appBarTheme: AppBarTheme(
      backgroundColor: p.background,
      foregroundColor: p.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: p.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    textTheme: TextTheme(
      bodyMedium: TextStyle(fontSize: 15, height: 1.45, color: p.textPrimary),
      bodySmall: TextStyle(fontSize: 13, height: 1.4, color: p.textMuted),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: p.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: p.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: p.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: p.textPrimary,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      labelStyle: TextStyle(color: p.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.primary, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: p.textPrimary,
        side: BorderSide(color: p.hairline),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.primary,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primarySoft;
          return p.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.primary;
          return p.textMuted;
        }),
        side: WidgetStateProperty.all(BorderSide(color: p.hairline)),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.hairline),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: p.hairline),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.hairline),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.textPrimary,
      contentTextStyle: TextStyle(color: p.background),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      behavior: SnackBarBehavior.floating,
    ),
    dividerTheme: DividerThemeData(color: p.hairline, thickness: 1, space: 1),
  );
}

ThemeData courtsideLightTheme() =>
    _buildTheme(Brightness.light, CourtsidePalette.light);

ThemeData courtsideDarkTheme() =>
    _buildTheme(Brightness.dark, CourtsidePalette.dark);

/// Clean grouped card that adapts automatically to Light and Dark themes.
class GroupedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GroupedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.hairline),
      ),
      child: child,
    );
  }
}

/// Simple, crisp vector volleyball court illustration that adapts to Light & Dark modes.
class CourtArt extends StatelessWidget {
  const CourtArt({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AspectRatio(
      aspectRatio: 2.35,
      child: CustomPaint(painter: _CourtPainter(isDark: context.isDark)),
    ),
  );
}

class _CourtPainter extends CustomPainter {
  final bool isDark;
  const _CourtPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 170);

    // Soft blueish backdrop
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xff1A2B4B), Color(0xff111B2E)]
            : const [Color(0xffDCEBFF), Color(0xffEEF5FF)],
      ).createShader(const Rect.fromLTWH(0, 0, 400, 170));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 400, 170), bgPaint);

    Offset point(double x, double y) =>
        Offset(46 + x * 272 + y * 36, 144 - y * 98);

    final floor = Path()..moveTo(point(0, 0).dx, point(0, 0).dy);
    for (final pt in [point(1, 0), point(1, 1), point(0, 1)]) {
      floor.lineTo(pt.dx, pt.dy);
    }
    floor.close();

    // Court surface
    canvas.drawPath(
      floor,
      Paint()
        ..color = isDark
            ? const Color(0xff233B66)
            : const Color(0xff2F6FED),
    );

    // Subtle front-zone tint
    final frontZone = Path()
      ..moveTo(point(1 / 3, 0).dx, point(1 / 3, 0).dy)
      ..lineTo(point(2 / 3, 0).dx, point(2 / 3, 0).dy)
      ..lineTo(point(2 / 3, 1).dx, point(2 / 3, 1).dy)
      ..lineTo(point(1 / 3, 1).dx, point(1 / 3, 1).dy)
      ..close();
    canvas.drawPath(
      frontZone,
      Paint()
        ..color = isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.white.withValues(alpha: 0.12),
    );

    // Crisp court boundary & attack lines
    final lineColor = isDark
        ? const Color(0xff93C5FD)
        : Colors.white.withValues(alpha: 0.92);
    canvas.drawPath(
      floor,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    for (final x in [1 / 3, 2 / 3]) {
      canvas.drawLine(
        point(x, 0),
        point(x, 1),
        Paint()
          ..color = lineColor.withValues(alpha: 0.6)
          ..strokeWidth = 1.1,
      );
    }

    // Net & posts
    final near = point(0.5, 0), far = point(0.5, 1);
    final postPaint = Paint()
      ..color = isDark ? const Color(0xffE2ECFF) : const Color(0xff1E3A8A)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      near + const Offset(0, 6),
      near - const Offset(0, 40),
      postPaint,
    );
    canvas.drawLine(
      far + const Offset(0, 2),
      far - const Offset(0, 40),
      postPaint,
    );

    final meshColor = isDark
        ? Colors.white.withValues(alpha: 0.3)
        : Colors.white.withValues(alpha: 0.65);
    for (var i = 0; i <= 8; i++) {
      final p = Offset.lerp(near, far, i / 8)!;
      canvas.drawLine(
        p - const Offset(0, 16),
        p - const Offset(0, 37),
        Paint()
          ..color = meshColor
          ..strokeWidth = 0.8,
      );
    }
    for (final y in [16.0, 23.0, 30.0]) {
      canvas.drawLine(
        near - Offset(0, y),
        far - Offset(0, y),
        Paint()
          ..color = meshColor
          ..strokeWidth = 0.8,
      );
    }
    // White top tape
    canvas.drawLine(
      near - const Offset(0, 37),
      far - const Offset(0, 37),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.2,
    );

    // Ball shadow & volleyball
    canvas.drawOval(
      const Rect.fromLTWH(266, 98, 32, 7),
      Paint()
        ..color = isDark
            ? Colors.black.withValues(alpha: 0.45)
            : const Color(0xff1E3A8A).withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      const Offset(282, 65),
      15,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xffFFF3C4), Color(0xffFBBF24), Color(0xffD97706)],
        ).createShader(const Rect.fromLTWH(267, 50, 30, 30)),
    );
    final seam = Paint()
      ..color = const Color(0xff92400E).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawArc(
      const Rect.fromLTWH(271, 50, 20, 30),
      -0.8,
      2.7,
      false,
      seam,
    );
    canvas.drawArc(
      const Rect.fromLTWH(267, 57, 30, 16),
      0.1,
      2.8,
      false,
      seam,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_CourtPainter oldDelegate) => oldDelegate.isDark != isDark;
}
