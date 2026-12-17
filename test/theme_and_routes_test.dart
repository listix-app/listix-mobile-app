import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:listix/src/core/theme/app_colors.dart';
import 'package:listix/src/core/theme/app_colors_context.dart';
import 'package:listix/src/core/theme/app_theme.dart';
import 'package:listix/src/features/ads/data/ad_config.dart';
import 'package:listix/src/features/collaboration/domain/services/invite_token_service.dart';
import 'package:listix/src/features/lists/domain/entities/list_type.dart';
import 'package:listix/src/features/lists/presentation/widgets/list_type_presentation.dart';
import 'package:listix/src/routing/routes.dart';

void main() {
  group('AppColors & Theme', () {
    test('AppColors values are correctly defined', () {
      expect(AppColors.primary, const Color(0xFF0F766E));
      expect(AppColors.primaryDark, const Color(0xFF115E59));
      expect(AppColors.primaryLight, const Color(0xFFCCFBF1));
      expect(AppColors.primarySubtle, const Color(0xFFF0FDFA));
      expect(AppColors.onPrimary, Colors.white);
      expect(AppColors.surfaceLight, const Color(0xFFF8FAFC));
      expect(AppColors.cardLight, Colors.white);
      expect(AppColors.borderLight, const Color(0xFFE2E8F0));
      expect(AppColors.borderFocus, const Color(0xFF0F766E));
      expect(AppColors.surfaceDark, const Color(0xFF0F172A));
      expect(AppColors.cardDark, const Color(0xFF1E293B));
      expect(AppColors.borderDark, const Color(0xFF334155));
      expect(AppColors.textPrimaryDark, const Color(0xFFF8FAFC));
      expect(AppColors.textSecondaryDark, const Color(0xFFCBD5E1));
      expect(AppColors.textMutedDark, const Color(0xFF94A3B8));
      expect(AppColors.textPrimary, const Color(0xFF0F172A));
      expect(AppColors.textSecondary, const Color(0xFF475569));
      expect(AppColors.textMuted, const Color(0xFF64748B));
      expect(AppColors.syncPending, const Color(0xFFB45309));
      expect(AppColors.syncPendingSubtle, const Color(0xFFFEF3C7));
      expect(AppColors.syncDone, const Color(0xFF047857));
      expect(AppColors.syncDoneSubtle, const Color(0xFFD1FAE5));
      expect(AppColors.offline, const Color(0xFF475569));
      expect(AppColors.offlineSubtle, const Color(0xFFF1F5F9));
      expect(AppColors.delete, const Color(0xFFDC2626));
      expect(AppColors.deleteBackground, const Color(0xFFFEE2E2));
    });

    test('ListType accentColorFor adapts between light and dark', () {
      for (final type in ListType.values) {
        expect(type.accentColorFor(Brightness.light), type.accentColor);
        expect(type.accentColorFor(Brightness.dark), isNot(type.accentColor));
      }
    });

    testWidgets('AppSurfaceColors resolves semantic colors in light and dark', (
      tester,
    ) async {
      late BuildContext lightCtx;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Builder(
            builder: (ctx) {
              lightCtx = ctx;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(lightCtx.primaryTextColor, AppColors.textPrimary);
      expect(lightCtx.secondaryTextColor, AppColors.textSecondary);
      expect(lightCtx.accentColor, AppColors.primary);
      expect(lightCtx.primaryContainerColor, AppColors.primaryLight);
      expect(lightCtx.onPrimaryContainerColor, AppColors.primaryDark);
      expect(lightCtx.destructiveColor, AppColors.delete);
      expect(lightCtx.destructiveContainerColor, AppColors.deleteBackground);
      expect(lightCtx.starColor, AppColors.star);
      expect(lightCtx.syncPendingColor, AppColors.syncPending);
      expect(lightCtx.syncPendingContainerColor, AppColors.syncPendingSubtle);
      expect(lightCtx.syncDoneColor, AppColors.syncDone);
      expect(lightCtx.syncDoneContainerColor, AppColors.syncDoneSubtle);
      expect(lightCtx.offlineColor, AppColors.offline);
      expect(lightCtx.offlineContainerColor, AppColors.offlineSubtle);
      expect(lightCtx.roleAdminColor, AppColors.roleAdmin);
      expect(lightCtx.roleAdminContainerColor, AppColors.roleAdminSubtle);
      expect(lightCtx.roleMemberColor, AppColors.roleMember);
      expect(lightCtx.coffeeColor, AppColors.coffee);
      expect(lightCtx.indigoAccentColor, AppColors.accentIndigo);

      late BuildContext darkCtx;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Builder(
            builder: (ctx) {
              darkCtx = ctx;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(darkCtx.primaryTextColor, AppColors.textPrimaryDark);
      expect(darkCtx.secondaryTextColor, AppColors.textSecondaryDark);
      expect(darkCtx.accentColor, AppColors.primaryOnDark);
      expect(darkCtx.primaryContainerColor, AppColors.primarySubtleDark);
      expect(darkCtx.onPrimaryContainerColor, AppColors.primaryLight);
      expect(darkCtx.destructiveColor, AppColors.deleteDark);
      expect(darkCtx.destructiveContainerColor, AppColors.deleteBackgroundDark);
      expect(darkCtx.starColor, AppColors.starDark);
      expect(darkCtx.syncPendingColor, AppColors.syncPendingDark);
      expect(
        darkCtx.syncPendingContainerColor,
        AppColors.syncPendingSubtleDark,
      );
      expect(darkCtx.syncDoneColor, AppColors.syncDoneDark);
      expect(darkCtx.syncDoneContainerColor, AppColors.syncDoneSubtleDark);
      expect(darkCtx.offlineColor, AppColors.offlineDark);
      expect(darkCtx.offlineContainerColor, AppColors.offlineSubtleDark);
      expect(darkCtx.roleAdminColor, AppColors.roleAdminDark);
      expect(darkCtx.roleAdminContainerColor, AppColors.roleAdminSubtleDark);
      expect(darkCtx.roleMemberColor, AppColors.roleMemberDark);
      expect(darkCtx.coffeeColor, AppColors.coffeeDark);
      expect(darkCtx.indigoAccentColor, AppColors.accentIndigoDark);
    });

    test('AppTheme generates light theme with required component styles', () {
      final theme = AppTheme.lightTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.scaffoldBackgroundColor, AppColors.surfaceLight);
      expect(theme.cardTheme.elevation, 0);
      expect(
        theme.floatingActionButtonTheme.backgroundColor,
        AppColors.primary,
      );
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.dividerTheme.color, AppColors.borderLight);
      expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
    });

    test('AppTheme generates dark theme with required component styles', () {
      final theme = AppTheme.darkTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppColors.primaryOnDark);
      expect(theme.scaffoldBackgroundColor, AppColors.surfaceDark);
      expect(theme.cardTheme.elevation, 0);
      expect(
        theme.floatingActionButtonTheme.backgroundColor,
        AppColors.primary,
      );
      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.dividerTheme.color, AppColors.borderDark);
      expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
    });
  });

  group('AppRoutes & AdConfig', () {
    test('AppRoutes helper paths format correctly', () {
      expect(AppRoutes.home, '/');
      expect(AppRoutes.newList, '/lists/new');
      expect(AppRoutes.listDetail, '/list/:id');
      expect(AppRoutes.editList, '/list/:id/edit');
      expect(AppRoutes.settings, '/settings');
      expect(AppRoutes.about, '/about');
      expect(AppRoutes.joinList, '/join/:token');

      expect(AppRoutes.listDetailPath('list-123'), '/list/list-123');
      expect(AppRoutes.editListPath('list-456'), '/list/list-456/edit');
      expect(AppRoutes.joinListPath('token-789'), '/join/token-789');
      expect(AppRoutes.joinListPath('K7M4XP2Q'), '/join/K7M4XP2Q');
    });

    test('parses host and token correctly from listix://join/<token> URI', () {
      final uri = Uri.parse('listix://join/secure-token-123');
      expect(uri.scheme, 'listix');
      expect(uri.host, 'join');
      expect(uri.path, '/secure-token-123');
      final token = uri.pathSegments.firstWhere((s) => s.isNotEmpty);
      expect(token, 'secure-token-123');
      expect(AppRoutes.joinListPath(token), '/join/secure-token-123');
    });

    test('parses host and short invite code from listix://join/K7M4XP2Q', () {
      final uri = Uri.parse('listix://join/K7M4XP2Q');
      expect(uri.scheme, 'listix');
      expect(uri.host, 'join');
      expect(uri.path, '/K7M4XP2Q');
      final code = uri.pathSegments.firstWhere((s) => s.isNotEmpty);
      expect(code, 'K7M4XP2Q');
      expect(InviteTokenService.isInviteCode(code), isTrue);
      expect(AppRoutes.joinListPath(code), '/join/K7M4XP2Q');
    });

    test(
      'InviteTokenService generates valid 8-char alphanumeric invite codes',
      () {
        final code = InviteTokenService.generateInviteCode();
        expect(code.length, 8);
        expect(InviteTokenService.isInviteCode(code), isTrue);
        expect(RegExp(r'^[A-Z0-9]{8}$').hasMatch(code), isTrue);
      },
    );

    test(
      'InviteTokenService extracts and normalizes short invite codes from various inputs',
      () {
        expect(
          InviteTokenService.extractToken('https://listix.app/join/K7M4XP2Q'),
          'K7M4XP2Q',
        );
        expect(
          InviteTokenService.extractToken(
            'https://listix.app/join/k7m4xp2q?source=share',
          ),
          'K7M4XP2Q',
        );
        expect(
          InviteTokenService.extractToken('listix://join/k7m4xp2q'),
          'K7M4XP2Q',
        );
        expect(InviteTokenService.extractToken('k7m4xp2q'), 'K7M4XP2Q');
        expect(InviteTokenService.extractToken('  K7M4XP2Q  '), 'K7M4XP2Q');
        expect(InviteTokenService.isInviteCode('K7M4XP2Q'), isTrue);
        expect(
          InviteTokenService.isInviteCode('too-long-invite-code'),
          isFalse,
        );
        expect(InviteTokenService.isInviteCode('short'), isFalse);
      },
    );

    test('AdConfig provides valid banner unit id', () {
      expect(AdConfig.bannerId, isNotEmpty);
      expect(AdConfig.bannerId, 'ca-app-pub-3940256099942544/6300978111');
    });
  });
}
