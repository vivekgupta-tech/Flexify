import 'package:flutter/material.dart';

/// App Color System
/// Based on harmonious color families for modern, professional UI
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // ===========================================================================
  // COLOR PALETTE DEFINITIONS
  // ==========================================================================

  /// Emerald Family - Primary Brand Colors
  static const emerald50 = Color(0xFFECFDF5); // emerald-50
  static const emerald100 = Color(0xFFD1FAE5); // emerald-100
  static const emerald200 = Color(0xFFA7F3D0); // emerald-200
  static const emerald300 = Color(0xFF6EE7B7); // emerald-300
  static const emerald400 = Color(0xFF34D399); // emerald-400
  static const emerald500 = Color(0xFF10B981); // emerald-500
  static const emerald600 = Color(0xFF059669); // emerald-600
  static const emerald700 = Color(0xFF047857); // emerald-700
  static const emerald800 = Color(0xFF065F46); // emerald-800
  static const emerald900 = Color(0xFF064E3B); // emerald-900

  /// Teal Family - Secondary Brand Colors
  static const teal50 = Color(0xFFF0FDFA); // teal-50
  static const teal100 = Color(0xFFCCFBF1); // teal-100
  static const teal200 = Color(0xFF99F6E4); // teal-200
  static const teal300 = Color(0xFF5EEAD4); // teal-300
  static const teal400 = Color(0xFF2DD4BF); // teal-400
  static const teal500 = Color(0xFF14B8A6); // teal-500
  static const teal600 = Color(0xFF0D9488); // teal-600
  static const teal700 = Color(0xFF0F766E); // teal-700
  static const teal800 = Color(0xFF115E59); // teal-800
  static const teal900 = Color(0xFF134E4A); // teal-900

  /// Slate Family - Neutral Colors
  static const slate50 = Color(0xFFF8FAFC); // slate-50
  static const slate100 = Color(0xFFF1F5F9); // slate-100
  static const slate200 = Color(0xFFE2E8F0); // slate-200
  static const slate300 = Color(0xFFCBD5E1); // slate-300
  static const slate400 = Color(0xFF94A3B8); // slate-400
  static const slate500 = Color(0xFF64748B); // slate-500
  static const slate600 = Color(0xFF475569); // slate-600
  static const slate700 = Color(0xFF334155); // slate-700
  static const slate800 = Color(0xFF1E293B); // slate-800
  static const slate900 = Color(0xFF0F172A); // slate-900

  /// Amber Family - Accent & Warning Colors
  static const amber50 = Color(0xFFFFFBEB); // amber-50
  static const amber100 = Color(0xFFFEF3C7); // amber-100
  static const amber200 = Color(0xFFFDE68A); // amber-200
  static const amber300 = Color(0xFFFCD34D); // amber-300
  static const amber400 = Color(0xFFFBBF24); // amber-400
  static const amber500 = Color(0xFFF59E0B); // amber-500
  static const amber600 = Color(0xFFD97706); // amber-600
  static const amber700 = Color(0xFFB45309); // amber-700
  static const amber800 = Color(0xFF92400E); // amber-800
  static const amber900 = Color(0xFF78350F); // amber-900
  /// Deep Orange
  static const deepOrange = Color(0xFFC2410C);
  static const darkForest = Color(0xFF1F2C24);

  /// Red Family - Error Colors
  static const red50 = Color(0xFFFEF2F2); // red-50
  static const red100 = Color(0xFFFEE2E2); // red-100
  static const red200 = Color(0xFFFECACA); // red-200
  static const red300 = Color(0xFFFCA5A5); // red-300
  static const red400 = Color(0xFFF87171); // red-400
  static const red500 = Color(0xFFEF4444); // red-500
  static const red600 = Color(0xFFDC2626); // red-600
  static const red700 = Color(0xFFB91C1C); // red-700
  static const red800 = Color(0xFF991B1B); // red-800
  static const red900 = Color(0xFF7F1D1D); // red-900

  /// Green Family - Success Colors
  static const green50 = Color(0xFFF0FDF4); // green-50
  static const green100 = Color(0xFFDCFCE7); // green-100
  static const green200 = Color(0xFFBBF7D0); // green-200
  static const green300 = Color(0xFF86EFAC); // green-300
  static const green400 = Color(0xFF4ADE80); // green-400
  static const green500 = Color(0xFF22C55E); // green-500
  static const green600 = Color(0xFF16A34A); // green-600
  static const green700 = Color(0xFF15803D); // green-700
  static const green800 = Color(0xFF166534); // green-800
  static const approvedGreen = Color(0xFF2E7D32); // approved green
  static const green900 = Color(0xFF14532D); // green-900

  /// Gold Family - Premium & Special Colors
  static const gold50 = Color(0xFFFFFBEB); // gold-50 - Lightest cream
  static const gold100 = Color(0xFFFEF3C7); // gold-100 - Light cream
  static const gold200 = Color(0xFFFDE68A); // gold-200 - Soft gold
  static const gold300 = Color(0xFFFCD34D); // gold-300 - Light gold
  static const gold400 = Color(0xFFFBBF24); // gold-400 - Medium gold
  static const gold500 = Color(0xFFF59E0B); // gold-500 - Pure gold
  static const gold600 = Color(0xFFD97706); // gold-600 - Rich gold
  static const gold700 = Color(0xFFB45309); // gold-700 - Deep gold
  static const gold800 = Color(0xFF92400E); // gold-800 - Dark gold
  static const gold900 = Color(0xFF78350F); // gold-900 - Darkest gold

  /// Metallic Gold Variants - For premium features
  static const goldenLight = Color(0xFFFFD700); // Classic gold
  static const goldenMedium = Color(0xFFDAA520); // Goldenrod
  static const goldenDark = Color(0xFFB8860B); // Dark goldenrod
  static const goldenRose = Color(0xFFB76E79); // Rose gold
  static const goldenChampagne = Color(0xFFF7E7CE); // Champagne gold
  static const purple = Color.fromARGB(255, 88, 57, 167);

  ///Blue
  static const blue50 = Color(0xFF4FC3F7);
  static const infoBlue = Color(0xFF1565C0);

  // ==========================================================================
  // THEME ROLE ASSIGNMENTS
  // ==========================================================================

  /// Light Theme Colors
  static const lightPrimary = emerald600; // emerald-600: #059669
  static const lightPrimaryContainer = emerald100; // emerald-100: #D1FAE5
  static const lightSecondary = teal600; // teal-600: #0D9488
  static const lightSecondaryContainer = teal100; // teal-100: #CCFBF1
  static const lightAccent = amber500; // amber-500: #F59E0B
  static const lightBackground = slate50; // slate-50: #F8FAFC
  static const lightSurface = Colors.white; // Pure white for cards
  static const lightSurfaceVariant = slate100; // slate-100: #F1F5F9
  static const lightError = red600; // red-600: #DC2626
  static const lightErrorContainer = red100; // red-100: #FEE2E2
  static const lightWarning = amber600; // amber-600: #D97706
  static const lightWarningContainer = amber100; // amber-100: #FEF3C7
  static const lightSuccess = green600; // green-600: #16A34A
  static const lightSuccessContainer = green100; // green-100: #DCFCE7
  static const lightInfo = teal500; // teal-500: #14B8A6
  static const lightInfoContainer = teal50; // teal-50: #F0FDFA
  static const lightGold = gold600; // gold-600: #D97706
  static const lightGoldContainer = gold100; // gold-100: #FEF3C7
  static const lightOnPrimary = Colors.white;
  static const lightOnSecondary = Colors.white;
  static const lightOnBackground = slate900; // slate-900: #0F172A
  static const lightOnSurface = slate800; // slate-800: #1E293B
  static const lightOnSurfaceVariant = slate600; // slate-600: #475569
  static const lightOutline = Color(
    0xFFDDE6E2,
  ); // slate-300: #CBD5E1 // added new
  static const lightShadow = Color(0x1A000000); // 10% black for shadows

  /// Dark Theme Colors
  static const darkPrimary = emerald400; // emerald-400: #34D399
  static const darkPrimaryContainer = emerald800; // emerald-800: #065F46
  static const darkSecondary = teal400; // teal-400: #2DD4BF
  static const darkSecondaryContainer = teal800; // teal-800: #115E59
  static const darkAccent = amber400; // amber-400: #FBBF24
  static const darkBackground = slate900; // slate-900: #0F172A
  static const darkSurface = slate800; // slate-800: #1E293B
  static const darkSurfaceVariant = slate700; // slate-700: #334155
  static const darkError = red400; // red-400: #F87171
  static const darkErrorContainer = red800; // red-800: #991B1B
  static const darkWarning = amber400; // amber-400: #FBBF24
  static const darkWarningContainer = amber800; // amber-800: #92400E
  static const darkSuccess = green400; // green-400: #4ADE80
  static const darkSuccessContainer = green800; // green-800: #166534

  static const darkInfo = teal400; // teal-400: #2DD4BF
  static const darkInfoContainer = teal800; // teal-800: #115E59
  static const darkGold = gold400; // gold-400: #FBBF24
  static const darkGoldContainer = gold800; // gold-800: #92400E
  static const darkOnPrimary = slate900; // slate-900: #0F172A
  static const darkOnSecondary = slate900; // slate-900: #0F172A
  static const darkOnBackground = slate100; // slate-100: #F1F5F9
  static const darkOnSurface = slate200; // slate-200: #E2E8F0
  static const darkOnSurfaceVariant = slate400; // slate-400: #94A3B8
  static const darkOutline = slate600; // slate-600: #475569
  static const darkShadow = Color(0x33000000); // 20% black for shadows

  // ==========================================================================
  // UTILITY COLORS


  static const whatsappGreen = Color(0xFF00A884);
  // ==========================================================================

  /// Gradient Collections
  static const primaryGradient = LinearGradient(
    colors: [emerald500, emerald600],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const accentGradient = LinearGradient(
    colors: [amber400, amber600],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const goldGradient = LinearGradient(
    colors: [gold400, gold600, gold700],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const premiumGradient = LinearGradient(
    colors: [goldenLight, goldenMedium, goldenDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const surfaceGradient = LinearGradient(
    colors: [Colors.white, slate50],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Status Colors with Opacity Variants
  static const successLight = Color(0xFF22C55E);
  static const successLighter = Color(0x1A22C55E); // 10% opacity
  static const warningLight = Color(0xFFF59E0B);
  static const warningLighter = Color(0x1AF59E0B); // 10% opacity
  static const errorLight = Color(0xFFEF4444);
  static const errorLighter = Color(0x1AEF4444); // 10% opacity
  static const infoLight = Color(0xFF14B8A6);
  static const infoLighter = Color(0x1A14B8A6); // 10% opacity
  static const goldLight = Color(0xFFD97706);
  static const goldLighter = Color(0x1AD97706); // 10% opacity

  /// Shimmer effect colors for gold elements
  static const goldShimmerLight = Color(0xFFFDE68A);
  static const goldShimmerMedium = Color(0xFFFBBF24);
  static const goldShimmerDark = Color(0xFFD97706);
  static const Color highlightColor = Color(0xFFFDD835);

  static const brandBlue = Color(0xFF2563EB);
  static const violet = Color(0xFF7C3AED);

}

/// Theme Color Extensions
extension ColorSchemeExtension on ColorScheme {
  Color get success => brightness == Brightness.light
      ? AppColors.lightSuccess
      : AppColors.darkSuccess;

  Color get successContainer => brightness == Brightness.light
      ? AppColors.lightSuccessContainer
      : AppColors.darkSuccessContainer;

  Color get warning => brightness == Brightness.light
      ? AppColors.lightWarning
      : AppColors.darkWarning;

  Color get warningContainer => brightness == Brightness.light
      ? AppColors.lightWarningContainer
      : AppColors.darkWarningContainer;

  Color get info =>
      brightness == Brightness.light ? AppColors.lightInfo : AppColors.darkInfo;

  Color get infoContainer => brightness == Brightness.light
      ? AppColors.lightInfoContainer
      : AppColors.darkInfoContainer;

  Color get gold =>
      brightness == Brightness.light ? AppColors.lightGold : AppColors.darkGold;

  Color get goldContainer => brightness == Brightness.light
      ? AppColors.lightGoldContainer
      : AppColors.darkGoldContainer;
}
