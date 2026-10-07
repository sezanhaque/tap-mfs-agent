import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../helper/colors_utils.dart';
import '../../util/app_constants.dart';
import 'app_update_gate_service.dart';

const Color _backdropColor = Color(0xFFEDF7F2);
const Color _textColor = Color(0xFF3C3C3C);
const Color _dividerColor = Color(0xFFEFEFEF);

/// Full-screen force update / maintenance overlay. Hosted by `GateHost` above
/// the Navigator (not a route), so it survives navigation; back-press blocked
/// by `GateHost`. Mirrors the Customer App's `ForceUpdateDialgoue` and
/// `MaintenanceDialogue` layouts.
///
/// iOS can't exit programmatically (App Store rule), so the exit buttons are
/// Android-only.
///
/// @author Sayedul Haque Sarker sezansarker@gmail.com
class AppUpdateGateOverlay extends StatelessWidget {
  final AppUpdateGate gate;

  const AppUpdateGateOverlay({super.key, required this.gate});

  @override
  Widget build(BuildContext context) {
    return switch (gate) {
      ForceUpdateGate(:final link) => _GateCard(
        title: 'new_update_available'.tr,
        message: 'new_update_msg'.tr,
        buttons: [
          if (GetPlatform.isAndroid)
            _GateButton(
              text: 'disagree'.tr,
              outlined: true,
              onPressed: SystemNavigator.pop,
            ),
          _GateButton(text: 'agree'.tr, onPressed: () => _openStore(link)),
        ],
      ),
      MaintenanceGate(:final message) => _GateCard(
        title: 'warning'.tr,
        message: message,
        buttons: [
          if (GetPlatform.isAndroid)
            _GateButton(text: 'close'.tr, onPressed: SystemNavigator.pop),
        ],
      ),
    };
  }

  /// Opens the server link; falls back to the Play Store listing on Android.
  /// The overlay stays up — the user comes back to it until they update.
  static Future<void> _openStore(String? link) async {
    if (link != null && link.isNotEmpty) {
      await _launch(Uri.parse(link));
      return;
    }
    if (!GetPlatform.isAndroid) return;

    const packageName = AppConstants.APP_PACKAGE_NAME;
    final opened = await _launch(Uri.parse('market://details?id=$packageName'));
    if (!opened) {
      await _launch(
        Uri.parse('https://play.google.com/store/apps/details?id=$packageName'),
      );
    }
  }

  /// `canLaunchUrl` is skipped on purpose: the manifest has no VIEW `<queries>`
  /// entry, so it would report false on Android 11+.
  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('AppUpdateGateOverlay: cannot open $uri: $e');
      return false;
    }
  }
}

class _GateCard extends StatelessWidget {
  final String title;
  final String message;
  final List<Widget> buttons;

  const _GateCard({
    required this.title,
    required this.message,
    required this.buttons,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _backdropColor,
      child: SafeArea(
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: PrimaryColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _textColor,
                    ),
                  ),
                ),
                Container(
                  height: 0.7,
                  margin: const EdgeInsets.only(top: 8, bottom: 12),
                  color: _dividerColor,
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      message,
                      style: const TextStyle(fontSize: 14, color: _textColor),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      for (var i = 0; i < buttons.length; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        buttons[i],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GateButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool outlined;

  const _GateButton({
    required this.text,
    required this.onPressed,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: outlined ? Colors.white : PrimaryColor,
          foregroundColor: outlined ? PrimaryColor : BtnTextColor,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: outlined
                ? const BorderSide(color: PrimaryColor, width: 0.5)
                : BorderSide.none,
          ),
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        child: Text(text.toUpperCase()),
      ),
    );
  }
}
