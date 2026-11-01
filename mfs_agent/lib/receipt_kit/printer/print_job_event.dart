import 'package:equatable/equatable.dart';

import '../core/printer/printer_device.dart';
import '../core/printer/printer_transport.dart';
import 'print_job.dart';

sealed class PrintJobEvent extends Equatable {
  const PrintJobEvent();

  @override
  List<Object?> get props => const [];
}

/// Print tapped. Dropped while a job runs (`droppable()`).
final class PrintRequested extends PrintJobEvent {
  const PrintRequested(this.job);

  final PrintJob job;

  @override
  List<Object?> get props => [job];
}

/// Re-check permission and radio after the user acted (dialog answered,
/// came back from Settings, tapped Refresh).
final class PrintAvailabilityRechecked extends PrintJobEvent {
  const PrintAvailabilityRechecked();
}

final class PrintPermissionRequested extends PrintJobEvent {
  const PrintPermissionRequested();
}

/// "Open settings" after a permanent refusal; Refresh re-checks on return.
final class PrintOpenSettingsRequested extends PrintJobEvent {
  const PrintOpenSettingsRequested();
}

final class PrintEnableBluetoothRequested extends PrintJobEvent {
  const PrintEnableBluetoothRequested();
}

/// Start (or restart) discovery for the picker (`restartable()`).
final class PrintDiscoveryRequested extends PrintJobEvent {
  const PrintDiscoveryRequested();
}

final class PrintDeviceSelected extends PrintJobEvent {
  const PrintDeviceSelected(this.device);

  final PrinterDevice device;

  @override
  List<Object?> get props => [device];
}

/// Paper profile chosen for a device from the picker.
final class PrintProfileChanged extends PrintJobEvent {
  const PrintProfileChanged(this.device, this.profileId);

  final PrinterDevice device;
  final String profileId;

  @override
  List<Object?> get props => [device, profileId];
}

/// Long-press on a device: print the test page instead of the job.
final class PrintTestPageRequested extends PrintJobEvent {
  const PrintTestPageRequested(this.device);

  final PrinterDevice device;

  @override
  List<Object?> get props => [device];
}

/// "Change printer" from the progress view, or Retry after a failure wants
/// the list again.
final class PrintChangePrinterRequested extends PrintJobEvent {
  const PrintChangePrinterRequested();
}

/// Retry the same job on the same device after a transport failure.
final class PrintRetryRequested extends PrintJobEvent {
  const PrintRetryRequested();
}

/// The sheet closed or the user cancelled: stop discovery, cancel a write,
/// disconnect, back to idle.
final class PrintCancelled extends PrintJobEvent {
  const PrintCancelled();
}

/// Internal: something the transport reported.
final class PrintTransportReported extends PrintJobEvent {
  const PrintTransportReported(this.event);

  final PrinterTransportEvent event;

  @override
  List<Object?> get props => [event];
}
