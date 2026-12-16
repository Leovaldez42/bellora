import 'package:material_ui/material_ui.dart';

/// Tokens from the Bellora design proposal, Section 7.2.
///
/// Wine and rose are accents. Gold is decorative on light backgrounds and
/// must not be used for text there. [goldText] is the readable gold.
class BelloraColors extends ThemeExtension<BelloraColors> {
  const BelloraColors({
    required this.bg,
    required this.surface,
    required this.surfaceWarm,
    required this.hairline,
    required this.controlOutline,
    required this.accent,
    required this.accentTint,
    required this.accentBorder,
    required this.gold,
    required this.goldText,
    required this.text,
    required this.textSecondary,
    required this.success,
    required this.error,
    required this.warning,
    required this.info,
  });

  final Color bg;
  final Color surface;
  final Color surfaceWarm;
  final Color hairline;
  final Color controlOutline;
  final Color accent;
  final Color accentTint;
  final Color accentBorder;
  final Color gold;
  final Color goldText;
  final Color text;
  final Color textSecondary;
  final Color success;
  final Color error;
  final Color warning;
  final Color info;

  static const light = BelloraColors(
    bg: Color(0xFFFBF8F3),
    surface: Color(0xFFFFFEFC),
    surfaceWarm: Color(0xFFF4EFE7),
    hairline: Color(0xFFE7E0D5),
    controlOutline: Color(0xFF8F847C),
    accent: Color(0xFF5E2535),
    accentTint: Color(0xFFF5ECEE),
    accentBorder: Color(0xFFCDB9BC),
    gold: Color(0xFFB49A6E),
    goldText: Color(0xFF7A6033),
    text: Color(0xFF2B2422),
    textSecondary: Color(0xFF6A5F5B),
    success: Color(0xFF3D6A53),
    error: Color(0xFF9B3535),
    warning: Color(0xFF8A4F00),
    info: Color(0xFF2F5D7C),
  );

  static const dark = BelloraColors(
    bg: Color(0xFF171214),
    surface: Color(0xFF1F191B),
    surfaceWarm: Color(0xFF241D20),
    hairline: Color(0xFF352C30),
    controlOutline: Color(0xFF7D7176),
    accent: Color(0xFFD2A1AE),
    accentTint: Color(0xFF2B1D23),
    accentBorder: Color(0xFF6B5259),
    gold: Color(0xFFBFA474),
    goldText: Color(0xFFC7AD80),
    text: Color(0xFFEEE6DF),
    textSecondary: Color(0xFFB2A6A2),
    success: Color(0xFF88B89E),
    error: Color(0xFFE49C9C),
    warning: Color(0xFFE0A458),
    info: Color(0xFF8DB8D6),
  );

  static BelloraColors of(BuildContext context) {
    final colors = Theme.of(context).extension<BelloraColors>();
    assert(colors != null, 'BelloraColors is missing from the theme.');
    return colors ?? light;
  }

  @override
  BelloraColors copyWith({
    Color? bg,
    Color? surface,
    Color? surfaceWarm,
    Color? hairline,
    Color? controlOutline,
    Color? accent,
    Color? accentTint,
    Color? accentBorder,
    Color? gold,
    Color? goldText,
    Color? text,
    Color? textSecondary,
    Color? success,
    Color? error,
    Color? warning,
    Color? info,
  }) {
    return BelloraColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surfaceWarm: surfaceWarm ?? this.surfaceWarm,
      hairline: hairline ?? this.hairline,
      controlOutline: controlOutline ?? this.controlOutline,
      accent: accent ?? this.accent,
      accentTint: accentTint ?? this.accentTint,
      accentBorder: accentBorder ?? this.accentBorder,
      gold: gold ?? this.gold,
      goldText: goldText ?? this.goldText,
      text: text ?? this.text,
      textSecondary: textSecondary ?? this.textSecondary,
      success: success ?? this.success,
      error: error ?? this.error,
      warning: warning ?? this.warning,
      info: info ?? this.info,
    );
  }

  @override
  BelloraColors lerp(ThemeExtension<BelloraColors>? other, double t) {
    if (other is! BelloraColors) return this;
    return BelloraColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceWarm: Color.lerp(surfaceWarm, other.surfaceWarm, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      controlOutline: Color.lerp(controlOutline, other.controlOutline, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentTint: Color.lerp(accentTint, other.accentTint, t)!,
      accentBorder: Color.lerp(accentBorder, other.accentBorder, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldText: Color.lerp(goldText, other.goldText, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}
