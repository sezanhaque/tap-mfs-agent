import 'dart:typed_data';

import 'printer_profile.dart';

/// The ESC/POS bytes this app sends — and nothing else. Clone firmware that
/// half-parses an unknown command garbles everything after it, so the set is
/// the one Tap Agent proved on MP58-class hardware: `ESC @`, `ESC 3`, `ESC 2`,
/// `ESC *` (24-dot double density), `GS v 0`, LF, and `GS V 0` only when a
/// profile says the printer has a cutter.
///
/// All text is rasterised (Bangla included), so no font, alignment or code
/// page commands exist here.
abstract final class EscPosEncoder {
  EscPosEncoder._();

  static const int esc = 0x1B;
  static const int gs = 0x1D;
  static const int lf = 0x0A;

  /// `ESC @` — reset.
  static const List<int> init = [esc, 0x40];

  /// `ESC 2` — default line spacing.
  static const List<int> defaultLineSpacing = [esc, 0x32];

  /// `ESC 3 n` — line spacing in dots, so an LF after a stripe advances by
  /// exactly the stripe height and stripes tile seamlessly.
  static List<int> lineSpacing(int dots) {
    assert(dots >= 0 && dots <= 255);
    return [esc, 0x33, dots];
  }

  /// `n` plain line feeds. `ESC d` is avoided: some clones lack it.
  static List<int> feed(int lines) => List<int>.filled(lines, lf);

  /// `GS V 0` — full cut.
  static const List<int> cut = [gs, 0x56, 0x00];

  /// Height of one `ESC *` m=33 stripe.
  static const int stripeRows = 24;

  /// `ESC * 33 nL nH` + column data for one 24-row stripe of [width]
  /// columns. [columns] is column-format data: 3 bytes per column, MSB the
  /// top dot — `width * 3` bytes.
  static Uint8List escAsteriskStripe(Uint8List columns, int width) {
    assert(columns.length == width * 3, 'need width*3 column bytes');
    final out = Uint8List(5 + columns.length + 1);
    out[0] = esc;
    out[1] = 0x2A;
    out[2] = 33;
    out[3] = width & 0xFF;
    out[4] = (width >> 8) & 0xFF;
    out.setRange(5, 5 + columns.length, columns);
    out[out.length - 1] = lf;
    return out;
  }

  /// `GS v 0 m xL xH yL yH` + row data for [rows] rows of [bytesPerLine]
  /// bytes each (MSB-first, 1 = black).
  static Uint8List gsV0Band(Uint8List rowData, int bytesPerLine, int rows) {
    assert(
      rowData.length == bytesPerLine * rows,
      'need bytesPerLine*rows bytes',
    );
    final out = Uint8List(8 + rowData.length);
    out[0] = gs;
    out[1] = 0x76;
    out[2] = 0x30;
    out[3] = 0x00; // normal density
    out[4] = bytesPerLine & 0xFF;
    out[5] = (bytesPerLine >> 8) & 0xFF;
    out[6] = rows & 0xFF;
    out[7] = (rows >> 8) & 0xFF;
    out.setRange(8, out.length, rowData);
    return out;
  }

  /// Everything the printer needs before the first band for [profile]: a
  /// reset and, for `ESC *`, the stripe line spacing.
  static List<int> jobHeader(PrinterProfile profile) => [
    ...init,
    if (profile.rasterMode == PrinterRasterMode.escAsterisk24)
      ...lineSpacing(stripeRows),
  ];

  /// Everything after the last band: default spacing back, paper to the tear
  /// bar, and a cut when the profile says the hardware has one.
  static List<int> jobFooter(PrinterProfile profile) => [
    ...defaultLineSpacing,
    ...feed(profile.feedLinesAfter),
    if (profile.supportsCut) ...cut,
  ];

  /// One payload: header, every band in order, footer.
  static Uint8List job(PrinterProfile profile, List<Uint8List> bands) {
    final header = jobHeader(profile);
    final footer = jobFooter(profile);
    final total =
        header.length +
        bands.fold<int>(0, (n, b) => n + b.length) +
        footer.length;
    final out = Uint8List(total);
    var offset = 0;
    out.setRange(0, header.length, header);
    offset += header.length;
    for (final band in bands) {
      out.setRange(offset, offset + band.length, band);
      offset += band.length;
    }
    out.setRange(offset, offset + footer.length, footer);
    return out;
  }
}
