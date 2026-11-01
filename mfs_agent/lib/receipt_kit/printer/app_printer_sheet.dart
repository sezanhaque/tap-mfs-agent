import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/printer/printer_device.dart';
import '../core/printer/printer_profile.dart';
import '../ui/kit_button.dart';
import '../ui/kit_error_state.dart';
import '../ui/kit_sheet_scaffold.dart';
import '../ui/kit_tokens.dart';
import 'app_printer_strings.dart';
import 'print_job_bloc.dart';
import 'print_job_event.dart';
import 'print_job_state.dart';
import 'print_job_service.dart';

/// Opens the printer sheet over [bloc]'s state and resolves when it closes.
/// Closing it cancels whatever the job was doing (§7.8).
///
/// The one sheet for the whole flow: permission and radio states, the device
/// list, pairing / rendering / connecting / sending progress with
/// **Change printer**, done, and failure with Retry.
Future<void> showAppPrinterSheet({
  required BuildContext context,
  required PrintJobService service,
  required PrinterStrings strings,
  required void Function(String message) showMessage,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: KitColors.whiteIce,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(
      borderRadius: KitBorders.appWrapperTopBorderRadius,
    ),
    builder: (_) => BlocProvider<PrintJobBloc>.value(
      value: service.bloc,
      child: AppPrinterSheet(strings: strings, showMessage: showMessage),
    ),
  );
  service.cancel();
}

class AppPrinterSheet extends StatelessWidget {
  const AppPrinterSheet({
    required this.strings,
    required this.showMessage,
    super.key,
  });

  final PrinterStrings strings;
  final void Function(String message) showMessage;

  /// How long "Done" stays before the sheet closes itself.
  static const Duration doneLinger = Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    return BlocListener<PrintJobBloc, PrintJobState>(
      listenWhen: (previous, current) => current is PrintDone,
      listener: (context, state) {
        showMessage(strings.sent);
        unawaited(
          Future<void>.delayed(doneLinger).then((_) {
            if (context.mounted) Navigator.of(context).maybePop();
          }),
        );
      },
      child: BlocBuilder<PrintJobBloc, PrintJobState>(
        builder: (context, state) => KitSheetScaffold(
          title: strings.selectPrinter,
          showCloseButton: true,
          closeTooltip: strings.close,
          child: SizedBox(
            // Keeps the sheet a steady height while states swap.
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: _Body(state: state, strings: strings),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.strings});

  final PrintJobState state;
  final PrinterStrings strings;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PrintJobBloc>();
    return switch (state) {
      PrintIdle() || PrintCheckingPermission() => const _Spinner(),
      PrintPermissionDenied(:final permanently) => _Placeholder(
        icon: Icons.lock_outline_rounded,
        message: permanently
            ? strings.permissionPermanentlyDenied
            : strings.permissionDenied,
        actionLabel: permanently
            ? strings.openAppSettings
            : strings.allowPermission,
        onAction: () => bloc.add(
          permanently
              ? const PrintOpenSettingsRequested()
              : const PrintPermissionRequested(),
        ),
        secondaryLabel: permanently ? strings.refresh : null,
        onSecondary: () => bloc.add(const PrintAvailabilityRechecked()),
      ),
      PrintBluetoothOff() => _Placeholder(
        icon: Icons.bluetooth_disabled_rounded,
        message: strings.bluetoothOff,
        actionLabel: strings.turnOnBluetooth,
        onAction: () => bloc.add(const PrintEnableBluetoothRequested()),
        secondaryLabel: strings.refresh,
        onSecondary: () => bloc.add(const PrintAvailabilityRechecked()),
      ),
      PrintLocationOff() => _Placeholder(
        icon: Icons.location_off_rounded,
        message: strings.locationOff,
        actionLabel: strings.refresh,
        onAction: () => bloc.add(const PrintAvailabilityRechecked()),
      ),
      PrintUnsupported() => _Placeholder(
        icon: Icons.print_disabled_rounded,
        message: strings.unsupported,
      ),
      final PrintSelectingDevice selecting => _DeviceList(
        state: selecting,
        strings: strings,
      ),
      final PrintOnDevice onDevice => _Progress(
        state: onDevice,
        strings: strings,
      ),
      final PrintFailed failed => _Placeholder(
        icon: Icons.error_outline_rounded,
        message: strings.failureMessage(failed.failure.code),
        actionLabel: failed.canRetry ? strings.retry : strings.changePrinter,
        onAction: () => bloc.add(
          failed.canRetry
              ? const PrintRetryRequested()
              : const PrintChangePrinterRequested(),
        ),
        secondaryLabel: failed.canRetry ? strings.changePrinter : null,
        onSecondary: () => bloc.add(const PrintChangePrinterRequested()),
      ),
    };
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator.adaptive());
}

/// One message, one action, an optional second one.
class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final actionLabel = this.actionLabel;
    final onAction = this.onAction;
    if (actionLabel == null || onAction == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(KitSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: KitIconSizes.body, color: KitColors.suvaGray),
              KitSpacing.spaceVerticalMedium,
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    return KitErrorState(
      icon: icon,
      message: message,
      retryLabel: actionLabel,
      onRetry: onAction,
      actionLabel: secondaryLabel,
      onAction: onSecondary,
    );
  }
}

class _DeviceList extends StatelessWidget {
  const _DeviceList({required this.state, required this.strings});

