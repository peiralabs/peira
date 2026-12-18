import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../api/grafana_api.dart';
import '../models/grafana_alert.dart';
import 'cluster_scope_providers.dart';
import 'refresh.dart';
import 'settings_providers.dart';

part 'grafana_providers.g.dart';

/// Thrown while no Grafana URL has been entered yet.
class GrafanaNotConfigured implements Exception {
  const GrafanaNotConfigured();
}

@riverpod
Future<GrafanaApi> grafanaApi(Ref ref) async {
  final settings = await ref.watch(settingsControllerProvider.future);
  if (settings.grafanaUrl.isEmpty) throw const GrafanaNotConfigured();
  return GrafanaApi.fromSettings(settings);
}

@riverpod
Future<List<GrafanaAlert>> activeAlerts(Ref ref) async {
  // Scope to the active cluster (see [foreignClusterNodes]). Read without
  // awaiting: until the scope is known, nothing is filtered, so a slow
  // keyring can never hide or stall alerts.
  final foreign = ref.watch(foreignClusterNodesProvider).value ?? const {};
  final names = ref.watch(scrapeNodeNamesProvider).value ?? const {};
  final api = await ref.watch(grafanaApiProvider.future);
  autoRefresh(ref);
  final alerts = await api.getActiveAlerts();
  if (foreign.isEmpty) return alerts;
  return [
    for (final a in alerts)
      if (!foreign.contains(alertNode(a, names))) a,
  ];
}
