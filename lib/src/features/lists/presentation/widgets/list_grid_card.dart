import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_colors_context.dart';
import '../../domain/entities/list_type.dart';
import '../../domain/entities/shopping_list.dart';
import 'list_type_presentation.dart';

class ListGridCard extends StatelessWidget {
  final ShoppingList list;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onArchive;
  final VoidCallback? onUnarchive;
  final VoidCallback? onToggleStar;
  final VoidCallback? onDuplicate;
  final AppStrings? strings;

  const ListGridCard({
    super.key,
    required this.list,
    required this.onTap,
    this.onDelete,
    this.onArchive,
    this.onUnarchive,
    this.onToggleStar,
    this.onDuplicate,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final tr = strings ?? AppStrings(AppLanguage.es);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor = list.isStarred
        ? AppColors.star.withValues(alpha: 0.5)
        : (context.borderColor);
    final textTitleColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimary;
    final textSubColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondary;

    final badgeText = list.totalCount == 0
        ? tr.noItemsBadge
        : list.type == ListType.options
        ? tr.optionsCount(list.totalCount)
        : list.pendingCount == 0
        ? tr.allDoneBadge
        : tr.pendingBadge(list.progressText);

    final listColor = list.color != null
        ? Color(list.color!)
        : list.type.accentColorFor(Theme.of(context).brightness);
    final secondarySummary = tr.listCardSecondarySummary(list);

    return Card(
      elevation: 0,
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: list.isStarred ? 1.5 : 1.0),
      ),
      child: Semantics(
        button: true,
        label: list.name,
        child: InkWell(
          onTap: onTap,
          onLongPress: onDelete,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (list.type != ListType.custom) ...[
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: listColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(list.type.icon, size: 14, color: listColor),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: list.pendingCount == 0 && list.totalCount > 0
                              ? listColor.withValues(alpha: 0.16)
                              : (context.surfaceColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badgeText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: list.pendingCount == 0 && list.totalCount > 0
                                ? listColor
                                : textSubColor,
                          ),
                        ),
                      ),
                    ),
                    if (onToggleStar != null)
                      IconButton(
                        icon: Icon(
                          list.isStarred
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 20,
                          color: list.isStarred
                              ? AppColors.star
                              : (context.mutedTextColor),
                        ),
                        tooltip: list.isStarred ? tr.unstarList : tr.starList,
                        onPressed: onToggleStar,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        padding: const EdgeInsets.all(8),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (list.color != null) ...[
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Color(list.color!),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            list.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: textTitleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (secondarySummary != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        secondarySummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: listColor,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: list.completionProgress,
                        backgroundColor: context.surfaceColor,
                        valueColor: AlwaysStoppedAnimation<Color>(listColor),
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${list.completedCount}/${list.totalCount}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: textSubColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (onDuplicate != null)
                              IconButton(
                                key: ValueKey('duplicate_grid_${list.id}'),
                                icon: const Icon(
                                  Icons.copy_all_rounded,
                                  size: 18,
                                ),
                                tooltip: tr.duplicateListAction,
                                onPressed: onDuplicate,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: const EdgeInsets.all(6),
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            if (onArchive != null)
                              IconButton(
                                icon: const Icon(
                                  Icons.archive_outlined,
                                  size: 18,
                                ),
                                tooltip: tr.archiveListAction,
                                onPressed: onArchive,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: const EdgeInsets.all(6),
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            if (onUnarchive != null)
                              IconButton(
                                icon: const Icon(
                                  Icons.unarchive_outlined,
                                  size: 18,
                                ),
                                tooltip: tr.unarchiveListAction,
                                onPressed: onUnarchive,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: const EdgeInsets.all(6),
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            if (onDelete != null)
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: context.destructiveColor,
                                ),
                                tooltip: tr.delete,
                                onPressed: onDelete,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                padding: const EdgeInsets.all(6),
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
