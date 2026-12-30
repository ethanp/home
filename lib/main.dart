import 'package:ethan_sync/ethan_sync.dart';
import 'package:ethan_utils/ethan_utils.dart';

import 'agent_api/home_agent_api_routes.dart';
import 'app_identity.dart';
import 'data/home_schema.dart';
import 'model/home_record.dart';
import 'ui/home_shell.dart';

const _log = ELogger('HomeSync');

void main() {
  SyncedAppLaunch(
    appName: AppIdentity.displayName,
    syncConfig: (preferences) => DotEnvSyncBootstrap.build(
      preferences: preferences,
      appName: AppIdentity.syncAppName,
      powersyncPort: 8090,
      postgrestPort: 3013,
      schema: homeSchema,
      upload: UploadSettings(
        strategy: TieredBatchUploadStrategy(
          dependencies: {
            for (final table in HomeTable.values) table.tableName: const {},
          },
        ),
      ),
      onSyncError: _log.warn,
    ),
    home: const HomeShell(),
    beforeRunApp: (container) => AgentApiServer.startFromEnv(
      defaultPort: HomeAgentApiRoutes.defaultPort,
      mountRoutes: HomeAgentApiRoutes(container: container).mount,
    ),
  ).launch();
}
