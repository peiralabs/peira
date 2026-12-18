import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/grafana_alert.dart';
import '../models/proxmox_node.dart';
import 'metrics_providers.dart';
import 'proxmox_providers.dart';
import 'settings_providers.dart';

part 'cluster_scope_providers.g.dart';

/// Node names that belong to a saved cluster other than the active one.
///
/// One Prometheus/Grafana often watches several clusters, so without this
/// the Home profile shows Office's alerts and machines. Each profile learns
/// its own nodes while it is active (kept with the profile), and anything
/// that resolves to another profile's node is out of scope. Machines no
/// profile claims (a NAS, a UPS) stay in every scope.
@riverpod
Future<Set<String>> foreignClusterNodes(Ref ref) async {
  final store = ref.watch(profileStoreProvider);
  final profiles = await ref.watch(profilesControllerProvider.future);
  final nodesAsync = ref.watch(nodesProvider);
  final active = {
    for (final n in nodesAsync.value ?? const <ProxmoxNode>[]) n.node,
  };
  // Learn only from a settled fetch: right after a switch the node list
  // still holds the previous cluster while it reloads.
  if (!nodesAsync.isLoading && active.isNotEmpty) {
    await store.rememberNodes(profiles.activeId, active);
  }
  final known = await store.knownNodes();
  return {
    for (final e in known.entries)
      if (e.key != profiles.activeId) ...e.value,
  }.difference(active);
}

/// Prometheus scrape address → node name, empty without Prometheus.
@riverpod
Future<Map<String, String>> scrapeNodeNames(Ref ref) async {
  try {
    final api = await ref.watch(prometheusApiProvider.future);
    return await api.nodeNames();
  } on Object {
    return const {};
  }
}

/// The node an alert is about: its `nodename`/`node` label, else its
/// scrape address resolved through [names] (or the bare host), else null.
String? alertNode(GrafanaAlert alert, Map<String, String> names) {
  final l = alert.labels;
  final instance = l['instance'];
  return l['nodename'] ??
      l['node'] ??
      (instance == null ? null : names[instance] ?? instance.split(':').first);
}
