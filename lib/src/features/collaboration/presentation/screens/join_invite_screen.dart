// coverage:ignore-file
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_controller.dart';
import '../../../../core/storage/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_colors_context.dart';
import '../../../../core/widgets/content_width.dart';
import '../../../lists/domain/entities/shopping_list.dart';
import '../../../lists/presentation/controllers/lists_controller.dart';
import '../../domain/entities/collaboration_exceptions.dart';

class JoinInviteScreen extends ConsumerStatefulWidget {
  final String token;

  const JoinInviteScreen({super.key, required this.token});

  @override
  ConsumerState<JoinInviteScreen> createState() => _JoinInviteScreenState();
}

class _JoinInviteScreenState extends ConsumerState<JoinInviteScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _errorMessage;
  ShoppingList? _joinedList;

  @override
  void initState() {
    super.initState();
    _loadSavedNickname();
  }

  Future<void> _loadSavedNickname() async {
    try {
      final saved = await AppDatabase.instance.getSetting('user_nickname');
      if (saved != null && saved.isNotEmpty && mounted) {
        _nameController.text = saved;
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _processJoin() async {
    final nickname = _nameController.text.trim();
    if (nickname.isNotEmpty) {
      try {
        await AppDatabase.instance.setSetting('user_nickname', nickname);
      } catch (_) {}
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await ref
          .read(listsControllerProvider.notifier)
          .joinListByInviteToken(
            widget.token,
            displayName: nickname.isNotEmpty ? nickname : null,
          );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _joinedList = list;
      });
    } on ListMemberLimitReachedException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } on InviteExpiredException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } on InvalidInviteException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = ref
            .read(stringsProvider)
            .inviteProcessError(e.toString());
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = ref.watch(stringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final scaffoldBg = context.surfaceColor;
    final cardBg = context.cardSurface;
    final textPrimary = context.primaryTextColor;
    final textSecondary = context.secondaryTextColor;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text(tr.joinListTitle),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: tr.close,
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
      body: ContentWidth(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Card(
              elevation: 0,
              color: cardBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: context.borderColor),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isLoading) ...[
                      SizedBox(
                        width: 52,
                        height: 52,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: context.accentColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        tr.validatingInviteLink,
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr.validatingInviteSubtitle,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: textSecondary,
                        ),
                      ),
                    ] else if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.destructiveColor.withValues(
                            alpha: 0.12,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.group_off_rounded,
                          color: context.destructiveColor,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        tr.couldNotJoinList,
                        textAlign: TextAlign.center,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => context.go('/'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(tr.goHome),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              onPressed: () {
                                setState(() => _errorMessage = null);
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                minimumSize: const Size(0, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(tr.retry),
                            ),
                          ),
                        ],
                      ),
                    ] else if (_joinedList != null) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.syncDoneColor.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle_rounded,
                          color: context.syncDoneColor,
                          size: 44,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        tr.joinedSuccessfully,
                        textAlign: TextAlign.center,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _joinedList!.name,
                        textAlign: TextAlign.center,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: context.accentColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr.joinedListSummary(
                          _joinedList!.items.length,
                          _joinedList!.collaborators.length,
                        ),
                        style: textTheme.bodyMedium?.copyWith(
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        onPressed: () {
                          context.go('/list/${_joinedList!.id}');
                        },
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Text(tr.openList),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ] else ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: context.accentColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.group_add_rounded,
                          color: context.accentColor,
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        tr.joinListTitle,
                        textAlign: TextAlign.center,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr.yourNicknamePrompt,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Form(
                        key: _formKey,
                        child: TextFormField(
                          key: const Key('join_invite_nickname_input'),
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          maxLength: 30,
                          autofocus: true,
                          decoration: InputDecoration(
                            labelText: tr.yourNicknameLabel,
                            hintText: tr.yourNicknameHint,
                            prefixIcon: const Icon(
                              Icons.person_outline_rounded,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onFieldSubmitted: (_) => _processJoin(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const Key('join_invite_submit_button'),
                        onPressed: _processJoin,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: Text(tr.joinAction),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
