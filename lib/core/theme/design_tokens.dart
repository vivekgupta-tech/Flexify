import 'package:flutter/material.dart';
import '../../app/app_colors.dart';

/// Raw design tokens — single source of truth for every color, size, and
/// spacing value used in the app. Colors are sourced from [AppColors] so
/// there is one canonical palette across the codebase.
/// Never reference these directly in widgets; go through AppTheme /
/// ThemeData extensions instead.
abstract class DesignTokens {
  // ── Brand palette ──────────────────────────────────────────────────────────
  /// Primary brand color (light theme).
  static const Color brandPrimary     = AppColors.lightPrimary;

  /// Primary brand color (dark theme).
  static const Color brandPrimaryDark = AppColors.darkPrimary;

  // ── Neutrals ───────────────────────────────────────────────────────────────
  static const Color neutral50  = AppColors.slate50;
  static const Color neutral100 = AppColors.slate100;
  static const Color neutral200 = AppColors.slate200;
  static const Color neutral300 = AppColors.slate300;
  static const Color neutral400 = AppColors.slate400;
  static const Color neutral500 = AppColors.slate500;
  static const Color neutral600 = AppColors.slate600;
  static const Color neutral700 = AppColors.slate700;
  static const Color neutral800 = AppColors.slate800;
  static const Color neutral900 = AppColors.slate900;

  // ── Semantic ───────────────────────────────────────────────────────────────
  static const Color success = AppColors.lightSuccess;
  static const Color warning = AppColors.lightWarning;
  static const Color error   = AppColors.lightError;
  static const Color info    = AppColors.lightInfo;

  // ── ProChat feature colours ────────────────────────────────────────────────
  /// @mention badge colour (tapped filter).
  static const Color mention     = AppColors.amber600;
  static const Color mentionDark = AppColors.amber400;

  /// Piled-message badge colour (piled filter).
  static const Color piled     = AppColors.brandBlue;
  static const Color piledDark = AppColors.blue50;

  // ── Chat-specific ──────────────────────────────────────────────────────────
  static const Color bubbleOutgoing     = AppColors.lightPrimary;
  static const Color bubbleIncoming     = AppColors.lightSurfaceVariant;
  static const Color bubbleOutgoingDark = AppColors.darkPrimaryContainer;
  static const Color bubbleIncomingDark = AppColors.darkSurfaceVariant;
  static const Color onlineIndicator    = AppColors.lightSuccess;
  static const Color deliveredTick      = AppColors.slate400;
  static const Color readTick           = AppColors.lightPrimary;
  static const Color onlineColor        = AppColors.lightSuccess;
  static const Color highlightColor     = AppColors.highlightColor;

  // ── Typography scale ───────────────────────────────────────────────────────
  static const String fontFamily = 'Roboto';

  static const double fontSizeXs  = 10;
  static const double fontSizeSm  = 12;
  static const double fontSizeMd  = 14;
  static const double fontSizeLg  = 16;
  static const double fontSizeXl  = 18;
  static const double fontSize2xl = 22;
  static const double fontSize3xl = 28;

  static const FontWeight weightRegular  = FontWeight.w400;
  static const FontWeight weightMedium   = FontWeight.w500;
  static const FontWeight weightSemiBold = FontWeight.w600;
  static const FontWeight weightBold     = FontWeight.w700;

  // ── Spacing ────────────────────────────────────────────────────────────────
  static const double space2  = 2;
  static const double space4  = 4;
  static const double space6  = 6;
  static const double space8  = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double space48 = 48;
  static const double space64 = 64;

  // ── Radius ─────────────────────────────────────────────────────────────────
  static const double radiusSm   = 4;
  static const double radiusMd   = 8;
  static const double radiusLg   = 12;
  static const double radiusXl   = 16;
  static const double radiusFull = 100;

  // ── Elevation ──────────────────────────────────────────────────────────────
  static const double elevationNone = 0;
  static const double elevationSm   = 1;
  static const double elevationMd   = 3;
  static const double elevationLg   = 6;

  // ── Icon sizes ─────────────────────────────────────────────────────────────
  static const double iconSm = 16;
  static const double iconMd = 24;
  static const double iconLg = 32;

  // ── Avatar sizes ───────────────────────────────────────────────────────────
  static const double avatarSm = 32;
  static const double avatarMd = 40;
  static const double avatarLg = 56;

  // ── AppBar ─────────────────────────────────────────────────────────────────
  static const double appBarHeight = 56;

  // ── Composer ───────────────────────────────────────────────────────────────
  static const double composerMinHeight    = 48;
  static const double composerMaxHeight    = 120;
  static const double composerBorderRadius = radiusFull;
}
