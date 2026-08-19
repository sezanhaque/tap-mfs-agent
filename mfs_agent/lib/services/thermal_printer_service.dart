import 'dart:developer';
import 'dart:ui' as ui;

import 'package:agentapp/services/receipt_renderer.dart';
import 'package:agentapp/util/app_constants.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

/// Why a print attempt failed, so the UI can show an actionable message instead
/// of a generic error.
enum PrinterFailure {
  /// The user denied BLUETOOTH_CONNECT (Android 12+).
  permissionDenied,

  /// BLUETOOTH_CONNECT was denied with "Don't ask again" — only Settings can fix it.
  permissionPermanentlyDenied,

  /// The Bluetooth radio is switched off.
  bluetoothOff,

  /// Could not open an SPP socket to the printer (out of range, powered off,
  /// or already claimed by another app).
  connectFailed,

  /// Connected, but the printer rejected or dropped the byte stream.
  writeFailed,
}

/// Horizontal placement of a printed line, realised by space padding rather
/// than `ESC a`, which some clone printers ignore.
enum _LineAlign { left, center, right }

/// Outcome of a print attempt. [ok] is true only when every byte was accepted.
class PrinterResult {
  final bool ok;
  final PrinterFailure? failure;

  const PrinterResult.success() : ok = true, failure = null;

  const PrinterResult.failed(this.failure) : ok = false;
}

/// Bluetooth (Classic SPP) thermal receipt printing for Android POS printers.
///
/// Receipts are sent as ESC/POS **text**, not as a rasterised image. The
/// on-screen receipt is a bitmap, and printing that bitmap on MP58-class
/// hardware produced skewed output with dropped characters no matter how the
/// raster was framed. Text mode sidesteps the image path entirely: the printer
/// renders its own font, so there is no bitmap to misalign, and it prints far
/// faster. The header logos are the one exception: they are rasterised into a
/// single small band (a few KB, unlike the full-receipt bitmap whose size is
/// what skewed the output) and sent as `ESC *` column-format stripes, verified
/// against this hardware with the on-device self-test ([printSelfTest]) before
/// being wired in. The PAID seal and the dashed boxes are approximated in
/// text, and only ASCII survives the printer's code page.
///
/// The byte stream is built by hand instead of with `Generator` from
/// esc_pos_utils_plus. The generator prefixes every line with commands clone
/// firmware often lacks — `ESC $` positioning, `FS .`, `ESC a`, `GS !` — and a
/// printer that half-parses one of those shifts or garbles everything after it.
/// Only commands confirmed against this hardware are used (`ESC @`, `ESC 3`,
/// `ESC M`, `ESC E`, `ESC *`, plain ASCII, LF); alignment is done in software by
/// space-padding to the known line width.
///
/// Printers are chosen from the OS's already-paired (bonded) list, so the app
/// performs no Bluetooth discovery.
class ThermalPrinterService {
  ThermalPrinterService._();

  /// Dot width of the print head. 58mm heads are 384 dots, 80mm are 576.
  static const PaperSize defaultPaperSize = PaperSize.mm58;

  /// Width of one Font B character in dots. Font B is the printer's condensed
  /// font (9x17 vs Font A's 12x24) — dividing the head width by this gives the
  /// printable characters per line (42 on 58mm, 64 on 80mm).
  static const int _fontBWidthDots = 9;

  /// Width of one Font A character in dots. Font A is the printer's default font
  /// (12x24 vs Font B's 9x17), so it fits fewer characters per line — 32 on
  /// 58mm, 48 on 80mm. Emphasised rows are printed in it.
  static const int _fontAWidthDots = 12;

  // ESC/POS core commands — nothing outside this set is ever sent, because
  // clone firmware that half-parses an unknown command garbles the rest of the
  // receipt.
  static const List<int> _cmdInit = <int>[0x1B, 0x40]; // ESC @
  static const List<int> _cmdFontA = <int>[0x1B, 0x4D, 0x00]; // ESC M 0
  static const List<int> _cmdFontB = <int>[0x1B, 0x4D, 0x01]; // ESC M 1
  static const List<int> _cmdBoldOn = <int>[0x1B, 0x45, 0x01]; // ESC E 1
  static const List<int> _cmdBoldOff = <int>[0x1B, 0x45, 0x00]; // ESC E 0
  static const int _lf = 0x0A;

