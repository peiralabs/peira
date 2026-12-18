import 'package:flutter_test/flutter_test.dart';
import 'package:peira/core/models/grafana_alert.dart';
import 'package:peira/core/providers/cluster_scope_providers.dart';

void main() {
  // Scrape address → node name, as Prometheus' node_uname_info reports it.
  const names = {
    '192.0.2.71:9100': 'node2',
    '198.51.100.40:9100': 'pvehome01',
  };

  GrafanaAlert alert(Map<String, String> labels) =>
      GrafanaAlert(labels: labels, startsAt: DateTime.utc(2026));

  test('an alert resolves to its node by label, then by scrape address', () {
    expect(alertNode(alert({'nodename': 'pvehome03'}), names), 'pvehome03');
    expect(alertNode(alert({'node': 'node4'}), names), 'node4');
    expect(
      alertNode(alert({'instance': '192.0.2.71:9100'}), names),
      'node2',
    );
    // An address Prometheus does not name falls back to its bare host.
    expect(alertNode(alert({'instance': '192.0.2.9:9100'}), names), '192.0.2.9');
    // An alert about no host belongs to every scope.
    expect(alertNode(alert({'alertname': 'Backup missed'}), names), isNull);
  });
}
