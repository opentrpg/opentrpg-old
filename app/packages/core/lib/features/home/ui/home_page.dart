import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/brand.dart';
import '../../../core/theme/style_background.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_repository.dart';
import '../../campaigns/ui/campaign_archive_ui.dart';
import '../../campaigns/ui/campaigns_page.dart';
import '../../sessions/data/sessions_repository.dart';
import '../../sessions/ui/next_session_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      key: const Key('home-page'),
      appBar: AppBar(
        title: const BrandLockup(size: 22),
        actions: [
          OfflineAware(
            builder: (context, canWrite) => IconButton(
              key: const Key('campaigns-import'),
              tooltip: canWrite ? context.l10n.homeImportCampaign : null,
              onPressed: canWrite ? () => importCampaignArchive(context, ref) : null,
              icon: const Icon(Icons.file_upload_outlined),
            ),
          ),
        ],
      ),
      body: StyleBackground(
        child: Column(
          children: [
            OfflineBanner(
              scopes: [
                staleExact(CampaignsRepository.listPath),
                staleTree(SessionsRepository.mySessionsPath),
              ],
            ),
            const NextSessionCard(),
            const Expanded(child: CampaignsPage()),
          ],
        ),
      ),
    );
  }
}