  /// Baseline-to-baseline distance of a text line, in dots (8 dots ≈ 1 mm).
  /// Font A glyphs are 24 dots tall and the printer's own default (ESC 2) is
  /// 30, which prints rows nearly touching — 40 leaves a clear 16-dot gap.
  /// Raise or lower this to taste; it does not affect the logo band.
  static const int _lineSpacingDots = 40;

  /// ESC 3 n — set line spacing to [_lineSpacingDots].
  static const List<int> _cmdLineSpacing = <int>[0x1B, 0x33, _lineSpacingDots];

  /// Blank-line advance above the title.
  static const int _titleGapDots = 7;

  /// The title's own line advance — the gap between it and the first rule. Floored
  /// by Font A's 24-dot glyphs: go lower and the rule overprints the title.
  static const int _titleAdvanceDots = 26;

  /// Advance for a section's last row and for the dashed rule below it, so the rule
  /// sits close to both. 25 leaves a Font B line 8 dots clear — a third of the 23
  /// dots a full 40-dot advance gives it.
  static const int _ruleAdvanceDots = 25;

  /// Advance closing each side of the `*** PAID ***` / footer-code block.
  static const int _blockGapDots = 10;

  /// ESC 3 0 — zero line spacing, left set at the very end of a payload so the LF
  /// the plugin prepends to the *next* write costs nothing. `writebytes` builds
  /// every payload as a newline plus our bytes, so that LF lands ahead of our own
  /// `ESC @` and there is no other way to stop it opening the next receipt with a
  /// blank line. Safe because every receipt re-sends `ESC 3` right after `ESC @`.
  static const List<int> _cmdZeroLineSpacing = <int>[0x1B, 0x33, 0x00];

  /// Whether receipts include the raster logo band. The on-device self-test
  /// (long-press a device in the printer picker) confirmed `ESC *` 24-dot
  /// stripes print correctly on the field hardware, so this stays on; flip to
  /// false if a printer model turns up that can't handle it.
  static const bool _enableLogoBand = true;

  // ____________________ Permissions & adapter state ____________________

  /// Channel to `BluetoothRadioService.kt`, which owns the two Android intents
  /// this class cannot reach from Dart: the enable-Bluetooth dialog and the
  /// system Bluetooth settings screen.
  static const MethodChannel _radioChannel = MethodChannel(
    '${AppConstants.APP_PACKAGE_NAME}/bluetooth_radio',
  );

  /// Request the Bluetooth permissions needed to print (Android 12+). On
  /// Android 11 and below the legacy Bluetooth permissions are granted at
  /// install time and this reports granted without prompting.
  ///
  /// BLUETOOTH_SCAN is requested even though the app never scans, because the
  /// underlying plugin calls `BluetoothAdapter.cancelDiscovery()` before opening
  /// the printer socket and that call is guarded by BLUETOOTH_SCAN on Android
  /// 12+. Denying it makes every connect fail with an opaque SecurityException.
  static Future<PrinterFailure?> ensurePermission() async {
    final Map<Permission, PermissionStatus> statuses = await <Permission>[
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
    ].request();

    // Both are required, so the worst status decides the outcome.
    if (statuses.values.every(
      (PermissionStatus s) => s.isGranted || s.isLimited,
    )) {
      return null;
    }

    if (statuses.values.any((PermissionStatus s) => s.isPermanentlyDenied)) {
      return PrinterFailure.permissionPermanentlyDenied;
    }
    return PrinterFailure.permissionDenied;
  }

  /// Whether the Bluetooth radio is currently switched on.
  static Future<bool> get isBluetoothOn async {
    try {
      return await PrintBluetoothThermal.bluetoothEnabled;
    } catch (e) {
      log("Error reading bluetooth adapter state: $e");
      return false;
    }
  }

  /// Ask the user to switch the Bluetooth radio on, via the system dialog
  /// Android shows over the current screen. Returns whether the radio is on
  /// afterwards.
  ///
  /// Nothing is shown when the radio is already on. A `false` return means the
  /// dialog could not be raised or the user declined — call
  /// [openBluetoothSettings] to fall back to the settings screen.
  ///
  /// The dialog itself needs BLUETOOTH_CONNECT on Android 12+, so permissions
  /// are settled first.
  static Future<bool> requestEnableBluetooth() async {
    if (await ensurePermission() != null) return false;

    try {
      return await _radioChannel.invokeMethod<bool>('requestEnable') ?? false;
    } catch (e) {
      // MissingPluginException on any platform without the Android plugin.
      log("Error requesting bluetooth enable: $e");
      return false;
    }
  }

