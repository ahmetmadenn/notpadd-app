import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

const _forest = Color(0xff1f4d3a);
const _paper = Color(0xfff5f3ee);
const _ink = Color(0xff1b1b1b);

class LedgerPalette extends ThemeExtension<LedgerPalette> {
  const LedgerPalette({
    required this.action,
    required this.onAction,
    required this.tl,
    required this.eur,
    required this.usd,
  });

  final Color action, onAction, tl, eur, usd;

  static const light = LedgerPalette(
    action: _forest,
    onAction: Colors.white,
    tl: Color(0xffb3402f),
    eur: Color(0xff2f5d8a),
    usd: Color(0xff3f7d4e),
  );
  static const dark = LedgerPalette(
    action: _forest,
    onAction: Colors.white,
    tl: Color(0xffeb998b),
    eur: Color(0xff91b7dc),
    usd: Color(0xff9acd9f),
  );

  @override
  LedgerPalette copyWith({
    Color? action,
    Color? onAction,
    Color? tl,
    Color? eur,
    Color? usd,
  }) => LedgerPalette(
    action: action ?? this.action,
    onAction: onAction ?? this.onAction,
    tl: tl ?? this.tl,
    eur: eur ?? this.eur,
    usd: usd ?? this.usd,
  );

  @override
  LedgerPalette lerp(covariant LedgerPalette? other, double t) => other == null
      ? this
      : LedgerPalette(
          action: Color.lerp(action, other.action, t)!,
          onAction: Color.lerp(onAction, other.onAction, t)!,
          tl: Color.lerp(tl, other.tl, t)!,
          eur: Color.lerp(eur, other.eur, t)!,
          usd: Color.lerp(usd, other.usd, t)!,
        );
}

ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final background = dark ? const Color(0xff121412) : _paper;
  final base = dark
      ? FlexThemeData.dark(
          colors: const FlexSchemeColor(
            primary: Color(0xff6fb08f),
            secondary: Color(0xffe0a850),
          ),
        )
      : FlexThemeData.light(
          colors: const FlexSchemeColor(
            primary: _forest,
            secondary: Color(0xffc8872b),
          ),
        );
  final colors = base.colorScheme.copyWith(
    surface: dark ? const Color(0xff1b1e1b) : Colors.white,
    surfaceContainer: dark ? const Color(0xff242924) : const Color(0xffeeeae1),
    surfaceContainerHighest: dark
        ? const Color(0xff2b322b)
        : const Color(0xffeae6dd),
    onSurface: dark ? const Color(0xffeeeee8) : _ink,
    onSurfaceVariant: dark ? const Color(0xffb9bcb3) : const Color(0xff6b6b66),
    outline: dark ? const Color(0xff626a61) : const Color(0xff928e86),
    outlineVariant: dark ? const Color(0xff393f38) : const Color(0xffe4e0d8),
    error: dark ? const Color(0xfff0a091) : const Color(0xffb3402f),
    primaryContainer: dark ? const Color(0xff293e32) : const Color(0xffdce9de),
    onPrimaryContainer: dark ? const Color(0xffb8e1c9) : _forest,
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
  );
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: colors.outlineVariant),
  );
  final type = base.textTheme.apply(
    bodyColor: colors.onSurface,
    displayColor: colors.onSurface,
  );
  return base.copyWith(
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    extensions: [dark ? LedgerPalette.dark : LedgerPalette.light],
    textTheme: GoogleFonts.interTextTheme(
      type.copyWith(
        headlineLarge: type.headlineLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -1.1,
        ),
        headlineMedium: type.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        titleLarge: type.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        titleMedium: type.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        labelMedium: type.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        labelSmall: type.labelSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: buttonShape,
        minimumSize: const Size(48, 46),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: buttonShape,
        side: BorderSide(color: colors.outlineVariant),
        minimumSize: const Size(48, 44),
        foregroundColor: colors.onSurface,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: buttonShape),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(buttonShape),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onPrimaryContainer
              : colors.onSurface,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primaryContainer
              : colors.surface,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surface,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: colors.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colors.primaryContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
        ),
      ),
      elevation: 0,
      height: 68,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
  );
}
