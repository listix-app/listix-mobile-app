import 'package:material_ui/material_ui.dart';

import '../localization/generated/app_localizations.dart';
import '../theme/app_colors_context.dart';

class SyncIndicator extends StatelessWidget {
  final bool isSynced;
  final double size;
  final bool showTooltip;
  final String? tooltip;

  const SyncIndicator({
    super.key,
    required this.isSynced,
    this.size = 7.0,
    this.showTooltip = true,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    if (isSynced) {
      return const SizedBox.shrink();
    }

    final indicator = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.syncPendingColor,
        shape: BoxShape.circle,
      ),
    );

    if (!showTooltip) {
      return indicator;
    }

    final message =
        tooltip ??
        Localizations.of<AppLocalizations>(
          context,
          AppLocalizations,
        )?.pendingSyncTooltip ??
        '';
    return Tooltip(message: message, child: indicator);
  }
}
