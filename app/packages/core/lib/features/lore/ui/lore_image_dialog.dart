import 'package:material_ui/material_ui.dart';

import '../../../core/files/authenticated_image.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

void showLoreImage(BuildContext context, LoreAttachment image) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog.fullscreen(
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              maxScale: 6,
              child: AuthenticatedImage(url: image.url, fit: BoxFit.contain),
            ),
          ),
          if (image.caption != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Text(
                image.caption!,
                textAlign: TextAlign.center,
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
            ),
          Positioned(
            top: 8,
            right: 8,
            child: IconButton.filledTonal(
              tooltip: dialogContext.l10n.loreEntryClose,
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ),
        ],
      ),
    ),
  );
}
