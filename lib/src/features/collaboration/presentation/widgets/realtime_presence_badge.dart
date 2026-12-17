import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/locale_controller.dart';
import '../../../../core/theme/app_colors_context.dart';
import '../../domain/repositories/collaboration_repository.dart';
import '../controllers/collaboration_controller.dart';

class RealtimePresenceBadge extends ConsumerWidget {
  final VoidCallback? onTap;

  const RealtimePresenceBadge({super.key, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(collaborationControllerProvider);
    final tr = ref.watch(stringsProvider);

    final (dotColor, badgeBg, label) = switch (state.status) {
      CollaborationStatus.connected => (
        context.syncDoneColor,
        context.syncDoneContainerColor,
        state.onlineCount > 1
            ? '${tr.realtimeLive} (${state.onlineCount})'
            : tr.realtimeLive,
      ),
      CollaborationStatus.connecting => (
        context.syncPendingColor,
        context.syncPendingContainerColor,
        tr.realtimeConnecting,
      ),
      CollaborationStatus.error => (
        context.destructiveColor,
        context.destructiveContainerColor,
        tr.realtimeDisconnected,
      ),
      CollaborationStatus.disconnected => (
        context.offlineColor,
        context.offlineContainerColor,
        tr.realtimeDisconnected,
      ),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Center(
          widthFactor: 1.0,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: dotColor.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                    boxShadow: state.status == CollaborationStatus.connected
                        ? [
                            BoxShadow(
                              color: dotColor.withValues(alpha: 0.5),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: dotColor,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
