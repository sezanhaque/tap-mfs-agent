import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/receipt/receipt_data.dart';
import '../ui/kit_boundary_capture.dart';
import '../ui/kit_button.dart';
import '../ui/kit_divider.dart';
import '../ui/kit_error_state.dart';
import '../ui/kit_tokens.dart';
import '../ui/kit_visual_view.dart';
import 'app_receipt_actions_config.dart';
import 'app_receipt_branding_config.dart';
import 'app_receipt_ports.dart';
import 'app_receipt_strings.dart';
import 'receipt_dialog_cubit.dart';
import 'widgets/app_receipt_action_bar.dart';
import 'widgets/app_receipt_header.dart';
import 'widgets/app_receipt_paper.dart';
import 'widgets/receipt_paper_palette.dart';

/// Where the dialog's receipt comes from: ready data, or a loader it runs
/// itself (the shared success screen will pass a loader).
sealed class ReceiptSource {
  const ReceiptSource();

  const factory ReceiptSource.ready(ReceiptData data) = ReadyReceiptSource;

  /// [load] answers `null` when the receipt could not be fetched; the dialog
  /// then shows an error with Retry.
  const factory ReceiptSource.loader(Future<ReceiptData?> Function() load) =
      LoaderReceiptSource;
}

final class ReadyReceiptSource extends ReceiptSource {
  const ReadyReceiptSource(this.data);

  final ReceiptData data;
}

final class LoaderReceiptSource extends ReceiptSource {
  const LoaderReceiptSource(this.load);

  final Future<ReceiptData?> Function() load;
}

/// Everything one receipt dialog needs besides the data.
final class ReceiptDialogConfig {
  const ReceiptDialogConfig({
    required this.branding,
    required this.actions,
    required this.strings,
    required this.ports,
    required this.fileNameBase,
    this.shareText,
    this.onPrint,
    this.captureWidthPx = defaultCaptureWidthPx,
    this.logoTimeout = defaultLogoTimeout,
    this.blurSigma = defaultBlurSigma,
  });

  /// Fixed target width of the saved picture (§5.1): the same file on every
  /// device, whatever its pixel ratio.
  static const double defaultCaptureWidthPx = 800;

  /// How long a capture waits for the service logo before going without it.
  static const Duration defaultLogoTimeout = Duration(seconds: 3);

  static const double defaultBlurSigma = 6;

  final ReceiptBrandingConfig branding;
  final ResolvedReceiptActionsConfig actions;
  final ReceiptStrings strings;
  final ReceiptPorts ports;

  /// `TAP_Receipt_{trxId}`; the cubit appends the timestamp.
  final String fileNameBase;

  /// Caption for Share, built by the caller — [ReceiptData] is generic.
  final String? shareText;

  /// Print tapped. Null with `actions.print` true shows the button and does
  /// nothing visible; pass a handler or switch the action off.
  final VoidCallback? onPrint;
  final double captureWidthPx;
  final Duration logoTimeout;
  final double blurSigma;
}

