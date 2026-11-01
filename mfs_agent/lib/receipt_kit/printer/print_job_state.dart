import 'package:equatable/equatable.dart';

import '../core/printer/printer_device.dart';
import '../core/printer/printer_failure.dart';
import '../core/printer/printer_profile.dart';

/// The print state machine (§6.3):
/// `idle → checkingPermission → (permissionDenied | bluetoothOff | locationOff)
///  → selectingDevice → pairing → rendering → connecting → sending → done | failed`.
sealed class PrintJobState extends Equatable {
  const PrintJobState();

  /// Whether the picker sheet should stay open for this state.
  bool get keepsSheetOpen => this is! PrintIdle;

  @override
  List<Object?> get props => const [];
}

final class PrintIdle extends PrintJobState {
  const PrintIdle();
}

final class PrintCheckingPermission extends PrintJobState {
  const PrintCheckingPermission();
}

/// Bluetooth permission refused; [permanently] means only Settings can fix it.
final class PrintPermissionDenied extends PrintJobState {
  const PrintPermissionDenied({required this.permanently});

  final bool permanently;

  @override
  List<Object?> get props => [permanently];
}

final class PrintBluetoothOff extends PrintJobState {
  const PrintBluetoothOff();
}

/// Android 11-: discovery needs location services on.
final class PrintLocationOff extends PrintJobState {
  const PrintLocationOff();
}

final class PrintUnsupported extends PrintJobState {
  const PrintUnsupported();
}

/// The device list. [bonded] come from the OS pairing list and sit first;
/// [discovered] arrive live while [discovering]. [lastDevice] is highlighted.
/// [failure] carries why an automatic print to the remembered printer fell
/// back here (C3).
final class PrintSelectingDevice extends PrintJobState {
  const PrintSelectingDevice({
    this.bonded = const [],
    this.discovered = const [],
    this.discovering = false,
    this.lastDevice,
    this.failure,
    this.profiles = const {},
  });

  final List<PrinterDevice> bonded;
  final List<PrinterDevice> discovered;
  final bool discovering;
  final PrinterDevice? lastDevice;
  final PrinterFailure? failure;

  /// Paper profile id per device id, as chosen in the picker (C2). Devices
  /// not listed use their remembered profile or the default.
  final Map<String, String> profiles;

  bool get isEmpty => bonded.isEmpty && discovered.isEmpty;

  PrintSelectingDevice copyWith({
    List<PrinterDevice>? bonded,
    List<PrinterDevice>? discovered,
    bool? discovering,
    PrinterDevice? lastDevice,
    PrinterFailure? Function()? failure,
    Map<String, String>? profiles,
  }) => PrintSelectingDevice(
    bonded: bonded ?? this.bonded,
    discovered: discovered ?? this.discovered,
    discovering: discovering ?? this.discovering,
    lastDevice: lastDevice ?? this.lastDevice,
    failure: failure == null ? this.failure : failure(),
    profiles: profiles ?? this.profiles,
  );

  @override
  List<Object?> get props => [
    bonded,
    discovered,
    discovering,
    lastDevice,
    failure,
    profiles,
  ];
}

/// A step of the job on one device.
sealed class PrintOnDevice extends PrintJobState {
  const PrintOnDevice(this.device, this.profile);

  final PrinterDevice device;
  final PrinterProfile profile;

  @override
  List<Object?> get props => [device, profile];
}

final class PrintPairing extends PrintOnDevice {
  const PrintPairing(super.device, super.profile);
}

final class PrintRendering extends PrintOnDevice {
  const PrintRendering(super.device, super.profile);
}

final class PrintConnecting extends PrintOnDevice {
  const PrintConnecting(super.device, super.profile);
}

final class PrintSending extends PrintOnDevice {
  const PrintSending(
    super.device,
    super.profile, {
    this.sent = 0,
    this.total = 0,
  });

  final int sent;
  final int total;

  double get progress => total == 0 ? 0 : (sent / total).clamp(0, 1);

  @override
  List<Object?> get props => [...super.props, sent, total];
}

final class PrintDone extends PrintOnDevice {
  const PrintDone(super.device, super.profile);
}

final class PrintFailed extends PrintJobState {
  const PrintFailed(this.failure, {this.device, this.profile});

  final PrinterFailure failure;
  final PrinterDevice? device;
  final PrinterProfile? profile;

  bool get canRetry => device != null && failure.isRetriable;

  @override
  List<Object?> get props => [failure, device, profile];
}