  /// Open the OS Bluetooth settings screen, where the radio can be switched on
  /// and a new printer paired — pairing happens there, never in the app, since
  /// printers are read from the OS bonded list.
  static Future<void> openBluetoothSettings() async {
    try {
      await _radioChannel.invokeMethod<void>('openSettings');
    } catch (e) {
      log("Error opening bluetooth settings: $e");
    }
  }

  // ____________________ Device discovery ____________________

  /// Every device already paired with the phone.
  ///
  /// This is the OS bonded list, not a scan, so it includes headsets and other
  /// non-printers — see [likelyPrinters] to narrow it down.
  static Future<List<BluetoothInfo>> pairedDevices() async {
    try {
      return await PrintBluetoothThermal.pairedBluetooths;
    } catch (e) {
      log("Error reading paired bluetooth devices: $e");
      return <BluetoothInfo>[];
    }
  }

  /// Name fragments common to cheap 58mm/80mm POS printers, used only to sort
  /// probable printers to the top of the picker. Never used to hide devices,
  /// because printer naming is wildly inconsistent across manufacturers.
  static const List<String> _printerNameHints = <String>[
    'print',
    'pos',
    'mpt',
    'mp58',
    'mp80',
    'rpp',
    'ppr',
    'thermal',
    'receipt',
    'bt-',
    'btp',
    'escpos',
  ];

  /// True when [device] looks like a thermal printer based on its name.
  static bool likelyPrinter(BluetoothInfo device) {
    final String name = device.name.toLowerCase();
    return _printerNameHints.any(name.contains);
  }

  /// Paired devices with probable printers first, each group keeping its
  /// original order.
  static Future<List<BluetoothInfo>> likelyPrinters() async {
    final List<BluetoothInfo> devices = await pairedDevices();

    return <BluetoothInfo>[
      ...devices.where(likelyPrinter),
      ...devices.where((BluetoothInfo d) => !likelyPrinter(d)),
    ];
  }

  // ____________________ Connection ____________________

  /// Whether an SPP socket is currently open.
  static Future<bool> get isConnected async {
    try {
      return await PrintBluetoothThermal.connectionStatus;
    } catch (e) {
      log("Error reading printer connection status: $e");
      return false;
    }
  }

  /// Open an SPP socket to the printer at [macAddress].
  ///
  /// Always disconnects first. The plugin refuses to connect while it still
  /// holds an output stream, and its own attempt to clear a stale one is a
  /// no-op bug (`outputStream == null;` instead of an assignment), so a leftover
  /// stream would make every later print fail until the app restarts.
  static Future<bool> connect(String macAddress) async {
    try {
      await disconnect();

      return await PrintBluetoothThermal.connect(
        macPrinterAddress: macAddress,
      );
    } catch (e) {
      log("Error connecting to printer $macAddress: $e");
      return false;
    }
  }

  /// Close the SPP socket. Safe to call when nothing is connected.
  static Future<void> disconnect() async {
    try {
      await PrintBluetoothThermal.disconnect;
    } catch (e) {
      log("Error disconnecting printer: $e");
    }
  }

  // ____________________ Printing ____________________

  /// Print [data] as ESC/POS text on the printer at [macAddress].
  ///
  /// [feedLines] blank lines are fed at the end. It defaults to none, so the
  /// receipt does **not** clear the tear bar — the agent feeds by hand, or the next
  /// print pushes it out. Raise it if that proves unworkable in the field.
  /// MP58C7-class printers have no auto-cutter, hence no cut command either.
  static Future<PrinterResult> printReceipt({
    required String macAddress,
    required ReceiptData data,
    PaperSize paperSize = defaultPaperSize,
    int feedLines = 0,
  }) async {
    final PrinterFailure? permissionFailure = await ensurePermission();
    if (permissionFailure != null) {
      return PrinterResult.failed(permissionFailure);
    }

    if (!await isBluetoothOn) {
      return const PrinterResult.failed(PrinterFailure.bluetoothOff);
    }

    final List<int> payload = <int>[
      ...await _buildReceipt(data, paperSize),
      // Feed with plain line feeds rather than ESC d, which some clones lack.
      ...List<int>.filled(feedLines, _lf),
      // Leave the printer on zero spacing so the LF the plugin prepends to the next
      // write, which lands before our own ESC @, costs no paper.
      ..._cmdZeroLineSpacing,
    ];

    if (!await connect(macAddress)) {
      return const PrinterResult.failed(PrinterFailure.connectFailed);
    }

    try {
      final bool written = await _write(payload);
      return written
          ? const PrinterResult.success()
          : const PrinterResult.failed(PrinterFailure.writeFailed);
    } finally {
      // Always release the socket: leaving it open blocks the next print and
      // any other app that wants the printer.
      await disconnect();
    }
  }