/// Opens the receipt as a full-screen dialog over a blurred, dimmed
/// background (B11, §4.5). Returns when it is closed — by Close, a barrier
/// tap or system back.
///
/// Pushed on the root navigator so it sits over a bottom sheet; closing it
/// returns to the sheet (B21).
Future<void> showAppReceiptDialog({
  required BuildContext context,
  required ReceiptSource source,
  required ReceiptDialogConfig config,
}) {
  return showGeneralDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: config.strings.close,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (_, _, _) => AppReceiptDialog(source: source, config: config),
    transitionBuilder: (_, animation, _, child) {
      final sigma = config.blurSigma * animation.value;
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}

/// The dialog's content: Close at the top right, the card with the scrolling
/// paper and the pinned action bar.
class AppReceiptDialog extends StatefulWidget {
  const AppReceiptDialog({
    required this.source,
    required this.config,
    super.key,
  });

  final ReceiptSource source;
  final ReceiptDialogConfig config;

  @override
  State<AppReceiptDialog> createState() => _AppReceiptDialogState();
}

class _AppReceiptDialogState extends State<AppReceiptDialog> {
  final GlobalKey _paperKey = GlobalKey(debugLabel: 'receipt-paper');

  /// `null` while loading, then the data; [_failed] marks a loader failure.
  late final ValueNotifier<ReceiptData?> _data;
  final ValueNotifier<bool> _failed = ValueNotifier(false);
  late final ReceiptDialogCubit _cubit;

  @override
  void initState() {
    super.initState();
    _data = ValueNotifier(switch (widget.source) {
      ReadyReceiptSource(:final data) => data,
      LoaderReceiptSource() => null,
    });
    _cubit = ReceiptDialogCubit(
      capture: _capture,
      ports: widget.config.ports,
      strings: widget.config.strings,
      fileNameBase: widget.config.fileNameBase,
      shareText: widget.config.shareText,
      onPrint: widget.config.onPrint,
    );
    if (widget.source case LoaderReceiptSource()) _load();
  }

  @override
  void dispose() {
    _cubit.close();
    _data.dispose();
    _failed.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final source = widget.source;
    if (source is! LoaderReceiptSource) return;
    _failed.value = false;
    final data = await source.load();
    if (!mounted) return;
    if (data == null) {
      _failed.value = true;
    } else {
      _data.value = data;
    }
  }

  /// One PNG of the paper at [ReceiptDialogConfig.captureWidthPx] wide. Waits
  /// for the service logo (bounded), then for the frame, so the picture is
  /// never taken with a hole where the logo goes (§5.1).
  Future<Uint8List?> _capture() async {
    final data = _data.value;
    if (data == null) return null;

    final logo = AppReceiptHeader.serviceLogo(
      data.logoUrl,
      AppReceiptPaper.logoBox,
    );
    if (logo != null && mounted) {
      // The same decoded entry the header reads, so once this lands the
      // header paints it on the next frame. Errors are the header's to
      // hide; a slow host is cut off and the paper goes without the logo.
      await precacheKitVisual(
        logo,
        context: context,
      ).timeout(widget.config.logoTimeout, onTimeout: () {});
    }
    if (!mounted) return null;
    // Two frames: one for the image stream to deliver, one to paint it.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return null;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return null;

    final boundary = _paperKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return null;
    final ratio = widget.config.captureWidthPx / boundary.size.width;
    return captureBoundaryPng(
      _paperKey,
      pixelRatio: ratio,
      background: ReceiptPaperPalette.paper,
    );
  }

  Rect? _originOf(BuildContext buttonContext) {
    final box = buttonContext.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    return BlocProvider<ReceiptDialogCubit>.value(
      value: _cubit,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KitSpacing.md),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: KitButton.text(
                  text: config.strings.close,
                  size: KitButtonSize.compact,
                  customColor: Colors.black,
                  semanticLabel: config.strings.close,
                  suffixIcon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              KitSpacing.spaceVerticalSmall,
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: config.branding.paperMaxWidth,
                    ),
                    child: Material(
                      color: ReceiptPaperPalette.paper,
                      clipBehavior: Clip.antiAlias,
                      shape: const RoundedRectangleBorder(
                        borderRadius: KitBorders.dialog,
                      ),
                      child: ValueListenableBuilder<ReceiptData?>(
                        valueListenable: _data,
                        builder: (context, data, _) => data == null
                            ? _Pending(
                                failed: _failed,
                                strings: config.strings,
                                onRetry: _load,
                              )
                            : _Card(
                                data: data,
                                config: config,
                                paperKey: _paperKey,
                                onShare: (buttonContext) => _cubit.share(
                                  origin: _originOf(buttonContext),
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.data,
    required this.config,
    required this.paperKey,
    required this.onShare,
  });

  final ReceiptData data;
  final ReceiptDialogConfig config;
  final GlobalKey paperKey;
  final void Function(BuildContext buttonContext) onShare;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // The paper scrolls inside the card; Close and the action bar stay
        // put. Its own repaint boundary, so scrolling it never repaints the
        // blurred backdrop (§7.7) — and it is what the capture reads.
        Flexible(
          child: SingleChildScrollView(
            child: RepaintBoundary(
              key: paperKey,
              child: AppReceiptPaper(data: data, branding: config.branding),
            ),
          ),
        ),
        if (config.actions.hasAny) ...[
          const KitDivider(thickness: 0.3),
          BlocSelector<ReceiptDialogCubit, ReceiptDialogState, ReceiptAction?>(
            selector: (state) => state.busy,
            builder: (context, busy) {
              final cubit = context.read<ReceiptDialogCubit>();
              return AppReceiptActionBar(
                actions: config.actions,
                strings: config.strings,
                busy: busy,
                onSave: cubit.save,
                onShare: onShare,
                onPrint: cubit.print,
              );
            },
          ),
        ],
      ],
    );
  }
}

/// Loader variant: a spinner, or the error with Retry.
class _Pending extends StatelessWidget {
  const _Pending({
    required this.failed,
    required this.strings,
    required this.onRetry,
  });

  final ValueListenable<bool> failed;
  final ReceiptStrings strings;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(KitSpacing.lg),
      child: ValueListenableBuilder<bool>(
        valueListenable: failed,
        builder: (context, failed, _) => failed
            ? KitErrorState(
                message: strings.genericError,
                retryLabel: strings.retry,
                onRetry: onRetry,
              )
            : const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator.adaptive()),
              ),
      ),
    );
  }
}
