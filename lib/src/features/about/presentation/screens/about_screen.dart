import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/services/app_info_service.dart';
import '../../../../core/services/url_launcher_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_colors_context.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/widgets/listix_logo.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  static const String coffeeUrl = 'https://buymeacoffee.com/nmenag';
  static const String feedbackEmail = 'nmena.garzon@gmail.com';
  static const String storeUrl =
      'https://play.google.com/store/apps/details?id=com.nmenag.listix';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(stringsProvider);
    final locale = ref.watch(localeControllerProvider);
    final localeNotifier = ref.read(localeControllerProvider.notifier);
    final currentThemeMode = ref.watch(themeModeControllerProvider);
    final themeNotifier = ref.read(themeModeControllerProvider.notifier);
    final appVersion =
        ref.watch(appVersionProvider).value ?? AppVersionInfo.fallback;
    final urlService = ref.read(urlLauncherServiceProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = context.cardSurface;
    final borderColor = context.borderColor;
    final textTitleColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimary;
    final textSubColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondary;

    return Scaffold(
      appBar: AppBar(
        title: Text(tr.aboutApp),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: tr.back,
          onPressed: () => context.pop(),
        ),
      ),
      body: ContentWidth(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Center(
              child: Column(
                children: [
                  const ListixLogo(size: 72),
                  const SizedBox(height: 12),
                  Text(
                    'Listix',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: textTitleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.primaryContainerColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      tr.versionLabel(
                        appVersion.version,
                        appVersion.buildNumber,
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: context.onPrimaryContainerColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr.appTagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: textSubColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _ActionCard(
              key: const Key('buy_coffee_card'),
              icon: Icons.coffee_rounded,
              iconColor: context.coffeeColor,
              title: tr.buyMeACoffee,
              subtitle: tr.buyMeACoffeeSubtitle,
              onTap: () {
                urlService.openUrl(coffeeUrl);
              },
              cardBg: cardBg,
              borderColor: borderColor,
              titleColor: textTitleColor,
              subColor: textSubColor,
            ),
            const SizedBox(height: 12),
            _ActionCard(
              key: const Key('send_feedback_card'),
              icon: Icons.feedback_outlined,
              iconColor: context.indigoAccentColor,
              title: tr.sendFeedback,
              subtitle: tr.sendFeedbackSubtitle,
              onTap: () {
                urlService.openEmail(feedbackEmail, subject: 'Listix Feedback');
              },
              cardBg: cardBg,
              borderColor: borderColor,
              titleColor: textTitleColor,
              subColor: textSubColor,
            ),
            const SizedBox(height: 12),
            _ActionCard(
              key: const Key('rate_app_card'),
              icon: Icons.star_rate_rounded,
              iconColor: context.starColor,
              title: tr.rateApp,
              subtitle: tr.rateAppSubtitle,
              onTap: () {
                urlService.openUrl(storeUrl);
              },
              cardBg: cardBg,
              borderColor: borderColor,
              titleColor: textTitleColor,
              subColor: textSubColor,
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.palette_outlined,
                        size: 20,
                        color: context.accentColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tr.themeTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textTitleColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final compact =
                          constraints.maxWidth < 360 ||
                          MediaQuery.textScalerOf(context).scale(1.0) > 1.15;
                      ButtonSegment<ThemeMode> buildSegment({
                        required ThemeMode value,
                        required String label,
                        required IconData icon,
                      }) {
                        if (compact) {
                          return ButtonSegment<ThemeMode>(
                            value: value,
                            label: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(icon, size: 18),
                                const SizedBox(height: 4),
                                Text(
                                  label,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          );
                        }
                        return ButtonSegment<ThemeMode>(
                          value: value,
                          icon: Icon(icon, size: 16),
                          label: Text(
                            label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }

                      return SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 6 : 10,
                              vertical: compact ? 10 : 12,
                            ),
                          ),
                          segments: [
                            buildSegment(
                              value: ThemeMode.system,
                              label: tr.themeSystem,
                              icon: Icons.brightness_auto_rounded,
                            ),
                            buildSegment(
                              value: ThemeMode.light,
                              label: tr.themeLight,
                              icon: Icons.light_mode_rounded,
                            ),
                            buildSegment(
                              value: ThemeMode.dark,
                              label: tr.themeDark,
                              icon: Icons.dark_mode_rounded,
                            ),
                          ],
                          selected: {currentThemeMode},
                          onSelectionChanged: (selected) {
                            themeNotifier.setThemeMode(selected.first);
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.language_rounded,
                        size: 20,
                        color: context.accentColor,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        tr.languageTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: textTitleColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<AppLanguage>(
                    segments: [
                      ButtonSegment(
                        value: AppLanguage.es,
                        label: Text(tr.spanish),
                        icon: const Icon(Icons.flag_outlined, size: 16),
                      ),
                      ButtonSegment(
                        value: AppLanguage.en,
                        label: Text(tr.english),
                        icon: const Icon(Icons.flag_outlined, size: 16),
                      ),
                    ],
                    selected: {
                      locale.languageCode == 'en'
                          ? AppLanguage.en
                          : AppLanguage.es,
                    },
                    onSelectionChanged: (selected) {
                      localeNotifier.setLanguage(selected.first);
                    },
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return isDark
                              ? AppColors.primaryDark
                              : AppColors.primaryLight;
                        }
                        return cardBg;
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith((
                        states,
                      ) {
                        if (states.contains(WidgetState.selected)) {
                          return isDark
                              ? AppColors.onPrimary
                              : AppColors.primaryDark;
                        }
                        return textSubColor;
                      }),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _InfoCard(
              icon: Icons.offline_bolt_outlined,
              title: tr.offlineFirstTitle,
              content: tr.offlineFirstStatement,
            ),
            const SizedBox(height: 16),
            _InfoCard(
              icon: Icons.shield_outlined,
              title: tr.privacyPolicy,
              content: tr.privacyStatement,
            ),
            const SizedBox(height: 16),
            _InfoCard(
              icon: Icons.description_outlined,
              title: tr.termsOfService,
              content: tr.termsStatement,
            ),
            const SizedBox(height: 28),
            Center(
              child: Text(
                tr.copyrightFooter(DateTime.now().year),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: context.mutedTextColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color cardBg;
  final Color borderColor;
  final Color titleColor;
  final Color subColor;

  const _ActionCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.cardBg,
    required this.borderColor,
    required this.titleColor,
    required this.subColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: subColor),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right_rounded,
              color: subColor.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = context.cardSurface;
    final borderColor = context.borderColor;
    final textTitleColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimary;
    final textSubColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: context.accentColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textTitleColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(fontSize: 13, color: textSubColor, height: 1.5),
          ),
        ],
      ),
    );
  }
}
