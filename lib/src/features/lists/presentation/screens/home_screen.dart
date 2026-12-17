import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/content_width.dart';

import '../../../../core/config/app_environment.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_colors_context.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../../core/widgets/listix_logo.dart';
import '../../../ads/presentation/controllers/banner_ad_controller.dart';
import '../../../ads/presentation/widgets/banner_ad_widget.dart';
import '../../../collaboration/presentation/widgets/join_list_dialog.dart';
import '../../domain/entities/list_type.dart';
import '../../domain/entities/shopping_list.dart';
import '../controllers/list_layout_controller.dart';
import '../controllers/lists_controller.dart';
import '../widgets/list_card.dart';
import '../widgets/list_grid_card.dart';
import '../widgets/list_type_presentation.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String _searchQuery = '';
  int _selectedTab = 0;
  ListType? _selectedTypeFilter;
  bool _onlyCompletedFilter = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesSearch(ShoppingList list, String query) {
    if (list.name.toLowerCase().contains(query)) return true;
    for (final item in list.items) {
      if (item.title.toLowerCase().contains(query)) return true;
      if ((item.description ?? '').toLowerCase().contains(query)) return true;
      if ((item.notes ?? '').toLowerCase().contains(query)) return true;
    }
    return false;
  }

  Future<void> _handleDuplicateList(
    BuildContext context,
    ShoppingList list,
    AppStrings tr,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(tr.confirmDuplicateTitle),
            content: Text(tr.confirmDuplicateMessage(list.name)),
            actions: [
              TextButton(
                onPressed: () => ctx.pop(false),
                child: Text(tr.cancel),
              ),
              FilledButton(
                key: const Key('confirm_duplicate_list_button'),
                onPressed: () => ctx.pop(true),
                child: Text(tr.duplicateListAction),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !context.mounted) return;

    final copyName = '${list.name} (2)';
    final copy = await ref
        .read(listsControllerProvider.notifier)
        .duplicateList(list.id, customName: copyName);
    if (copy != null && context.mounted) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(tr.listDuplicated),
          behavior: SnackBarBehavior.floating,
          showCloseIcon: true,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _handleDeleteList(
    BuildContext context,
    ShoppingList list,
    AppStrings tr,
  ) async {
    final title = list.isOwner ? tr.deleteListTitle : tr.leaveListTitle;
    final message = list.isOwner
        ? tr.deleteListMessage(list.name)
        : tr.leaveListMessage(list.name);
    final actionLabel = list.isOwner ? tr.delete : tr.leave;

    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => ctx.pop(false),
                child: Text(tr.cancel),
              ),
              FilledButton(
                onPressed: () => ctx.pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.delete,
                ),
                child: Text(actionLabel),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      final deleted = await ref
          .read(listsControllerProvider.notifier)
          .deleteListWithUndo(list.id);
      if (deleted != null && context.mounted) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text(tr.listDeleted(deleted.name)),
            behavior: SnackBarBehavior.floating,
            showCloseIcon: true,
            dismissDirection: DismissDirection.horizontal,
            action: SnackBarAction(
              label: tr.undo,
              textColor: AppColors.primaryLight,
              onPressed: () {
                messenger.hideCurrentSnackBar();
                ref.read(listsControllerProvider.notifier).restoreList(deleted);
              },
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _handleArchiveList(
    BuildContext context,
    ShoppingList list,
    AppStrings tr,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(tr.confirmArchiveTitle),
            content: Text(tr.confirmArchiveMessage(list.name)),
            actions: [
              TextButton(
                onPressed: () => ctx.pop(false),
                child: Text(tr.cancel),
              ),
              FilledButton(
                onPressed: () => ctx.pop(true),
                child: Text(tr.archiveListAction),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed) return;

    await ref.read(listsControllerProvider.notifier).archiveList(list.id);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(tr.listArchived),
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true,
        dismissDirection: DismissDirection.horizontal,
        action: SnackBarAction(
          label: tr.undo,
          textColor: AppColors.primaryLight,
          onPressed: () {
            messenger.hideCurrentSnackBar();
            ref.read(listsControllerProvider.notifier).unarchiveList(list.id);
          },
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _handleUnarchiveList(
    BuildContext context,
    ShoppingList list,
    AppStrings tr,
  ) async {
    await ref.read(listsControllerProvider.notifier).unarchiveList(list.id);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text(tr.listUnarchived),
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true,
        dismissDirection: DismissDirection.horizontal,
        action: SnackBarAction(
          label: tr.undo,
          textColor: AppColors.primaryLight,
          onPressed: () {
            messenger.hideCurrentSnackBar();
            ref.read(listsControllerProvider.notifier).archiveList(list.id);
          },
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Future<void> _handleDeleteAllArchivedLists(
    BuildContext context,
    List<ShoppingList> archivedLists,
    AppStrings tr,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(tr.deleteArchivedListsTitle),
            content: Text(tr.deleteArchivedListsMessage(archivedLists.length)),
            actions: [
              TextButton(
                onPressed: () => ctx.pop(false),
                child: Text(tr.cancel),
              ),
              FilledButton(
                onPressed: () => ctx.pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.delete,
                ),
                child: Text(tr.delete),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed && context.mounted) {
      final deleted = await ref
          .read(listsControllerProvider.notifier)
          .deleteArchivedListsWithUndo();
      if (deleted.isNotEmpty && context.mounted) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(
            content: Text(tr.archivedListsDeleted(deleted.length)),
            behavior: SnackBarBehavior.floating,
            showCloseIcon: true,
            dismissDirection: DismissDirection.horizontal,
            action: SnackBarAction(
              label: tr.undo,
              textColor: AppColors.primaryLight,
              onPressed: () {
                messenger.hideCurrentSnackBar();
                ref
                    .read(listsControllerProvider.notifier)
                    .restoreLists(deleted);
              },
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final listsAsync = ref.watch(listsControllerProvider);
    final tr = ref.watch(stringsProvider);
    final layoutMode = ref.watch(listLayoutControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allArchivedLists =
        listsAsync.value?.where((l) => l.isArchived).toList() ?? const [];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: _isSearching
            ? TextField(
                key: const Key('list_search_input'),
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: tr.searchListsHint,
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: context.mutedTextColor),
                ),
                style: TextStyle(
                  fontSize: 16,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimary,
                ),
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
              )
            : const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListixLogo(size: 28, showWordmark: true, fontSize: 22),
                  _EnvironmentBadge(),
                ],
              ),
        actions: [
          IconButton(
            key: const Key('list_search_toggle_button'),
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
              size: 22,
            ),
            tooltip: _isSearching ? tr.closeSearch : tr.searchLists,
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
          if (!_isSearching) ...[
            if (_selectedTab == 1 && allArchivedLists.isNotEmpty)
              IconButton(
                key: const Key('delete_all_archived_lists_app_bar_button'),
                icon: const Icon(Icons.delete_sweep_outlined, size: 22),
                tooltip: tr.deleteAllArchivedLists,
                onPressed: () => _handleDeleteAllArchivedLists(
                  context,
                  allArchivedLists,
                  tr,
                ),
              ),
            IconButton(
              key: const Key('join_list_button'),
              icon: const Icon(Icons.group_add_outlined, size: 22),
              tooltip: tr.joinList,
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => const JoinListDialog(),
                );
              },
            ),
            IconButton(
              key: const Key('layout_toggle_button'),
              icon: Icon(
                layoutMode == ListLayoutMode.list
                    ? Icons.grid_view_rounded
                    : Icons.view_agenda_outlined,
                size: 22,
              ),
              tooltip: tr.switchLayout,
              onPressed: () {
                ref.read(listLayoutControllerProvider.notifier).toggleLayout();
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined, size: 22),
              tooltip: tr.settings,
              onPressed: () => context.push('/settings'),
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: listsAsync.when(
        data: (lists) {
          if (lists.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.checklist_rounded,
              title: tr.emptyListsTitle,
              message: tr.emptyListsMessage,
              actionLabel: tr.createFirstList,
              onAction: () => context.push('/lists/new'),
            );
          }

          final activeLists = lists.where((l) => !l.isArchived).toList();
          final archivedLists = lists.where((l) => l.isArchived).toList();
          final currentTabLists = _selectedTab == 0
              ? activeLists
              : archivedLists;

          final query = _searchQuery.trim().toLowerCase();
          final isFiltering =
              query.isNotEmpty ||
              _selectedTypeFilter != null ||
              _onlyCompletedFilter;

          final displayedLists = currentTabLists.where((l) {
            if (_selectedTypeFilter != null && l.type != _selectedTypeFilter) {
              return false;
            }
            if (_onlyCompletedFilter && !l.isFullyCompleted) {
              return false;
            }
            if (query.isNotEmpty && !_matchesSearch(l, query)) {
              return false;
            }
            return true;
          }).toList();

          final segmentedTabs = Padding(
            padding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                key: const Key('lists_tab_segmented_button'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment<int>(
                    value: 0,
                    label: Text(
                      '${tr.activeLists} (${activeLists.length})',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                    icon: const Icon(Icons.list_alt_rounded, size: 16),
                  ),
                  ButtonSegment<int>(
                    value: 1,
                    label: Text(
                      '${tr.archivedLists} (${archivedLists.length})',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                    ),
                    icon: const Icon(Icons.archive_outlined, size: 16),
                  ),
                ],
                selected: {_selectedTab},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    _selectedTab = newSelection.first;
                  });
                },
              ),
            ),
          );

          final filterBar = SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 4, right: 4, bottom: 12),
            child: Row(
              children: [
                FilterChip(
                  key: const Key('home_filter_all'),
                  label: Text(tr.filterAllTypes),
                  selected:
                      _selectedTypeFilter == null && !_onlyCompletedFilter,
                  onSelected: (_) {
                    setState(() {
                      _selectedTypeFilter = null;
                      _onlyCompletedFilter = false;
                    });
                  },
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 6),
                FilterChip(
                  key: const Key('home_filter_completed'),
                  avatar: const Icon(Icons.task_alt_rounded, size: 16),
                  label: Text(tr.filterCompletedLists),
                  selected: _onlyCompletedFilter,
                  onSelected: (selected) {
                    setState(() {
                      _onlyCompletedFilter = selected;
                    });
                  },
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 6),
                for (final type in ListType.primaryTypes) ...[
                  FilterChip(
                    key: Key('home_filter_type_${type.name}'),
                    avatar: Icon(
                      type.icon,
                      size: 16,
                      color: type.accentColorFor(Theme.of(context).brightness),
                    ),
                    label: Text(tr.listTypeName(type)),
                    selected: _selectedTypeFilter == type,
                    onSelected: (selected) {
                      setState(() {
                        _selectedTypeFilter = selected ? type : null;
                      });
                    },
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
          );

          final header = Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 10, top: 4),
            child: Row(
              children: [
                Text(
                  tr.myLists,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.cardDark : AppColors.borderLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${lists.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                if (_selectedTab == 1 && archivedLists.isNotEmpty)
                  TextButton.icon(
                    key: const Key('delete_all_archived_lists_button'),
                    icon: Icon(
                      Icons.delete_sweep_outlined,
                      size: 18,
                      color: context.destructiveColor,
                    ),
                    label: Text(
                      tr.deleteAllArchivedLists,
                      style: TextStyle(
                        color: context.destructiveColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () => _handleDeleteAllArchivedLists(
                      context,
                      archivedLists,
                      tr,
                    ),
                  ),
              ],
            ),
          );

          final topSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [header, segmentedTabs, filterBar],
          );

          final bottomInset = MediaQuery.paddingOf(context).bottom;

          if (isFiltering && displayedLists.isEmpty) {
            return ContentWidth(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
                children: [
                  topSection,
                  const SizedBox(height: 24),
                  EmptyStateWidget(
                    icon: Icons.search_off_rounded,
                    title: tr.noSearchResults,
                    message: tr.searchListsHint,
                  ),
                ],
              ),
            );
          }

          if (_selectedTab == 1 && archivedLists.isEmpty) {
            return ContentWidth(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
                children: [
                  topSection,
                  const SizedBox(height: 24),
                  EmptyStateWidget(
                    icon: Icons.archive_outlined,
                    title: tr.emptyArchivedTitle,
                    message: tr.emptyArchivedMessage,
                  ),
                ],
              ),
            );
          }

          if (_selectedTab == 0 && activeLists.isEmpty) {
            return ContentWidth(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
                children: [
                  topSection,
                  const SizedBox(height: 24),
                  EmptyStateWidget(
                    icon: Icons.checklist_rounded,
                    title: tr.emptyListsTitle,
                    message: tr.emptyListsMessage,
                    actionLabel: tr.createFirstList,
                    onAction: () => context.push('/lists/new'),
                  ),
                ],
              ),
            );
          }

          if (layoutMode == ListLayoutMode.grid) {
            return RefreshIndicator(
              onRefresh: () async {
                await ref.read(listsControllerProvider.notifier).manualSync();
              },
              color: context.accentColor,
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    sliver: SliverToBoxAdapter(child: topSection),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, 88 + bottomInset),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 260,
                        mainAxisExtent:
                            (232 * MediaQuery.textScalerOf(context).scale(1.0))
                                .clamp(232.0, 340.0),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final list = displayedLists[index];
                        return ListGridCard(
                          key: ValueKey('grid_card_${list.id}'),
                          list: list,
                          strings: tr,
                          onTap: () => context.push('/list/${list.id}'),
                          onDuplicate: () =>
                              _handleDuplicateList(context, list, tr),
                          onToggleStar: _selectedTab == 0
                              ? () {
                                  ref
                                      .read(listsControllerProvider.notifier)
                                      .toggleStar(list.id);
                                }
                              : null,
                          onArchive: (_selectedTab == 0 && list.isOwner)
                              ? () => _handleArchiveList(context, list, tr)
                              : null,
                          onUnarchive: _selectedTab == 1
                              ? () => _handleUnarchiveList(context, list, tr)
                              : null,
                          onDelete: () => _handleDeleteList(context, list, tr),
                        );
                      }, childCount: displayedLists.length),
                    ),
                  ),
                ],
              ),
            );
          }

          return ContentWidth(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(listsControllerProvider.notifier).manualSync();
              },
              color: context.accentColor,
              child: ReorderableListView.builder(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 88 + bottomInset),
                itemCount: displayedLists.length,
                buildDefaultDragHandles: false,
                proxyDecorator: (child, index, animation) {
                  return Material(
                    elevation: 4,
                    shadowColor: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.transparent,
                    child: child,
                  );
                },
                onReorderItem: (oldIndex, newIndex) {
                  if (_selectedTab != 0 || isFiltering) return;
                  HapticFeedback.selectionClick();
                  ref
                      .read(listsControllerProvider.notifier)
                      .reorderLists(oldIndex, newIndex);
                },
                header: topSection,
                itemBuilder: (context, index) {
                  final list = displayedLists[index];
                  return Dismissible(
                    key: ValueKey(list.id),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (_) async {
                      final title = list.isOwner
                          ? tr.deleteListTitle
                          : tr.leaveListTitle;
                      final message = list.isOwner
                          ? tr.deleteListMessage(list.name)
                          : tr.leaveListMessage(list.name);
                      final actionLabel = list.isOwner ? tr.delete : tr.leave;

                      return await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text(title),
                              content: Text(message),
                              actions: [
                                TextButton(
                                  onPressed: () => ctx.pop(false),
                                  child: Text(tr.cancel),
                                ),
                                FilledButton(
                                  onPressed: () => ctx.pop(true),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.delete,
                                  ),
                                  child: Text(actionLabel),
                                ),
                              ],
                            ),
                          ) ??
                          false;
                    },
                    onDismissed: (_) async {
                      final deleted = await ref
                          .read(listsControllerProvider.notifier)
                          .deleteListWithUndo(list.id);
                      if (deleted != null && context.mounted) {
                        final messenger = ScaffoldMessenger.of(context);
                        messenger.clearSnackBars();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(tr.listDeleted(deleted.name)),
                            behavior: SnackBarBehavior.floating,
                            showCloseIcon: true,
                            dismissDirection: DismissDirection.horizontal,
                            action: SnackBarAction(
                              label: tr.undo,
                              textColor: AppColors.primaryLight,
                              onPressed: () {
                                messenger.hideCurrentSnackBar();
                                ref
                                    .read(listsControllerProvider.notifier)
                                    .restoreList(deleted);
                              },
                            ),
                            duration: const Duration(seconds: 4),
                          ),
                        );
                      }
                    },
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: context.destructiveContainerColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: context.destructiveColor,
                        size: 24,
                      ),
                    ),
                    child: ListCard(
                      key: ValueKey('card_${list.id}'),
                      list: list,
                      strings: tr,
                      reorderIndex: (_selectedTab == 0 && !isFiltering)
                          ? index
                          : null,
                      onTap: () => context.push('/list/${list.id}'),
                      onDuplicate: () =>
                          _handleDuplicateList(context, list, tr),
                      onToggleStar: _selectedTab == 0
                          ? () {
                              ref
                                  .read(listsControllerProvider.notifier)
                                  .toggleStar(list.id);
                            }
                          : null,
                      onArchive: (_selectedTab == 0 && list.isOwner)
                          ? () => _handleArchiveList(context, list, tr)
                          : null,
                      onUnarchive: _selectedTab == 1
                          ? () => _handleUnarchiveList(context, list, tr)
                          : null,
                    ),
                  );
                },
              ),
            ),
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(tr.errorPrefix(err.toString())),
          ),
        ),
      ),
      bottomNavigationBar: switch (ref.watch(bannerAdProvider)) {
        BannerAdStatus.loaded ||
        BannerAdStatus.loading => const BannerAdWidget(),
        BannerAdStatus.disabled || BannerAdStatus.failed => null,
      },
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/lists/new'),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          tr.newList,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
    );
  }
}

class _EnvironmentBadge extends StatelessWidget {
  const _EnvironmentBadge();

  @override
  Widget build(BuildContext context) {
    final label = AppEnvironmentConfig.current.badgeLabel;
    if (label == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: context.accentColor,
          ),
        ),
      ),
    );
  }
}