  final PrintSelectingDevice state;
  final PrinterStrings strings;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PrintJobBloc>();
    final theme = Theme.of(context);
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.failure case final failure?)
          Padding(
            padding: const EdgeInsets.only(bottom: KitSpacing.sm),
            child: Text(
              strings.failureMessage(failure.code),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        Expanded(
          child: state.isEmpty && !state.discovering
              ? _Placeholder(
                  icon: Icons.print_disabled_rounded,
                  message: isIOS
                      ? strings.iosClassicHint
                      : strings.noPrinterFound,
                  actionLabel: strings.refresh,
                  onAction: () => bloc.add(const PrintDiscoveryRequested()),
                )
              : ListView(
                  children: [
                    if (state.bonded.isNotEmpty) ...[
                      _Header(strings.pairedDevices),
                      for (final device in state.bonded)
                        _DeviceTile(
                          device: device,
                          state: state,
                          strings: strings,
                        ),
                    ],
                    if (!isIOS ||
                        state.discovered.isNotEmpty ||
                        state.discovering)
                      _Header(
                        state.discovering
                            ? strings.searching
                            : strings.availableDevices,
                        trailing: state.discovering
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : IconButton(
                                tooltip: strings.refresh,
                                icon: const Icon(Icons.refresh_rounded),
                                onPressed: () =>
                                    bloc.add(const PrintDiscoveryRequested()),
                              ),
                      ),
                    for (final device in state.discovered)
                      _DeviceTile(
                        device: device,
                        state: state,
                        strings: strings,
                      ),
                  ],
                ),
        ),
        KitSpacing.spaceVerticalVerySmall,
        Text(
          isIOS
              ? strings.testPrintHint
              : '${strings.pairingHint} ${strings.testPrintHint}',
          style: theme.textTheme.bodySmall?.copyWith(color: KitColors.suvaGray),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: KitSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.device,
    required this.state,
    required this.strings,
  });

  final PrinterDevice device;
  final PrintSelectingDevice state;
  final PrinterStrings strings;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PrintJobBloc>();
    final theme = Theme.of(context);
    final highlighted = device.id == state.lastDevice?.id;
    final profileId = state.profiles[device.id] ?? bloc.profileIdOf(device);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        device.looksLikePrinter ? Icons.print_rounded : Icons.bluetooth_rounded,
        color: highlighted ? theme.colorScheme.primary : KitColors.suvaGray,
      ),
      title: Text(
        device.hasName ? device.name! : strings.unknownDevice,
        style: TextStyle(
          fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      subtitle: Text(device.id, style: theme.textTheme.bodySmall),
      trailing: _PaperChip(
        profileId: profileId,
        strings: strings,
        onChanged: (id) => bloc.add(PrintProfileChanged(device, id)),
      ),
      onTap: () => bloc.add(PrintDeviceSelected(device)),
      onLongPress: () => bloc.add(PrintTestPageRequested(device)),
    );
  }
}

/// 58 mm ⇄ 80 mm toggle per device (C2).
class _PaperChip extends StatelessWidget {
  const _PaperChip({
    required this.profileId,
    required this.strings,
    required this.onChanged,
  });

  final String profileId;
  final PrinterStrings strings;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final is80 = profileId == PrinterProfile.mm80.id;
    return ActionChip(
      label: Text(is80 ? strings.paperSize80 : strings.paperSize58),
      avatar: const Icon(Icons.straighten_rounded, size: KitIconSizes.xs),
      visualDensity: VisualDensity.compact,
      onPressed: () =>
          onChanged(is80 ? PrinterProfile.mm58.id : PrinterProfile.mm80.id),
    );
  }
}

/// Pairing / rendering / connecting / sending on one device, with a
/// progress bar, **Change printer** (C3) and **Cancel**.
class _Progress extends StatelessWidget {
  const _Progress({required this.state, required this.strings});

  final PrintOnDevice state;
  final PrinterStrings strings;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PrintJobBloc>();
    final theme = Theme.of(context);
    final name = state.device.hasName
        ? state.device.name!
        : strings.unknownDevice;
    final (String step, double? progress) = switch (state) {
      PrintPairing() => (strings.pairing, null),
      PrintRendering() => (strings.rendering, null),
      PrintConnecting() => (strings.connecting, null),
      PrintSending(:final progress) => (strings.sending, progress),
      PrintDone() => (strings.done, 1.0),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(KitSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              state is PrintDone
                  ? Icons.check_circle_rounded
                  : Icons.print_rounded,
              size: KitIconSizes.body,
              color: theme.colorScheme.primary,
            ),
            KitSpacing.spaceVerticalMedium,
            Text(
              strings.printingTo(name),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            KitSpacing.spaceVerticalVerySmall,
            Text(
              step,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            KitSpacing.spaceVerticalMedium,
            LinearProgressIndicator(value: progress),
            KitSpacing.spaceVerticalLarge,
            if (state is! PrintDone)
              KitButton.outline(
                text: strings.changePrinter,
                size: KitButtonSize.small,
                onPressed: () => bloc.add(const PrintChangePrinterRequested()),
              ),
            // Deviation from Merchant: a Cancel button next to Change printer.
            // It only closes the sheet; the single cancel path is
            // showAppPrinterSheet's service.cancel() once the sheet is gone.
            if (state is! PrintDone) ...[
              KitSpacing.spaceVerticalSmall,
              KitButton.text(
                text: strings.cancel,
                size: KitButtonSize.small,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
