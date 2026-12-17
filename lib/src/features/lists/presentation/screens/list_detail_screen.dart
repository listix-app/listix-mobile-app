// coverage:ignore-file
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_controller.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/services/link_preview_service.dart';
import '../../../../core/services/url_launcher_service.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_colors_context.dart';
import '../../../../core/widgets/empty_state_widget.dart';
import '../../../ads/data/interstitial_ad_service.dart';
import '../../../ads/presentation/controllers/banner_ad_controller.dart';
import '../../../ads/presentation/widgets/banner_ad_widget.dart';
import '../../../collaboration/presentation/controllers/collaboration_controller.dart';
import '../../../collaboration/presentation/widgets/realtime_presence_badge.dart';
import '../../../sync/data/api_sync_service.dart';
import '../../domain/entities/list_type.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/entities/todo_item.dart';
import '../controllers/lists_controller.dart';
import '../widgets/item_editor_sheet.dart';
import '../widgets/list_type_presentation.dart';
import '../widgets/options_tools.dart';
import '../widgets/quick_add_input.dart';
import '../widgets/todo_item_tile.dart';
import 'share_list_sheet.dart';

class ListDetailScreen extends ConsumerStatefulWidget {
  final String listId;

  const ListDetailScreen({super.key, required this.listId});

  @override
  ConsumerState<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends ConsumerState<ListDetailScreen> {
  bool _isCompletedExpanded = true;
  bool _isSearching = false;
  String _itemSearchQuery = '';
  ItemSort _sort = ItemSort.manual;
  bool _favoritesOnly = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final current = ref.read(shoppingListProvider(widget.listId));
        if (current != null && current.canSyncAndShare) {
          ref
              .read(collaborationControllerProvider.notifier)
              .joinListRoom(widget.listId);
          ref.read(apiSyncServiceProvider).subscribeToList(widget.listId);
        }
      }
    });
  }

  @override
  void deactivate() {
    try {
      ref
          .read(collaborationControllerProvider.notifier)
          .leaveListRoom(widget.listId);
      ref.read(apiSyncServiceProvider).unsubscribeFromList(widget.listId);
    } catch (_) {}
    super.deactivate();
  }

  void _handleBackNavigation(BuildContext context) {
    try {
      ref.read(interstitialAdServiceProvider).showInterstitialIfAllowed();
    } catch (_) {}
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  Widget _buildSortMenu(
    ShoppingList list,
    AppStrings tr,
    ItemSort sort,
    bool favoritesOnly,
  ) {
    return PopupMenuButton<Object>(
      key: const Key('item_sort_menu_button'),
      icon: Icon(
        Icons.sort_rounded,
        size: 21,
        color: (sort != ItemSort.manual || favoritesOnly)
            ? context.accentColor
            : null,
      ),
      tooltip: tr.sortItems,
      onSelected: (value) => setState(() {
        if (value is ItemSort) {
          _sort = value;
        } else {
          _favoritesOnly = !_favoritesOnly;
        }
      }),
      itemBuilder: (_) => [
        if (list.type.sortOptions.length > 1)
          for (final option in list.type.sortOptions)
            CheckedPopupMenuItem<Object>(
              key: Key('sort_${option.name}'),
              value: option,
              checked: option == sort,
              child: Text(tr.sortName(option)),
            ),
        if (list.type.supportsFavoritesFilter)
          CheckedPopupMenuItem<Object>(
            key: const Key('filter_favorites'),
            value: 'favorites',
            checked: favoritesOnly,
            child: Text(tr.favoritesOnly),
          ),
      ],
    );
  }

  ListType get _listType =>
      ref.read(shoppingListProvider(widget.listId))?.type ?? ListType.custom;

  List<String> get _attributeNames =>
      ref.read(shoppingListProvider(widget.listId))?.attributeNames ?? const [];

  Future<void> _editItem(TodoItem item) async {
    final updated = await showItemEditorSheet(
      context,
      type: _listType,
      strings: ref.read(stringsProvider),
      draft: item,
      attributeNames: _attributeNames,
      resolvePreview: ref.read(linkPreviewServiceProvider).fetchImageUrl,
    );
    if (updated == null || !mounted) return;
    await ref.read(listsControllerProvider.notifier).updateItemDetails(updated);
  }

  Future<void> _addItemWithDetails(String title) async {
    final created = await showItemEditorSheet(
      context,
      type: _listType,
      strings: ref.read(stringsProvider),
      draft: TodoItem(
        id: '',
        listId: widget.listId,
        title: title,
        createdAt: DateTime.now(),
      ),
      attributeNames: _attributeNames,
      isNew: true,
      resolvePreview: ref.read(linkPreviewServiceProvider).fetchImageUrl,
    );
    if (created == null || !mounted) return;
    await ref
        .read(listsControllerProvider.notifier)
        .addItem(widget.listId, created.title, details: created);
  }

  Widget _buildItemTile(
    ShoppingList list,
    TodoItem item,
    Color listColor, {
    int? reorderIndex,
    DateTime? today,
  }) {
    final notifier = ref.read(listsControllerProvider.notifier);
    return TodoItemTile(
      key: ValueKey(item.id),
      item: item,
      reorderIndex: reorderIndex,
      listType: list.type,
      attributeNames: list.attributeNames,
      strings: ref.read(stringsProvider),
      activeColor: listColor,
      today: today,
      onToggle: () => list.type == ListType.options
          ? notifier.toggleChosenItem(list.id, item.id)
          : notifier.toggleItem(list.id, item.id),
      onDelete: () => _handleDeleteItem(list.id, item.id),
      onEdit: () => _editItem(item),
      onToggleFavorite: () => notifier.updateItemDetails(
        item.copyWith(isFavorite: !item.isFavorite),
      ),
      onOpenLink: () =>
          ref.read(urlLauncherServiceProvider).openUrl(item.url ?? ''),
      onAdjustQuantity: list.type == ListType.market
          ? (delta) => notifier.adjustItemQuantity(list.id, item.id, delta)
          : null,
      onToggleSubtask: list.type == ListType.tasks
          ? (subtaskId) => notifier.toggleSubtask(list.id, item.id, subtaskId)
          : null,
    );
  }

  List<Object> _buildCategoryEntries(List<TodoItem> pending) {
    final order = MarketCatalog.categories;
    String keyOf(TodoItem item) => order.contains(item.category)
        ? item.category!
        : MarketCatalog.uncategorized;
    final groups = <String, List<TodoItem>>{};
    for (final item in pending) {
      groups.putIfAbsent(keyOf(item), () => []).add(item);
    }
    final sortedKeys = groups.keys.toList()
      ..sort((a, b) => order.indexOf(a).compareTo(order.indexOf(b)));
    return [
      for (final key in sortedKeys) ...[key, ...groups[key]!],
    ];
  }

  Future<void> _handleDeleteItem(String listId, String itemId) async {
    final tr = ref.read(stringsProvider);
    final deleted = await ref
        .read(listsControllerProvider.notifier)
        .deleteItemWithUndo(listId, itemId);
    if (deleted != null && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(tr.itemDeleted(deleted.title)),
          behavior: SnackBarBehavior.floating,
          showCloseIcon: true,
          dismissDirection: DismissDirection.horizontal,
          action: SnackBarAction(
            label: tr.undo,
            textColor: AppColors.primaryLight,
            onPressed: () {
              messenger.hideCurrentSnackBar();
              ref.read(listsControllerProvider.notifier).restoreItem(deleted);
            },
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _handleDeleteCompletedItems(String listId, int count) async {
    final tr = ref.read(stringsProvider);
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(tr.deleteCompletedItemsTitle),
            content: Text(tr.deleteCompletedItemsMessage(count)),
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

    if (!confirmed || !mounted) return;

    final deleted = await ref
        .read(listsControllerProvider.notifier)
        .deleteCompletedItemsWithUndo(listId);
    if (deleted.isNotEmpty && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        SnackBar(
          content: Text(tr.completedItemsDeleted(deleted.length)),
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
                  .restoreItems(listId, deleted);
            },
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ShoppingList?>(shoppingListProvider(widget.listId), (
      prev,
      next,
    ) {
      final prevCan = prev?.canSyncAndShare ?? false;
      final nextCan = next?.canSyncAndShare ?? false;
      if (!prevCan && nextCan) {
        ref
            .read(collaborationControllerProvider.notifier)
            .joinListRoom(widget.listId);
        ref.read(apiSyncServiceProvider).subscribeToList(widget.listId);
      } else if (prevCan && !nextCan) {
        ref
            .read(collaborationControllerProvider.notifier)
            .leaveListRoom(widget.listId);
        ref.read(apiSyncServiceProvider).unsubscribeFromList(widget.listId);
      }
    });

    final list = ref.watch(shoppingListProvider(widget.listId));
    final tr = ref.watch(stringsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (list == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: tr.back,
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr.listNotFound,
                style: TextStyle(
                  fontSize: 16,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.pop(),
                child: Text(tr.back),
              ),
            ],
          ),
        ),
      );
    }

    final query = _itemSearchQuery.trim().toLowerCase();
    final pendingItems = list.items.where((i) => !i.isCompleted).toList();
    final completedItems = list.items.where((i) => i.isCompleted).toList();
    final favoritesOnly = list.type.supportsFavoritesFilter && _favoritesOnly;
    final sort = list.type.sortOptions.contains(_sort)
        ? _sort
        : ItemSort.manual;
    final canReorder =
        query.isEmpty && sort == ItemSort.manual && !favoritesOnly;
    final filteredPending = sort.apply(
      pendingItems
          .where(
            (i) =>
                (query.isEmpty || i.title.toLowerCase().contains(query)) &&
                (!favoritesOnly || i.isFavorite),
          )
          .toList(),
    );
    final filteredCompleted = query.isEmpty
        ? completedItems
        : completedItems
              .where((i) => i.title.toLowerCase().contains(query))
              .toList();

    final progress = list.totalCount == 0
        ? 0.0
        : list.completedCount / list.totalCount;
    final listColor = list.color != null
        ? Color(list.color!)
        : AppColors.primary;

    final today = DateTime.now();

    final Widget? completedHeader = filteredCompleted.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: InkWell(
              onTap: () {
                setState(() {
                  _isCompletedExpanded = !_isCompletedExpanded;
                });
              },
              borderRadius: BorderRadius.circular(8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 6.0,
                    horizontal: 4.0,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isCompletedExpanded
                            ? Icons.expand_more
                            : Icons.chevron_right,
                        size: 18,
                        color: context.mutedTextColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tr.completedGroup(filteredCompleted.length),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: context.mutedTextColor,
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        key: const Key('delete_completed_items_button'),
                        onPressed: () => _handleDeleteCompletedItems(
                          list.id,
                          filteredCompleted.length,
                        ),
                        icon: Icon(
                          Icons.delete_sweep_outlined,
                          size: 16,
                          color: context.destructiveColor,
                        ),
                        label: Text(
                          tr.deleteCompletedItems,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.destructiveColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

    final Widget? completedFooter = completedHeader == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              completedHeader,
              if (_isCompletedExpanded)
                ...filteredCompleted.map(
                  (item) => _buildItemTile(list, item, listColor, today: today),
                ),
            ],
          );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: tr.back,
          onPressed: () => _handleBackNavigation(context),
        ),
        title: _isSearching
            ? TextField(
                key: const Key('item_search_input'),
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: tr.searchItemsHint,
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
                    _itemSearchQuery = val;
                  });
                },
              )
            : Text(
                list.name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        actions: [
          IconButton(
            key: const Key('item_search_toggle_button'),
            icon: Icon(
              _isSearching ? Icons.close_rounded : Icons.search_rounded,
              size: 20,
            ),
            tooltip: _isSearching ? tr.closeSearch : tr.searchItems,
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _itemSearchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
          if (!_isSearching) ...[
            if (list.type.sortOptions.length > 1 ||
                list.type.supportsFavoritesFilter)
              _buildSortMenu(list, tr, sort, favoritesOnly),
            IconButton(
              icon: const Icon(Icons.group_add_outlined, size: 21),
              tooltip: tr.shareList,
              onPressed: () => ShareListSheet.show(context, list.id),
            ),
            PopupMenuButton<String>(
              key: const Key('list_detail_more_menu_button'),
              icon: const Icon(Icons.more_vert_rounded, size: 21),
              tooltip: MaterialLocalizations.of(context).showMenuTooltip,
              onSelected: (value) async {
                switch (value) {
                  case 'edit':
                    context.push('/list/${list.id}/edit');
                  case 'duplicate':
                    final confirmed =
                        await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(tr.confirmDuplicateTitle),
                            content: Text(
                              tr.confirmDuplicateMessage(list.name),
                            ),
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
                    final duplicated = await ref
                        .read(listsControllerProvider.notifier)
                        .duplicateList(list.id);
                    if (duplicated != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(tr.listDuplicated),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  case 'delete_completed':
                    _handleDeleteCompletedItems(list.id, completedItems.length);
                }
              },
              itemBuilder: (_) => [
                if (list.isOwner)
                  PopupMenuItem<String>(
                    key: const Key('edit_list_app_bar_button'),
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit_outlined, size: 20),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            tr.rename,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                PopupMenuItem<String>(
                  key: const Key('duplicate_list_app_bar_button'),
                  value: 'duplicate',
                  child: Row(
                    children: [
                      const Icon(Icons.copy_all_outlined, size: 20),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          tr.duplicateListAction,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (completedItems.isNotEmpty)
                  PopupMenuItem<String>(
                    key: const Key('delete_completed_items_app_bar_button'),
                    value: 'delete_completed',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_sweep_outlined,
                          size: 20,
                          color: context.destructiveColor,
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            tr.deleteCompletedItems,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: context.destructiveColor),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: ContentWidth(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: context.surfaceColor,
                border: Border(
                  bottom: BorderSide(color: context.borderColor, width: 1),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        list.items.isEmpty
                            ? tr.noItemsYet
                            : list.type == ListType.options
                            ? tr.optionsCount(list.totalCount)
                            : tr.pendingCountText(
                                list.pendingCount,
                                list.totalCount,
                              ),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const Spacer(),
                      if (list.canSyncAndShare) ...[
                        RealtimePresenceBadge(
                          onTap: () => ShareListSheet.show(context, list.id),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (list.totalCount > 0 && list.type.tracksCompletion)
                        Text(
                          (list.type == ListType.shopping ||
                                      list.type == ListType.market) &&
                                  list.totalPrice > 0
                              ? tr.shoppingTotal(
                                  tr.formatPrice(list.totalPrice),
                                )
                              : tr.percentCompleted((progress * 100).toInt()),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.mutedTextColor,
                          ),
                        ),
                    ],
                  ),
                  if (list.totalCount > 0 && list.type.tracksCompletion) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: context.borderColor,
                        valueColor: AlwaysStoppedAnimation<Color>(listColor),
                        minHeight: 4,
                      ),
                    ),
                  ],
                  if (list.type == ListType.options) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      children: [
                        TextButton.icon(
                          key: const Key('compare_options_button'),
                          onPressed: () => showCompareSheet(context, list.id),
                          icon: const Icon(
                            Icons.table_chart_outlined,
                            size: 18,
                          ),
                          label: Text(tr.compareOptions),
                        ),
                        TextButton.icon(
                          key: const Key('manage_attributes_button'),
                          onPressed: () =>
                              showAttributesDialog(context, list.id),
                          icon: const Icon(Icons.tune_rounded, size: 18),
                          label: Text(tr.manageAttributes),
                        ),
                      ],
                    ),
                  ],
                  if (list.collaborators.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.group_outlined,
                          size: 14,
                          color: context.mutedTextColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${tr.collaborators}:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.mutedTextColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: list.collaborators.map((c) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: context.primaryContainerColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  c.name,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: context.onPrimaryContainerColor,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            Expanded(
              child: list.items.isEmpty
                  ? EmptyStateWidget(
                      icon: list.type.icon,
                      title: tr.emptyItemsTitle,
                      message: tr.emptyItemsMessageFor(list.type),
                    )
                  : (query.isNotEmpty &&
                        filteredPending.isEmpty &&
                        filteredCompleted.isEmpty)
                  ? EmptyStateWidget(
                      icon: Icons.search_off_rounded,
                      title: tr.noSearchResults,
                      message: tr.searchItemsHint,
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        await ref
                            .read(listsControllerProvider.notifier)
                            .manualSync();
                      },
                      color: listColor,
                      child: list.type.isGroupedByCategory
                          ? Builder(
                              builder: (context) {
                                final entries = _buildCategoryEntries(
                                  filteredPending,
                                );
                                return CustomScrollView(
                                  slivers: [
                                    SliverPadding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        12,
                                        16,
                                        0,
                                      ),
                                      sliver: SliverList.builder(
                                        itemCount: entries.length,
                                        itemBuilder: (context, index) {
                                          final entry = entries[index];
                                          if (entry is String) {
                                            return Padding(
                                              key: Key(
                                                'category_header_$entry',
                                              ),
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    4,
                                                    12,
                                                    4,
                                                    6,
                                                  ),
                                              child: Text(
                                                tr
                                                    .categoryName(entry)
                                                    .toUpperCase(),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.6,
                                                  color: context.mutedTextColor,
                                                ),
                                              ),
                                            );
                                          }
                                          return _buildItemTile(
                                            list,
                                            entry as TodoItem,
                                            listColor,
                                            today: today,
                                          );
                                        },
                                      ),
                                    ),
                                    if (completedHeader != null)
                                      SliverPadding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        sliver: SliverToBoxAdapter(
                                          child: completedHeader,
                                        ),
                                      ),
                                    if (completedHeader != null &&
                                        _isCompletedExpanded)
                                      SliverPadding(
                                        padding: const EdgeInsets.fromLTRB(
                                          16,
                                          0,
                                          16,
                                          12,
                                        ),
                                        sliver: SliverList.builder(
                                          itemCount: filteredCompleted.length,
                                          itemBuilder: (context, index) =>
                                              _buildItemTile(
                                                list,
                                                filteredCompleted[index],
                                                listColor,
                                                today: today,
                                              ),
                                        ),
                                      )
                                    else
                                      const SliverPadding(
                                        padding: EdgeInsets.only(bottom: 12),
                                      ),
                                  ],
                                );
                              },
                            )
                          : ReorderableListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              itemCount: filteredPending.length,
                              buildDefaultDragHandles: false,
                              proxyDecorator: (child, index, animation) {
                                return Material(
                                  elevation: 4,
                                  shadowColor: Colors.black.withValues(
                                    alpha: 0.25,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  color: Colors.transparent,
                                  child: child,
                                );
                              },
                              onReorderItem: (oldIndex, newIndex) {
                                if (!canReorder) return;
                                HapticFeedback.selectionClick();
                                ref
                                    .read(listsControllerProvider.notifier)
                                    .reorderItems(list.id, oldIndex, newIndex);
                              },
                              itemBuilder: (context, index) {
                                return _buildItemTile(
                                  list,
                                  filteredPending[index],
                                  listColor,
                                  reorderIndex: canReorder ? index : null,
                                  today: today,
                                );
                              },
                              footer: completedFooter,
                            ),
                    ),
            ),

            QuickAddInput(
              autoFocus: list.items.isEmpty,
              hintText: tr.quickAddHint,
              tooltip: tr.quickAddTooltip,
              onAdd: (title) {
                ref
                    .read(listsControllerProvider.notifier)
                    .addItem(list.id, title);
              },
              onAddWithDetails: _addItemWithDetails,
              detailsTooltip: tr.addWithDetails,
            ),
          ],
        ),
      ),
      bottomNavigationBar: switch (ref.watch(detailBannerAdProvider)) {
        BannerAdStatus.loaded ||
        BannerAdStatus.loading => const BannerAdWidget(isDetail: true),
        BannerAdStatus.disabled || BannerAdStatus.failed => null,
      },
    );
  }
}
