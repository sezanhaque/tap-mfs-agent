import 'package:equatable/equatable.dart';

/// A Bluetooth printer as the platform reports it. [id] is the MAC address on
/// Android and the CoreBluetooth peripheral UUID on iOS — opaque, stable per
/// device, and the key every preference is stored under.
final class PrinterDevice extends Equatable {
  const PrinterDevice({
    required this.id,
    this.name,
    this.bonded = false,
    this.rssi,
  });

  final String id;
  final String? name;

  /// Paired with the phone already (Android bonded list). iOS has no bonding,
  /// so it is always false there.
  final bool bonded;
  final int? rssi;

  bool get hasName => name != null && name!.trim().isNotEmpty;

  /// Name fragments common to cheap POS printers. Only sorts probable
  /// printers first; never hides a device, since naming is inconsistent.
  static const List<String> _printerHints = [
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

  bool get looksLikePrinter {
    final lower = (name ?? '').toLowerCase();
    return _printerHints.any(lower.contains);
  }

  @override
  List<Object?> get props => [id, name, bonded, rssi];
}

/// Probable printers first, each group keeping its order.
List<PrinterDevice> sortPrintersFirst(Iterable<PrinterDevice> devices) => [
  ...devices.where((d) => d.looksLikePrinter),
  ...devices.where((d) => !d.looksLikePrinter),
];
