/// The module-local stand-in for Merchant's `AppVisual`: only what the print
/// path needs, a bundled asset or a URL. Hand-written, no codegen.
sealed class KitVisual {
  const KitVisual();

  const factory KitVisual.asset({required String path, required double size}) =
      KitVisualAsset;

  const factory KitVisual.network({required String url, required double size}) =
      KitVisualNetwork;

  /// Both variants are already concrete; kept so ported call sites read alike.
  KitVisual get resolved => this;

  /// Height of the box the picture is fitted into, logical pixels.
  double get size;

  String get sourceOrNull;

  bool get isNetworkSource;
}

final class KitVisualAsset extends KitVisual {
  const KitVisualAsset({required this.path, required this.size});

  final String path;
  @override
  final double size;

  @override
  String get sourceOrNull => path;

  @override
  bool get isNetworkSource => false;

  @override
  bool operator ==(Object other) =>
      other is KitVisualAsset && other.path == path && other.size == size;

  @override
  int get hashCode => Object.hash(path, size);
}

final class KitVisualNetwork extends KitVisual {
  const KitVisualNetwork({required this.url, required this.size});

  final String url;
  @override
  final double size;

  @override
  String get sourceOrNull => url;

  @override
  bool get isNetworkSource => true;

  @override
  bool operator ==(Object other) =>
      other is KitVisualNetwork && other.url == url && other.size == size;

  @override
  int get hashCode => Object.hash(url, size);
}
