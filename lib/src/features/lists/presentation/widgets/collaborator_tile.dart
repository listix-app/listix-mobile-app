import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_colors_context.dart';
import '../../domain/entities/collaborator.dart';

class CollaboratorTile extends StatelessWidget {
  final Collaborator collaborator;
  final VoidCallback? onRemove;
  final ValueChanged<CollaboratorRole>? onRoleChanged;
  final String ownerLabel;
  final String adminLabel;
  final String memberLabel;
  final String removeTooltip;
  final String changeRoleTooltip;

  const CollaboratorTile({
    super.key,
    required this.collaborator,
    this.onRemove,
    this.onRoleChanged,
    this.ownerLabel = 'Dueño',
    this.adminLabel = 'Admin',
    this.memberLabel = 'Colaborador',
    this.removeTooltip = 'Quitar colaborador',
    this.changeRoleTooltip = 'Cambiar rol',
  });

  Widget _buildRoleBadge(BuildContext context) {
    if (collaborator.isOwner) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: context.primaryContainerColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          ownerLabel,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: context.onPrimaryContainerColor,
          ),
        ),
      );
    }

    final isAdmin = collaborator.role == CollaboratorRole.admin;
    final badgeFg = isAdmin ? context.roleAdminColor : context.roleMemberColor;
    final badgeBg = isAdmin
        ? context.roleAdminContainerColor
        : context.offlineContainerColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isAdmin ? adminLabel : memberLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: badgeFg,
            ),
          ),
          if (onRoleChanged != null) ...[
            const SizedBox(width: 2),
            Icon(Icons.arrow_drop_down_rounded, size: 14, color: badgeFg),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasValidEmail =
        collaborator.email.trim().isNotEmpty &&
        !collaborator.email.endsWith('.local') &&
        !collaborator.email.toLowerCase().contains('fake');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: context.primaryContainerColor,
            child: Text(
              collaborator.initials,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: context.onPrimaryContainerColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  collaborator.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.primaryTextColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (hasValidEmail) ...[
                  const SizedBox(height: 2),
                  Text(
                    collaborator.email,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.secondaryTextColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (collaborator.isOwner)
            _buildRoleBadge(context)
          else ...[
            if (onRoleChanged != null)
              PopupMenuButton<CollaboratorRole>(
                key: ValueKey('change_role_${collaborator.id}'),
                tooltip: changeRoleTooltip,
                initialValue: collaborator.role,
                onSelected: onRoleChanged,
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: CollaboratorRole.owner,
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          size: 16,
                          color: context.accentColor,
                        ),
                        const SizedBox(width: 8),
                        Text(ownerLabel),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: CollaboratorRole.admin,
                    child: Row(
                      children: [
                        Icon(
                          Icons.shield_rounded,
                          size: 16,
                          color: context.roleAdminColor,
                        ),
                        const SizedBox(width: 8),
                        Text(adminLabel),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: CollaboratorRole.member,
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_rounded,
                          size: 16,
                          color: context.roleMemberColor,
                        ),
                        const SizedBox(width: 8),
                        Text(memberLabel),
                      ],
                    ),
                  ),
                ],
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  child: Center(child: _buildRoleBadge(context)),
                ),
              )
            else
              _buildRoleBadge(context),
            if (onRemove != null)
              IconButton(
                icon: Icon(
                  Icons.close,
                  size: 18,
                  color: context.mutedTextColor,
                ),
                onPressed: onRemove,
                tooltip: removeTooltip,
              ),
          ],
        ],
      ),
    );
  }
}
