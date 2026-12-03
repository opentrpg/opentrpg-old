import 'package:opentrpg_core/features/home/data/server_info.dart';
import 'package:opentrpg_core/features/home/data/server_info_repository.dart';

export 'fakes_admin.dart';
export 'fakes_auth.dart';
export 'fakes_campaigns.dart';
export 'fakes_campaigns_base.dart';
export 'fakes_server.dart';

final fakeServerInfoOverride = serverInfoProvider.overrideWith(
  (ref) async => const ServerInfo(name: 'opentrpg-api', version: '0.1.0'),
);
