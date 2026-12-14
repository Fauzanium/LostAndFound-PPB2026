import 'package:flutter/material.dart';

@immutable
class StatusColorExtension extends ThemeExtension<StatusColorExtension> {
  final Color lost;
  final Color lostContainer;
  final Color onLostContainer;
  final Color found;
  final Color foundContainer;
  final Color onFoundContainer;
  final Color resolved;
  final Color resolvedContainer;
  final Color onResolvedContainer;

  const StatusColorExtension({
    required this.lost,
    required this.lostContainer,
    required this.onLostContainer,
    required this.found,
    required this.foundContainer,
    required this.onFoundContainer,
    required this.resolved,
    required this.resolvedContainer,
    required this.onResolvedContainer,
  });

  static const light = StatusColorExtension(
    lost: Color(0xFFE53935),
    lostContainer: Color(0xFFFFEBEE),
    onLostContainer: Color(0xFFB71C1C),
    found: Color(0xFFFB8C00),
    foundContainer: Color(0xFFFFF3E0),
    onFoundContainer: Color(0xFF9A3412),
    resolved: Color(0xFF43A047),
    resolvedContainer: Color(0xFFE8F5E9),
    onResolvedContainer: Color(0xFF1B5E20),
  );

  static const dark = StatusColorExtension(
    lost: Color(0xFFE53935),
    lostContainer: Color(0xFF3B1519),
    onLostContainer: Color(0xFFFCA5A5),
    found: Color(0xFFFB8C00),
    foundContainer: Color(0xFF3A220A),
    onFoundContainer: Color(0xFFFDBA74),
    resolved: Color(0xFF43A047),
    resolvedContainer: Color(0xFF102E18),
    onResolvedContainer: Color(0xFF86EFAC),
  );

  @override
  StatusColorExtension copyWith({
    Color? lost,
    Color? lostContainer,
    Color? onLostContainer,
    Color? found,
    Color? foundContainer,
    Color? onFoundContainer,
    Color? resolved,
    Color? resolvedContainer,
    Color? onResolvedContainer,
  }) {
    return StatusColorExtension(
      lost: lost ?? this.lost,
      lostContainer: lostContainer ?? this.lostContainer,
      onLostContainer: onLostContainer ?? this.onLostContainer,
      found: found ?? this.found,
      foundContainer: foundContainer ?? this.foundContainer,
      onFoundContainer: onFoundContainer ?? this.onFoundContainer,
      resolved: resolved ?? this.resolved,
      resolvedContainer: resolvedContainer ?? this.resolvedContainer,
      onResolvedContainer: onResolvedContainer ?? this.onResolvedContainer,
    );
  }

  @override
  StatusColorExtension lerp(
    covariant ThemeExtension<StatusColorExtension>? other,
    double t,
  ) {
    if (other is! StatusColorExtension) return this;
    return StatusColorExtension(
      lost: Color.lerp(lost, other.lost, t)!,
      lostContainer: Color.lerp(lostContainer, other.lostContainer, t)!,
      onLostContainer: Color.lerp(onLostContainer, other.onLostContainer, t)!,
      found: Color.lerp(found, other.found, t)!,
      foundContainer: Color.lerp(foundContainer, other.foundContainer, t)!,
      onFoundContainer: Color.lerp(onFoundContainer, other.onFoundContainer, t)!,
      resolved: Color.lerp(resolved, other.resolved, t)!,
      resolvedContainer: Color.lerp(resolvedContainer, other.resolvedContainer, t)!,
      onResolvedContainer:
          Color.lerp(onResolvedContainer, other.onResolvedContainer, t)!,
    );
  }
}

class AppTheme {
  AppTheme._();

  static const Color indigoDeep = Color(0xFF1A237E);
  static const Color indigoPrimary = Color(0xFF3949AB);

  static const TextStyle monoStyle = TextStyle(
    fontFamily: 'RobotoMono',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: indigoPrimary,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE8EAF6),
    onPrimaryContainer: indigoDeep,
    secondary: Color(0xFF475569),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE2E8F0),
    onSecondaryContainer: Color(0xFF1E293B),
    error: Color(0xFFC62828),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFEBEE),
    onErrorContainer: Color(0xFFB71C1C),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF475569),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8FAFC),
    surfaceContainer: Color(0xFFF1F5F9),
    surfaceContainerHigh: Color(0xFFE2E8F0),
    surfaceContainerHighest: Color(0xFFCBD5E1),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0xFFCBD5E1),
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF9FA8DA),
    onPrimary: indigoDeep,
    primaryContainer: indigoPrimary,
    onPrimaryContainer: Color(0xFFE8EAF6),
    secondary: Color(0xFF94A3B8),
    onSecondary: Color(0xFF0F172A),
    secondaryContainer: Color(0xFF334155),
    onSecondaryContainer: Color(0xFFE2E8F0),
    error: Color(0xFFEF9A9A),
    onError: Color(0xFF410002),
    errorContainer: Color(0xFF4A151B),
    onErrorContainer: Color(0xFFFFCDD2),
    surface: Color(0xFF1E293B),
    onSurface: Color(0xFFF8FAFC),
    onSurfaceVariant: Color(0xFFCBD5E1),
    surfaceContainerLowest: Color(0xFF0F172A),
    surfaceContainerLow: Color(0xFF1E293B),
    surfaceContainer: Color(0xFF263348),
    surfaceContainerHigh: Color(0xFF334155),
    surfaceContainerHighest: Color(0xFF475569),
    outline: Color(0xFF94A3B8),
    outlineVariant: Color(0xFF334155),
  );

  static TextTheme _buildTextTheme(ColorScheme scheme) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.28,
        letterSpacing: -0.25,
        color: scheme.onSurface,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.33,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.33,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.375,
        letterSpacing: 0.1,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.42,
        letterSpacing: 0.1,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.15,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.42,
        letterSpacing: 0.25,
        color: scheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.33,
        letterSpacing: 0.4,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.42,
        letterSpacing: 0.1,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.33,
        letterSpacing: 0.5,
        color: scheme.onSurface,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.27,
        letterSpacing: 0.5,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  static ThemeData _buildTheme(
    ColorScheme scheme,
    StatusColorExtension statusColors,
    Color scaffoldBg,
  ) {
    final textTheme = _buildTextTheme(scheme);
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      extensions: [statusColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.headlineMedium,
        shape: Border(
          bottom: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: textTheme.bodyMedium?.copyWith(color: scheme.outline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(double.infinity, 48),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(0, 44),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  static ThemeData get lightTheme => _buildTheme(
        _lightColorScheme,
        StatusColorExtension.light,
        const Color(0xFFF8FAFC),
      );

  static ThemeData get darkTheme => _buildTheme(
        _darkColorScheme,
        StatusColorExtension.dark,
        const Color(0xFF0F172A),
      );
}