import 'package:equatable/equatable.dart';

/// How raster bands are sent. Paper width cannot be read over Bluetooth and
/// neither can the firmware's command support, so both are a user choice
/// kept per device.
enum PrinterRasterMode {
  /// `ESC *` m=33, 24 dot rows per stripe. Oldest raster command; each
  /// stripe declares its own length, so firmware that half-parses it loses
  /// one stripe at most. Proven on MP58-class clones.
  escAsterisk24,

  /// `GS v 0` in bands of [PrinterProfile.bandRows] rows. Fewer commands;
  /// some clones swallow it together with everything after it.
  gsV0Banded,
}

/// What the printer needs to know about itself: dots per line and how to be
/// paced. Presets exist for 58 mm and 80 mm heads.
final class PrinterProfile extends Equatable {
  const PrinterProfile({
    required this.id,
    required this.paperWidthMm,
    required this.dotsPerLine,
    this.chunkSize = defaultChunkSize,
    this.chunkDelayMs = defaultChunkDelayMs,
    this.feedLinesAfter = 3,
    this.supportsCut = false,
    this.rasterMode = PrinterRasterMode.escAsterisk24,
    this.bandRows = defaultBandRows,
  }) : assert(dotsPerLine % 8 == 0, 'dotsPerLine must be a multiple of 8'),
       assert(bandRows % 24 == 0, 'bandRows must be a multiple of 24');

  /// Bytes per Bluetooth write. Cheap printers hold a few KB; 512 with a
  /// short pause keeps the slowest of them from dropping bytes.
  static const int defaultChunkSize = 512;
  static const int defaultChunkDelayMs = 10;

  /// Rows per `GS v 0` command when [rasterMode] is [PrinterRasterMode.gsV0Banded].
  static const int defaultBandRows = 240;

  static const PrinterProfile mm58 = PrinterProfile(
    id: 'mm58',
    paperWidthMm: 58,
    dotsPerLine: 384,
  );

  static const PrinterProfile mm80 = PrinterProfile(
    id: 'mm80',
    paperWidthMm: 80,
    dotsPerLine: 576,
  );

  static const List<PrinterProfile> presets = [mm58, mm80];

  /// The preset for [id], or [mm58] for anything unknown.
  static PrinterProfile byId(String? id) =>
      presets.firstWhere((p) => p.id == id, orElse: () => mm58);

  final String id;
  final int paperWidthMm;
  final int dotsPerLine;
  final int chunkSize;
  final int chunkDelayMs;
  final int feedLinesAfter;
  final bool supportsCut;
  final PrinterRasterMode rasterMode;
  final int bandRows;

  int get bytesPerLine => dotsPerLine ~/ 8;

  PrinterProfile copyWith({
    PrinterRasterMode? rasterMode,
    int? chunkSize,
    int? chunkDelayMs,
    int? feedLinesAfter,
    bool? supportsCut,
  }) => PrinterProfile(
    id: id,
    paperWidthMm: paperWidthMm,
    dotsPerLine: dotsPerLine,
    chunkSize: chunkSize ?? this.chunkSize,
    chunkDelayMs: chunkDelayMs ?? this.chunkDelayMs,
    feedLinesAfter: feedLinesAfter ?? this.feedLinesAfter,
    supportsCut: supportsCut ?? this.supportsCut,
    rasterMode: rasterMode ?? this.rasterMode,
    bandRows: bandRows,
  );

  @override
  List<Object?> get props => [
    id,
    paperWidthMm,
    dotsPerLine,
    chunkSize,
    chunkDelayMs,
    feedLinesAfter,
    supportsCut,
    rasterMode,
    bandRows,
  ];
}
