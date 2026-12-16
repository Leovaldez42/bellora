import 'package:bellora/theme/bellora_colors.dart';
import 'package:bellora/theme/bellora_spacing.dart';
import 'package:material_ui/material_ui.dart';

ThemeData buildBelloraTheme(Brightness brightness) {
  final colors = brightness == Brightness.dark
      ? BelloraColors.dark
      : BelloraColors.light;
  final onAccentFill = brightness == Brightness.dark
      ? const Color(0xFF171214)
      : const Color(0xFFFFFFFF);
  final scheme =
      (brightness == Brightness.dark
              ? ColorScheme.dark(
                  primary: colors.accent,
                  onPrimary: onAccentFill,
                  secondary: colors.goldText,
                  onSecondary: onAccentFill,
                  error: colors.error,
                  onError: onAccentFill,
                  surface: colors.bg,
                  onSurface: colors.text,
                )
              : ColorScheme.light(
                  primary: colors.accent,
                  onPrimary: onAccentFill,
                  secondary: colors.goldText,
                  onSecondary: onAccentFill,
                  error: colors.error,
                  onError: onAccentFill,
                  surface: colors.bg,
                  onSurface: colors.text,
                ))
          .copyWith(
            primaryContainer: colors.accentTint,
            onPrimaryContainer: colors.accent,
            secondaryContainer: colors.surfaceWarm,
            onSecondaryContainer: colors.text,
            tertiary: colors.goldText,
            onTertiary: onAccentFill,
            tertiaryContainer: colors.surfaceWarm,
            onTertiaryContainer: colors.text,
            errorContainer: colors.accentTint,
            onErrorContainer: colors.error,
            surfaceContainerLowest: colors.surface,
            surfaceContainerLow: colors.surface,
            surfaceContainer: colors.surfaceWarm,
            surfaceContainerHigh: colors.surfaceWarm,
            surfaceContainerHighest: colors.surfaceWarm,
            onSurfaceVariant: colors.textSecondary,
            outline: colors.controlOutline,
            outlineVariant: colors.hairline,
            surfaceTint: const Color(0x00000000),
            inverseSurface: colors.text,
            onInverseSurface: colors.bg,
            inversePrimary: colors.accent,
          );

  final text = _textTheme(colors);
  final transparent = const Color(0x00000000);
  final controlRadius = BorderRadius.circular(BelloraSpacing.radiusControl);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.bg,
    canvasColor: colors.bg,
    splashFactory: InkRipple.splashFactory,
    fontFamily: 'DM Sans',
    textTheme: text,
    primaryTextTheme: text,
    iconTheme: IconThemeData(color: colors.text, size: 24),
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    extensions: [colors],
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.bg,
      foregroundColor: colors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: transparent,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: colors.surface,
      elevation: 0,
      surfaceTintColor: transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BelloraSpacing.radiusCard),
        side: BorderSide(color: colors.hairline),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: colors.hairline,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(style: _primaryStyle(colors)),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.accent,
        backgroundColor: transparent,
        minimumSize: const Size(64, BelloraSpacing.buttonHeight),
        side: BorderSide(color: colors.accentBorder),
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontWeight: FontWeight.w500,
          fontSize: 16,
          height: 1.25,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.accent,
        minimumSize: const Size(48, BelloraSpacing.minTarget),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontWeight: FontWeight.w500,
          fontSize: 14,
          height: 20 / 14,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surface,
      hintStyle: text.bodyLarge?.copyWith(color: colors.textSecondary),
      errorStyle: text.bodySmall?.copyWith(color: colors.error),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: _outline(colors.controlOutline),
      enabledBorder: _outline(colors.controlOutline),
      focusedBorder: _outline(colors.accent, 2),
      errorBorder: _outline(colors.error),
      focusedErrorBorder: _outline(colors.error, 2),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      indicatorColor: colors.accentTint,
      elevation: 0,
      surfaceTintColor: transparent,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 12,
          height: 16 / 12,
          fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
          color: selected ? colors.accent : colors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: selected ? colors.accent : colors.textSecondary,
        );
      }),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: transparent,
      showDragHandle: true,
      dragHandleColor: colors.hairline,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(BelloraSpacing.radiusSheet),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BelloraSpacing.radiusCard),
        side: BorderSide(color: colors.hairline),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: colors.accent,
      inactiveTrackColor: colors.surfaceWarm,
      thumbColor: colors.accent,
      overlayColor: colors.accent.withValues(alpha: 0.12),
      trackHeight: 2,
      thumbSize: const WidgetStatePropertyAll(Size(20, 20)),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colors.gold,
      linearTrackColor: colors.hairline,
      circularTrackColor: colors.hairline,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surface,
      selectedColor: colors.accentTint,
      disabledColor: colors.surfaceWarm,
      side: BorderSide(color: colors.hairline),
      labelStyle: text.bodyMedium,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BelloraSpacing.radiusChip),
      ),
      showCheckmark: true,
      checkmarkColor: colors.accent,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.accent;
        return transparent;
      }),
      checkColor: WidgetStatePropertyAll(onAccentFill),
      side: BorderSide(color: colors.controlOutline, width: 1.5),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.accent;
        return colors.controlOutline;
      }),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.accent;
        return colors.surface;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return colors.accentTint;
        return colors.surfaceWarm;
      }),
      trackOutlineColor: WidgetStatePropertyAll(colors.accentBorder),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: colors.accent,
      selectionColor: colors.accentTint,
      selectionHandleColor: colors.accent,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.text,
      contentTextStyle: text.bodyMedium?.copyWith(color: colors.bg),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

