import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/brand.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../campaigns/data/campaigns_repository.dart';
import '../../campaigns/ui/campaign_archive_ui.dart';
import '../../campaigns/ui/campaigns_page.dart';
import '../../sessions/data/sessions_repository.dart';
import '../../sessions/ui/next_session_card.dart';

/// "Campañas" tab (Inicio): the next session on top, then the invitations and
/// "Tus campañas". The account and the server live in the "Perfil" tab.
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
              tooltip: canWrite ? 'Importar campaña' : null,
              onPressed: canWrite ? () => importCampaignArchive(context, ref) : null,
              icon: const Icon(Icons.file_upload_outlined),
            ),
          ),
        ],
      ),
      body: Column(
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
    );
  }
}
