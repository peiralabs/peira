import 'package:flutter/material.dart';

import '../navigation/app_tab.dart';
import '../theme/brass.dart';
import '../theme/instrument_kit.dart';
import '../widgets/status_light.dart';

/// A tab as a skin's shell lists it.
@immutable
class SkinTab {
  const SkinTab({
    required this.tab,
    required this.index,
    this.badge,
    this.subTabs = const [],
  });

  final AppTab tab;

  /// The index [SkinShell.onSelect] takes for this tab.
  final int index;

  /// A live figure that needs attention (e.g. stopped guests).
  final int? badge;

  /// The hub's sub-view labels when it has more than one.
  final List<String> subTabs;
}

/// The kinds of bordered box screens draw, for [UiSkin.decoration].
enum SkinDecoration {
  /// A small rounded status pill or chip.
  pill,

  /// A row or card-like tile.
  tile,

  /// A recessed box (inputs, log wells, bubbles).
  well,
}

/// One series for [UiSkin.seriesChart].
@immutable
class SkinSeries {
  const SkinSeries(this.label, this.color, this.values);

  final String label;
  final Color color;

  /// Samples, oldest first.
  final List<double> values;
}

/// What the app shell hands a skin's shell.
@immutable
class SkinShell {
  const SkinShell({
    required this.tabs,
    required this.selected,
    required this.onSelect,
    required this.body,
    required this.openPalette,
    this.demo = false,
  });

  /// The tabs the rail would list, in rail order.
  final List<SkinTab> tabs;

  /// The selected tab's [SkinTab.index].
  final int selected;
  final ValueChanged<int> onSelect;

  /// Every screen, already stacked; the skin frames it.
  final Widget body;
  final VoidCallback openPalette;

  /// Demo mode: the skin must mark every screen as fake data.
  final bool demo;
}

/// A whole-app visual skin that a registered theme family can supply. Every
/// hook returns null (or the input) to keep the stock widget, so a skin
/// overrides only what it draws differently. Public builds register none.
abstract class UiSkin {
  const UiSkin();

  /// Adjusts the family's [ThemeData] after the stock build.
  ThemeData theme(ThemeData base) => base;

  /// The desktop shell around every screen.
  Widget? shell(BuildContext context, SkinShell spec) => null;

  /// The window background behind a screen ([AmbientBackground]'s role).
  Widget? background(BuildContext context, Widget child) => null;

  /// Whether the shell shows hub sub-tabs itself (hubs then hide their own
  /// strip and use [hubBody]).
  bool get hubTabsInShell => false;

  /// A hub's content: [children] with [index] showing.
  Widget? hubBody(
    BuildContext context, {
    required AppTab hub,
    required int index,
    required List<Widget> children,
  }) => null;

  /// The dashboard tab's whole content.
  Widget? dashboard(BuildContext context) => null;

  /// A content panel ([BrassPanel]'s role).
  Widget? panel(
    BuildContext context, {
    required Widget child,
    required EdgeInsetsGeometry padding,
    VoidCallback? onTap,
    Color? accent,
  }) => null;

  /// A section heading ([BrassSectionHeader]'s role).
  Widget? sectionHeader(
    BuildContext context, {
    required String title,
    Widget? trailing,
  }) => null;

  /// A horizontal rule between sections ([SectionDivider] and [GiltRule]);
  /// [width] null means full width.
  Widget? rule(BuildContext context, {double? width, Color? color}) => null;