TextTheme _textTheme(BelloraColors colors) {
  TextStyle serif(double size, double line) {
    return TextStyle(
      fontFamily: 'Playfair Display',
      fontWeight: FontWeight.w500,
      fontSize: size,
      height: line / size,
      color: colors.text,
    );
  }

  TextStyle sans(double size, double line, FontWeight weight) {
    return TextStyle(
      fontFamily: 'DM Sans',
      fontWeight: weight,
      fontSize: size,
      height: line / size,
      color: colors.text,
    );
  }

  return TextTheme(
    displayLarge: serif(32, 40),
    headlineLarge: serif(28, 36),
    headlineMedium: serif(22, 30),
    titleLarge: sans(18, 26, FontWeight.w600),
    bodyLarge: sans(16, 24, FontWeight.w400),
    bodyMedium: sans(14, 20, FontWeight.w400),
    bodySmall: sans(12, 16, FontWeight.w400),
    labelLarge: sans(16, 20, FontWeight.w500),
    labelMedium: sans(14, 20, FontWeight.w500),
    labelSmall: sans(12, 16, FontWeight.w500),
  );
}

ButtonStyle _primaryStyle(BelloraColors colors) {
  return ButtonStyle(
    elevation: const WidgetStatePropertyAll(0),
    shadowColor: const WidgetStatePropertyAll(Color(0x00000000)),
    minimumSize: const WidgetStatePropertyAll(
      Size(64, BelloraSpacing.buttonHeight),
    ),
    tapTargetSize: MaterialTapTargetSize.padded,
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(BelloraSpacing.radiusControl),
        ),
      ),
    ),
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return colors.surfaceWarm;
      return colors.accentTint;
    }),
    foregroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return colors.textSecondary;
      return colors.accent;
    }),
    side: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return BorderSide(color: colors.hairline);
      }
      return BorderSide(color: colors.accentBorder);
    }),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(
        fontFamily: 'DM Sans',
        fontWeight: FontWeight.w500,
        fontSize: 16,
        height: 1.25,
      ),
    ),
  );
}

OutlineInputBorder _outline(Color color, [double width = 1]) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(BelloraSpacing.radiusControl),
    borderSide: BorderSide(color: color, width: width),
  );
}
