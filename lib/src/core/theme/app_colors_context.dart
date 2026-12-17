import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

extension AppSurfaceColors on BuildContext {
  bool get isDarkTheme => Theme.of(this).brightness == Brightness.dark;

  Color get cardSurface => isDarkTheme ? AppColors.cardDark : Colors.white;

  Color get borderColor =>
      isDarkTheme ? AppColors.borderDark : AppColors.borderLight;

  Color get primaryTextColor =>
      isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary;

  Color get secondaryTextColor =>
      isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary;

  Color get mutedTextColor =>
      isDarkTheme ? AppColors.textMutedDark : AppColors.textMuted;

  Color get surfaceColor =>
      isDarkTheme ? AppColors.surfaceDark : AppColors.surfaceLight;

  Color get accentColor =>
      isDarkTheme ? AppColors.primaryOnDark : AppColors.primary;

  Color get primaryContainerColor =>
      isDarkTheme ? AppColors.primarySubtleDark : AppColors.primaryLight;

  Color get onPrimaryContainerColor =>
      isDarkTheme ? AppColors.primaryLight : AppColors.primaryDark;

  Color get destructiveColor =>
      isDarkTheme ? AppColors.deleteDark : AppColors.delete;

  Color get destructiveContainerColor =>
      isDarkTheme ? AppColors.deleteBackgroundDark : AppColors.deleteBackground;

  Color get starColor => isDarkTheme ? AppColors.starDark : AppColors.star;

  Color get syncPendingColor =>
      isDarkTheme ? AppColors.syncPendingDark : AppColors.syncPending;

  Color get syncPendingContainerColor => isDarkTheme
      ? AppColors.syncPendingSubtleDark
      : AppColors.syncPendingSubtle;

  Color get syncDoneColor =>
      isDarkTheme ? AppColors.syncDoneDark : AppColors.syncDone;

  Color get syncDoneContainerColor =>
      isDarkTheme ? AppColors.syncDoneSubtleDark : AppColors.syncDoneSubtle;

  Color get offlineColor =>
      isDarkTheme ? AppColors.offlineDark : AppColors.offline;

  Color get offlineContainerColor =>
      isDarkTheme ? AppColors.offlineSubtleDark : AppColors.offlineSubtle;

  Color get roleAdminColor =>
      isDarkTheme ? AppColors.roleAdminDark : AppColors.roleAdmin;

  Color get roleAdminContainerColor =>
      isDarkTheme ? AppColors.roleAdminSubtleDark : AppColors.roleAdminSubtle;

  Color get roleMemberColor =>
      isDarkTheme ? AppColors.roleMemberDark : AppColors.roleMember;

  Color get coffeeColor =>
      isDarkTheme ? AppColors.coffeeDark : AppColors.coffee;

  Color get indigoAccentColor =>
      isDarkTheme ? AppColors.accentIndigoDark : AppColors.accentIndigo;
}