  /// A screen's title block ([ScreenHeader]'s role).
  Widget? screenHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Color? subtitleColor,
    Widget? badge,
    List<Widget> trailing = const [],
  }) => null;

  /// A health indicator ([StatusLight]'s role).
  Widget? statusLight(
    BuildContext context, {
    required Health health,
    required double size,
    Color? color,
  }) => null;

  /// A horizontal fill meter ([RecessedBar]'s role).
  Widget? meter(
    BuildContext context, {
    required double fraction,
    required Color color,
    required double height,
  }) => null;

  /// A round gauge with a centre readout ([InstrumentGauge]'s role).
  Widget? gauge(
    BuildContext context, {
    required double fraction,
    required Color color,
    required String display,
    required double size,
  }) => null;

  /// A numeric readout ([FlipReadout]'s role).
  Widget? readout(
    BuildContext context, {
    required String text,
    required double fontSize,
  }) => null;

  /// A titled time-series card ([ChartCard]'s role).
  Widget? chartCard(
    BuildContext context, {
    required String title,
    required List<double> samples,
    required double maxY,
    String? leftLabel,
  }) => null;

  /// An on/off toggle ([BrassToggle]'s role).
  Widget? toggle(
    BuildContext context, {
    required bool value,
    ValueChanged<bool>? onChanged,
  }) => null;

  /// A settings switch row ([BrassSwitchTile]'s role).
  Widget? switchTile(
    BuildContext context, {
    required bool value,
    required ValueChanged<bool>? onChanged,
    Widget? title,
    Widget? subtitle,
    EdgeInsetsGeometry? contentPadding,
  }) => null;

  /// A time-series chart in place of a line chart: [series] over
  /// [minY]..[maxY], with optional warning and critical thresholds.
  Widget? seriesChart(
    BuildContext context, {
    required List<SkinSeries> series,
    required double minY,
    required double maxY,
    double? warnAt,
    double? critAt,
    String Function(double)? format,
  }) =>
      null;

  /// The decoration for a bordered box a screen draws itself (in place of
  /// its hairline-bordered [BoxDecoration]); [color] is the box's tint.
  BoxDecoration? decoration(
    BuildContext context, {
    required SkinDecoration kind,
    required Color color,
  }) =>
      null;

  /// The height [seriesChart] needs for [count] series (null: the caller's).
  double? seriesChartHeight(int count) => null;

  /// Whether [seriesChart] labels every series itself (no legend needed).
  bool get chartLabelsSeries => false;

  /// The terminal's colours: background, foreground, cursor and the 16
  /// ANSI colours (black, red, green, yellow, blue, magenta, cyan, white,
  /// then their bright variants).
  ({Color background, Color foreground, Color cursor, List<Color> ansi})?
  terminalColors(BuildContext context) => null;

  /// A closable tab (a terminal session); [live] is false once it exited.
  Widget? closableTab(
    BuildContext context, {
    required String label,
    required bool selected,
    required bool live,
    required VoidCallback onTap,
    required VoidCallback onClose,
  }) =>
      null;

  /// The face of a menu button that opens something new ("Connect").
  Widget? menuButtonFace(BuildContext context, {required String label}) =>
      null;

  /// The terminal grid's monospace font family.
  String? get terminalFont => null;

  /// The monospace family for aligned text: logs, addresses, IDs, code.
  String? get monoFont => null;

  /// The frame around a terminal session: [title], the session's
  /// [actions] (label → callback, null when unavailable) and the screen.
  Widget? terminalFrame(
    BuildContext context, {
    required String title,
    required Map<String, VoidCallback?> actions,
    required Widget child,
  }) =>
      null;

  /// Per-metric chart series colours (instead of the instrument kit's).
  ChartInks? chartInks(Brass b) => null;

  /// The field a full chart sits on ([ScopeFrame]'s role).
  Widget? scopeFrame(
    BuildContext context, {
    required Widget child,
    required EdgeInsetsGeometry padding,
  }) =>
      null;

  /// A small trace ([TraceWindow]'s role).
  Widget? trace(
    BuildContext context, {
    required List<double> data,
    required Color color,
    double? maxValue,
  }) =>
      null;

  static final _byPalette = Map<Brass, UiSkin>.identity();

  /// Attaches [skin] to a family's palettes (each palette is a canonical
  /// const instance, so identity picks the family).
  static void register(Iterable<Brass> palettes, UiSkin skin) {
    for (final b in palettes) {
      _byPalette[b] = skin;
    }
  }

  /// The skin for palette [b], if its family has one.
  static UiSkin? forBrass(Brass b) => _byPalette[b];

  /// The active family's skin, if it has one.
  static UiSkin? of(BuildContext context) =>
      _byPalette.isEmpty ? null : _byPalette[Brass.of(context)];
}

/// The monospace family for aligned text in the active family: the skin's,
/// else JetBrains Mono.
String monoFamily(BuildContext context) =>
    UiSkin.of(context)?.monoFont ?? 'JetBrains Mono';
