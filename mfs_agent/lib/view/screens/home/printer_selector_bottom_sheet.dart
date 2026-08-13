import 'package:agentapp/controller/printer_controller.dart';
import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:agentapp/services/thermal_printer_service.dart';
import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/view/commonComponents/custom_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

/// Show the paired-device picker and resolve to the chosen printer, or null if
/// the agent dismissed the sheet without picking one.
///
/// Devices come from the OS bonded list, so a printer has to be paired in
/// Android Bluetooth settings once before it appears here — hence the pairing
/// hint at the bottom. Turning the radio on does not need that trip: the sheet
/// raises Android's enable-Bluetooth dialog in place and reloads itself.
Future<BluetoothInfo?> showPrinterSelectorBottomSheet() async {
  final PrinterController controller = PrinterController.instance;

  // Populate the list while the sheet animates in.
  controller.loadDevices();

  return Get.bottomSheet<BluetoothInfo>(
    Container(
      padding: EdgeInsets.all(Dimensions.PADDING_SIZE_DEFAULT),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _header(),
            const Divider(),
            Flexible(child: _deviceList(controller)),
            const SizedBox(height: 8.0),
            _pairingHint(),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

/// Sheet title with a close action.
Widget _header() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      Text(
        'select_printer'.tr,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      ),
      CustomIconButton(
        icon: Icons.clear,
        alignment: Alignment.center,
        color: ErrorColor,
        onPressed: () => Get.back<BluetoothInfo>(),
      ),
    ],
  );
}

/// The paired device list, plus its loading, radio-off and empty states.
Widget _deviceList(PrinterController controller) {
  return Obx(() {
    if (controller.isLoadingDevices.value) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Only App Info can undo a "Don't ask again", so this state links there
    // rather than to anything Bluetooth.
    if (controller.permissionBlocked.value) {
      return _emptyState(
        icon: Icons.lock_outline,
        message: 'printer_permission_permanently_denied'.tr,
        actionLabel: 'open_app_settings'.tr,
        onAction: openAppSettings,
      );
    }

    if (!controller.isBluetoothOn.value) {
      return _emptyState(
        icon: Icons.bluetooth_disabled,
        message: 'printer_bluetooth_off'.tr,
        actionLabel: 'turn_on_bluetooth'.tr,
        onAction: controller.enableBluetooth,
      );
    }

    if (controller.devices.isEmpty) {
      return _emptyState(
        icon: Icons.print_disabled,
        message: 'no_paired_printer_found'.tr,
        actionLabel: 'refresh'.tr,
        onAction: controller.loadDevices,
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      itemCount: controller.devices.length,
      separatorBuilder: (_, _) => const Divider(height: 1.0),
      itemBuilder: (BuildContext context, int index) {
        final BluetoothInfo device = controller.devices[index];
        final bool isSelected = device.macAdress == controller.savedMac.value;

        return ListTile(
          leading: Icon(
            ThermalPrinterService.likelyPrinter(device)
                ? Icons.print
                : Icons.bluetooth,
            color: isSelected ? PrimaryColor : HeaderFrontColor,
          ),
          title: Text(
            device.name.isEmpty ? 'unknown_device'.tr : device.name,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          subtitle: Text(
            device.macAdress,
            style: const TextStyle(fontSize: 12.0),
          ),
          trailing: isSelected
              ? Icon(Icons.check_circle, color: PrimaryColor)
              : null,
          onTap: () async {
            await controller.selectPrinter(device);
            Get.back<BluetoothInfo>(result: device);
          },
          // Diagnostic: long-press prints a numbered capability test page that
          // shows which ESC/POS commands this printer's firmware supports.
          onLongPress: () => controller.printSelfTest(device.macAdress),
        );
      },
    );
  });
}

/// Shared empty/error state with a single recovery action.
Widget _emptyState({
  required IconData icon,
  required String message,
  required String actionLabel,
  required VoidCallback onAction,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 48.0, color: HeaderFrontColor),
        const SizedBox(height: 12.0),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12.0),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    ),
  );
}

/// Reminder that pairing happens in Android settings, not in the app.
Widget _pairingHint() {
  return Container(
    padding: const EdgeInsets.all(12.0),
    decoration: BoxDecoration(
      color: HeaderBackgroundColor,
      borderRadius: BorderRadiusSmall,
    ),
    child: Row(
      children: <Widget>[
        Icon(Icons.info_outline, size: 18.0, color: HeaderFrontColor),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            'printer_pairing_hint'.tr,
            style: const TextStyle(fontSize: 12.0),
          ),
        ),
      ],
    ),
  );
}