  // ____________________ Capability self-test ____________________

  /// Print a labelled capability probe so unsupported commands can be read
  /// straight off the paper.
  ///
  /// Every numbered block is sent as its own write with a pause in between, so
  /// firmware that chokes on one command (e.g. swallows a raster block) cannot
  /// blank the blocks after it. Plain text is known-good on this hardware, so
  /// each block's label always prints — a label followed by a wrong or missing
  /// result identifies exactly which command the firmware lacks.
  static Future<PrinterResult> printSelfTest({
    required String macAddress,
  }) async {
    final PrinterFailure? permissionFailure = await ensurePermission();
    if (permissionFailure != null) {
      return PrinterResult.failed(permissionFailure);
    }

    if (!await isBluetoothOn) {
      return const PrinterResult.failed(PrinterFailure.bluetoothOff);
    }

    if (!await connect(macAddress)) {
      return const PrinterResult.failed(PrinterFailure.connectFailed);
    }

    try {
      for (final List<int> block in _selfTestBlocks()) {
        if (!await _write(block)) {
          return const PrinterResult.failed(PrinterFailure.writeFailed);
        }
        // Let the printer drain its buffer before the next block.
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
      return const PrinterResult.success();
    } finally {
      await disconnect();
    }
  }

  /// The numbered probe blocks for [printSelfTest].
  static List<List<int>> _selfTestBlocks() {
    List<int> label(String text) => <int>[...text.codeUnits, _lf];

    // Full-width bar pattern: 16 dots on, 16 dots off — unmistakable when a
    // raster command works, and obviously absent when it does not.
    bool dot(int x) => (x >> 4).isEven;

    // ESC * m=1: 8-dot double density, one byte per column.
    final List<int> stripe8 = <int>[
      0x1B, 0x33, 8, // ESC 3 8 so the LF advances exactly one stripe
      0x1B, 0x2A, 1, 384 & 0xFF, 384 >> 8,
      for (int x = 0; x < 384; x++) dot(x) ? 0xFF : 0x00,
      _lf,
      0x1B, 0x32, // ESC 2: back to default spacing
    ];

    // ESC * m=33: 24-dot double density, three bytes per column.
    final List<int> stripe24 = <int>[
      0x1B, 0x33, 24,
      0x1B, 0x2A, 33, 384 & 0xFF, 384 >> 8,
      for (int x = 0; x < 384; x++) ...<int>[
        dot(x) ? 0xFF : 0x00,
        dot(x) ? 0xFF : 0x00,
        dot(x) ? 0xFF : 0x00,
      ],
      _lf,
      0x1B, 0x32,
    ];

    // GS v 0: 384 x 16 dots, 48 bytes per row.
    final List<int> gsv0 = <int>[
      0x1D, 0x76, 0x30, 0x00,
      48, 0, // xL xH: bytes per row
      16, 0, // yL yH: rows
      for (int y = 0; y < 16; y++)
        for (int xb = 0; xb < 48; xb++) dot(xb * 8) ? 0xFF : 0x00,
    ];

    return <List<int>>[
      <int>[..._cmdInit, ...label('--- PRINTER TEST ---')],
      label('1 PLAIN TEXT'),
      <int>[
        0x1B, 0x33, 64, // ESC 3 64: very wide spacing, easy to spot
        ...label('2 WIDE SPACE A'),
        ...label('2 WIDE SPACE B'),
        0x1B, 0x32,
      ],
      <int>[
        0x1D, 0x21, 0x01, // GS ! double height
        ...label('3 TALL GS'),
        0x1D, 0x21, 0x00,
      ],
      <int>[
        0x1B, 0x21, 0x10, // ESC ! double height
        ...label('4 TALL ESC'),
        0x1B, 0x21, 0x00,
      ],
      <int>[...label('5 IMG 8DOT:'), ...stripe8],
      <int>[...label('6 IMG 24DOT:'), ...stripe24],
      // GS v 0 last among the probes: if the firmware eats the stream from
      // here, only the END marker is lost — and its absence is itself the
      // verdict on GS v 0.
      <int>[...label('7 IMG GSV0:'), ...gsv0],
      <int>[...label('8 END'), _lf, _lf, _lf],
    ];
  }

  /// Lay [data] out as ESC/POS text for [paperSize], with the logos as a
  /// leading raster band.
  static Future<List<int>> _buildReceipt(
    ReceiptData data,
    PaperSize paperSize,
  ) async {
    final int lineWidth = paperSize.width ~/ _fontBWidthDots;
    // Characters per line for anything printed in Font A — the title and the
    // emphasised rows. Font A's wider cell fits fewer of them than Font B, and
    // padding is counted in characters, so the two widths can never be swapped.
    final int fontALineWidth = paperSize.width ~/ _fontAWidthDots;
    final List<int> bytes = <int>[
      ..._cmdInit,
      // Font B is the printer's condensed font — smaller than the Font A
      // default, and fits more characters per line.
      ..._cmdFontB,
      // Line spacing must be set explicitly: ESC @ should restore the default,
      // but clone firmware often keeps a previously set spacing (the
      // esc_pos_utils_plus image path sets it to ZERO), which prints every
      // line on top of the last.
      ..._cmdLineSpacing,
    ];

    final List<int> logoBand =
        _enableLogoBand ? await _logoBand(data, paperSize) : const <int>[];
    if (logoBand.isNotEmpty) {
      bytes.addAll(logoBand);
      bytes.addAll(_blankLine(_titleGapDots));
    }

    // The title is set like an emphasised row — Font A, bold — so it reads as
    // the largest thing on the receipt. Its own advance is the gap down to the
    // first rule, so nothing follows it.
    bytes.addAll(_cmdAdvance(_titleAdvanceDots));
    bytes.addAll(
      _line(
        data.title,
        fontALineWidth,
        bold: true,
        fontA: true,
        align: _LineAlign.center,
      ),
    );

    for (final ReceiptSection section in data.sections) {
      bytes.addAll(_hr(lineWidth));
      bytes.addAll(_line(section.header, lineWidth, bold: true));

      // Whether row [j] opens a run of emphasised rows — only the first of a run
      // gets a rule above it, so a block of them is never split up by rules.
      bool opensEmphasisedBlock(int j) =>
          section.rows[j].isEmphasised &&
          (j == 0 || !section.rows[j - 1].isEmphasised);

      for (int i = 0; i < section.rows.length; i++) {
        // A rule sets an emphasised block apart from the rows above it. None is
        // added below: emphasised rows always come last, so the section's own
        // closing rule already sits under them. This has to precede the advance
        // below, because [_hr] restores the text spacing on its way out and would
        // otherwise wipe it.
        if (opensEmphasisedBlock(i)) bytes.addAll(_hr(lineWidth));

        // A row that ends at a rule — the section's closing one, or the one
        // opening an emphasised block beneath it — carries that rule's top gap.
        // Rows *inside* a run keep the normal advance, since no rule separates
        // them.
        final bool endsAtRule =
            i == section.rows.length - 1 || opensEmphasisedBlock(i + 1);
        if (endsAtRule) {
          bytes.addAll(_cmdAdvance(_ruleAdvanceDots));
        }

        final ReceiptKeyValueRow row = section.rows[i];
        bytes.addAll(
          _keyValueLine(row, row.isEmphasised ? fontALineWidth : lineWidth),
        );
      }
    }

    bytes.addAll(_hr(lineWidth));

    if (data.footerText.isNotEmpty) {
      bytes.addAll(_cmdAdvance(_blockGapDots));
      bytes.addAll(_line(data.footerText, lineWidth, align: _LineAlign.center));
      bytes.addAll(_cmdLineSpacing);
    }

    // The seal and the code read as one block, so only its last line carries the
    // closing gap — ESC 3 reaches forward, never back. The seal itself is an image
    // in the on-screen receipt; text mode approximates it.
    final bool hasCode = data.footerCode.isNotEmpty;

    if (data.showStamp) {
      if (!hasCode) bytes.addAll(_cmdAdvance(_blockGapDots));
      bytes.addAll(
        _line('*** PAID ***', lineWidth, bold: true, align: _LineAlign.center),
      );
    }

    if (hasCode) {
      bytes.addAll(_cmdAdvance(_blockGapDots));
      bytes.addAll(
        _line(
          data.footerCode,
          lineWidth,
          bold: true,
          align: _LineAlign.center,
        ),
      );
    }

    return bytes;
  }

  // ____________________ Logo band ____________________

  /// Height of the box each logo is fitted into, in dots.
  static const int _logoBoxDots = 72;

  /// Blank dots above and below the logo boxes.
  static const int _logoBandPadDots = 2;

  /// Dots of side margin, mirroring the on-screen receipt's page padding.
  static const int _logoSidePadDots = 16;

  /// Pixels darker than this (0–255 luminance) become black dots. High enough
  /// to keep mid-tone brand colours, low enough that anti-aliased edges and
  /// paper-white stay blank.
  static const int _logoLumaThreshold = 190;

  /// Render the header logos (service logo left, TAP logo right — matching the
  /// on-screen receipt) as an `ESC *` raster band spanning the paper width.
  ///
  /// The whole band is a few KB, so it avoids the transport problem that made
  /// full-receipt bitmaps print skewed. Returns no bytes when the receipt has
  /// no logos or rasterisation fails — the receipt then prints text-only
  /// rather than not at all.
  static Future<List<int>> _logoBand(
    ReceiptData data,
    PaperSize paperSize,
  ) async {
    if (data.leftLogo == null && data.rightLogo == null) return const <int>[];

    try {
      final int widthDots = paperSize.width;
      const int bandHeight = _logoBoxDots + 2 * _logoBandPadDots;

      // Flatten both logos onto a white canvas so transparency needs no
      // special handling when thresholding.
      final ui.PictureRecorder recorder = ui.PictureRecorder();
      final ui.Canvas canvas = ui.Canvas(recorder);
      canvas.drawRect(
        ui.Rect.fromLTWH(0, 0, widthDots.toDouble(), bandHeight.toDouble()),
        ui.Paint()..color = const ui.Color(0xFFFFFFFF),
      );

      if (data.leftLogo != null) {
        _drawImageFit(
          canvas,
          data.leftLogo!,
          ui.Rect.fromLTWH(
            _logoSidePadDots.toDouble(),
            _logoBandPadDots.toDouble(),
            _logoBoxDots.toDouble(),
            _logoBoxDots.toDouble(),
          ),
        );
      }
      if (data.rightLogo != null) {
        _drawImageFit(
          canvas,
          data.rightLogo!,
          ui.Rect.fromLTWH(
            (widthDots - _logoSidePadDots - _logoBoxDots).toDouble(),
            _logoBandPadDots.toDouble(),
            _logoBoxDots.toDouble(),
            _logoBoxDots.toDouble(),
          ),
        );
      }

      final ui.Image band = await recorder
          .endRecording()
          .toImage(widthDots, bandHeight);
      final ByteData? rgba = await band.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      band.dispose();
      if (rgba == null) return const <int>[];

      return _rasterCommand(rgba.buffer.asUint8List(), widthDots, bandHeight);
    } catch (e) {
      log("Error rasterising logo band, printing without logos: $e");
      return const <int>[];
    }
  }

  /// Draw [image] into [box] scaled to fit, preserving aspect ratio, centered.
  static void _drawImageFit(ui.Canvas canvas, ui.Image image, ui.Rect box) {
    final double iw = image.width.toDouble();
    final double ih = image.height.toDouble();
    if (iw == 0 || ih == 0) return;

    final double fit =
        (box.width / iw) < (box.height / ih)
            ? box.width / iw
            : box.height / ih;
    final double dw = iw * fit;
    final double dh = ih * fit;

    canvas.drawImageRect(
      image,
      ui.Rect.fromLTWH(0, 0, iw, ih),
      ui.Rect.fromLTWH(
        box.left + (box.width - dw) / 2,
        box.top + (box.height - dh) / 2,
        dw,
        dh,
      ),
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );
  }

  /// Threshold RGBA [pixels] to 1-bit and emit them as `ESC *` 24-dot
  /// double-density stripes. The band was drawn on white, so alpha is already
  /// flattened.
  ///
  /// `GS v 0` would be one command instead of a stripe per 24 rows, but this
  /// hardware consumed a `GS v 0` band *and the entire receipt after it* as
  /// image data, printing blank paper. `ESC *` predates it by a decade and each
  /// stripe declares only its own length, so firmware can never over-consume
  /// more than one stripe.
  static List<int> _rasterCommand(Uint8List pixels, int width, int height) {
    const int stripeHeight = 24;

    final List<int> bytes = <int>[
      // While the band prints, LF must advance by exactly one stripe so the
      // stripes tile seamlessly.
      0x1B, 0x33, stripeHeight, // ESC 3 24
    ];

    for (int top = 0; top < height; top += stripeHeight) {
      bytes.addAll(<int>[
        0x1B, 0x2A, 33, // ESC * 33: 24-dot double density
        width & 0xFF, (width >> 8) & 0xFF, // nL nH: columns in this stripe
      ]);

      // Column format: for each x, 3 bytes covering 24 vertical dots, MSB top.
      for (int x = 0; x < width; x++) {
        for (int b = 0; b < 3; b++) {
          int packed = 0;
          for (int bit = 0; bit < 8; bit++) {
            final int y = top + b * 8 + bit;
            if (y >= height) break;
            final int i = (y * width + x) * 4;
            final int luma =
                (pixels[i] * 299 +
                        pixels[i + 1] * 587 +
                        pixels[i + 2] * 114) ~/
                    1000;
            if (luma < _logoLumaThreshold) packed |= 0x80 >> bit;
          }
          bytes.add(packed);
        }
      }

      bytes.add(_lf);
    }

    // Back to text line spacing for the rest of the receipt.
    bytes.addAll(_cmdLineSpacing);
    return bytes;
  }

  /// Render one key/value pair.
  ///
  /// Both are placed on a single line with the value flushed right, padded to
  /// [lineWidth]. Padding by hand rather than sending alignment commands keeps
  /// the full line available and works on printers that ignore `ESC a`.
  ///
  /// Rows the receipt marks as emphasised (see [ReceiptKeyValueRow.emphasisKeys])
  /// are switched to Font A and bolded, matching the larger, heavier type the
  /// on-screen receipt gives them. [lineWidth] must therefore be the caller's
  /// Font A width for those rows — see `fontALineWidth` in [_buildReceipt].
  ///
  /// The wrap goes around the finished line so it survives the two-line fallback
  /// below; the inner [_line] calls stay unbolded so none of them emits a
  /// bold-off in the middle of the row.
  static List<int> _keyValueLine(ReceiptKeyValueRow row, int lineWidth) {
    final String key = _printable(row.key);
    final String value = _printable(row.value);

    final List<int> body;
    if (value.isEmpty) {
      body = _line(key, lineWidth);
    } else if (key.length + value.length + 1 <= lineWidth) {
      // +1 so key and value never touch.
      final String gap = ' ' * (lineWidth - key.length - value.length);
      body = <int>[...'$key$gap$value'.codeUnits, _lf];
    } else {
      // Too wide to share a line: key first, value right-aligned beneath it.
      body = <int>[
        ..._line(key, lineWidth),
        ..._line(value, lineWidth, align: _LineAlign.right),
      ];
    }

    if (!row.isEmphasised) return body;

    // Font A is the printer's larger default (12x24 against Font B's 9x17) — it
    // is how the on-screen receipt's bigger emphasised type is expressed on
    // paper, using only a command already proven on this hardware. ESC E on top
    // carries the heavier weight. Both are restored so later rows are unaffected.
    return <int>[
      ..._cmdFontA,
      ..._cmdBoldOn,
      ...body,
      ..._cmdBoldOff,
      ..._cmdFontB,
    ];
  }

  /// A full-width dashed rule, set tight against the line below it. The gap
  /// *above* a rule belongs to whatever line precedes it — see [_buildReceipt].
  static List<int> _hr(int lineWidth) => <int>[
    ..._cmdAdvance(_ruleAdvanceDots),
    ...('-' * lineWidth).codeUnits,
    _lf,
    ..._cmdLineSpacing,
  ];

  /// ESC 3 n — how far every LF after it advances the paper, until changed.
  ///
  /// The gap *above* a line is the previous line's advance, so tightening a gap
  /// means emitting this before the line that ends at that gap, never after. An
  /// advance below the glyph height (17 dots in Font B, 24 in Font A) makes the
  /// next line print on top of this one.
  static List<int> _cmdAdvance(int dots) => <int>[0x1B, 0x33, dots];

  /// A blank line [dots] tall.
  ///
  /// A plain LF always advances by the current line spacing, so a shorter gap
  /// has to set the spacing, feed, and put it back — the same `ESC 3` dance
  /// [_rasterCommand] uses for the logo stripes, which this hardware honours.
  static List<int> _blankLine(int dots) =>
      <int>[..._cmdAdvance(dots), _lf, ..._cmdLineSpacing];

  /// Emit [text] as one or more LF-terminated lines, word-wrapped to
  /// [lineWidth] and aligned by space padding. [text] is folded to printable
  /// ASCII first, so every byte sent is either a core command or 0x20–0x7E.
  ///
  /// [fontA] prints the line in the larger 12x24 font instead of the 9x17 Font B
  /// the receipt is otherwise laid out for. Wrapping and padding count
  /// characters, not dots, so a `fontA` line must be given the matching Font A
  /// width — `fontALineWidth` in [_buildReceipt] — or it will not sit centred.
  static List<int> _line(
    String text,
    int lineWidth, {
    bool bold = false,
    bool fontA = false,
    _LineAlign align = _LineAlign.left,
  }) {
    final List<int> bytes = <int>[];
    if (fontA) bytes.addAll(_cmdFontA);
    if (bold) bytes.addAll(_cmdBoldOn);

    for (final String chunk in _wrap(_printable(text), lineWidth)) {
      bytes.addAll(_pad(chunk, lineWidth, align).codeUnits);
      bytes.add(_lf);
    }

    if (bold) bytes.addAll(_cmdBoldOff);
    // Back to Font B, which every other line's width was computed for.
    if (fontA) bytes.addAll(_cmdFontB);
    return bytes;
  }

  /// Left-pad [text] into position. Trailing spaces are never added, so a line
  /// can only reach [lineWidth] characters when its content demands it.
  static String _pad(String text, int lineWidth, _LineAlign align) {
    final int slack = lineWidth - text.length;
    if (slack <= 0) return text;

    return switch (align) {
      _LineAlign.left => text,
      _LineAlign.center => '${' ' * (slack ~/ 2)}$text',
      _LineAlign.right => '${' ' * slack}$text',
    };
  }

  /// Word-wrap [text] to at most [lineWidth] characters per line, hard-breaking
  /// any single word longer than a line. Always yields at least one line so an
  /// empty string still prints a blank line.
  static List<String> _wrap(String text, int lineWidth) {
    final List<String> lines = <String>[];
    String current = '';

    for (String word in text.split(' ')) {
      while (word.length > lineWidth) {
        if (current.isNotEmpty) {
          lines.add(current);
          current = '';
        }
        lines.add(word.substring(0, lineWidth));
        word = word.substring(lineWidth);
      }

      if (current.isEmpty) {
        current = word;
      } else if (current.length + 1 + word.length <= lineWidth) {
        current = '$current $word';
      } else {
        lines.add(current);
        current = word;
      }
    }

    if (current.isNotEmpty || lines.isEmpty) lines.add(current);
    return lines;
  }

  /// Reduce [text] to characters the printer's code page can render.
  ///
  /// The default ESC/POS code page covers ASCII only. Bengali, the taka sign
  /// and typographic punctuation would otherwise print as random glyphs, so
  /// common look-alikes are folded to ASCII and anything else is dropped.
  static String _printable(String text) {
    const Map<String, String> replacements = <String, String>{
      '৳': 'Tk',
      '‘': "'",
      '’': "'",
      '“': '"',
      '”': '"',
      '–': '-',
      '—': '-',
      ' ': ' ',
    };

    String result = text;
    replacements.forEach((String from, String to) {
      result = result.replaceAll(from, to);
    });

    // Keep printable ASCII (space through tilde) only.
    return result.replaceAll(RegExp(r'[^\x20-\x7E]'), '').trim();
  }

  /// Push [bytes] to the printer in a single call.
  ///
  /// This must stay one call. The plugin prepends a newline byte to every
  /// `writeBytes` invocation, so splitting the payload would splice a stray
  /// 0x0A into the middle of the stream. Chunking is unnecessary anyway: the
  /// plugin already writes in 16 KB blocks with a flush after each one.
  static Future<bool> _write(List<int> bytes) async {
    try {
      final bool ok = await PrintBluetoothThermal.writeBytes(bytes);
      if (!ok) log("Printer rejected the ${bytes.length} byte payload");
      return ok;
    } catch (e) {
      log("Error writing bytes to printer: $e");
      return false;
    }
  }
}
