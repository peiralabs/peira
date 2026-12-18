// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cluster_scope_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Node names that belong to a saved cluster other than the active one.
///
/// One Prometheus/Grafana often watches several clusters, so without this
/// the Home profile shows Office's alerts and machines. Each profile learns
/// its own nodes while it is active (kept with the profile), and anything
/// that resolves to another profile's node is out of scope. Machines no
/// profile claims (a NAS, a UPS) stay in every scope.

@ProviderFor(foreignClusterNodes)
final foreignClusterNodesProvider = ForeignClusterNodesProvider._();

/// Node names that belong to a saved cluster other than the active one.
///
/// One Prometheus/Grafana often watches several clusters, so without this
/// the Home profile shows Office's alerts and machines. Each profile learns
/// its own nodes while it is active (kept with the profile), and anything
/// that resolves to another profile's node is out of scope. Machines no
/// profile claims (a NAS, a UPS) stay in every scope.

final class ForeignClusterNodesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// Node names that belong to a saved cluster other than the active one.
  ///
  /// One Prometheus/Grafana often watches several clusters, so without this
  /// the Home profile shows Office's alerts and machines. Each profile learns
  /// its own nodes while it is active (kept with the profile), and anything
  /// that resolves to another profile's node is out of scope. Machines no
  /// profile claims (a NAS, a UPS) stay in every scope.
  ForeignClusterNodesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'foreignClusterNodesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$foreignClusterNodesHash();

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return foreignClusterNodes(ref);
  }
}

String _$foreignClusterNodesHash() =>
    r'8db711d7c349be1d2a04feca69fb6c88ae2857f7';

/// Prometheus scrape address → node name, empty without Prometheus.

@ProviderFor(scrapeNodeNames)
final scrapeNodeNamesProvider = ScrapeNodeNamesProvider._();

/// Prometheus scrape address → node name, empty without Prometheus.

final class ScrapeNodeNamesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          FutureOr<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  /// Prometheus scrape address → node name, empty without Prometheus.
  ScrapeNodeNamesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scrapeNodeNamesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scrapeNodeNamesHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    return scrapeNodeNames(ref);
  }
}

String _$scrapeNodeNamesHash() => r'915be0b48b80e02b6717e0354c6592008bb0db5f';
