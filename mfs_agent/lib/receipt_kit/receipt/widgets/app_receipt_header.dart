import 'package:flutter/material.dart';

import '../../ui/kit_visual.dart';
import '../../ui/kit_visual_view.dart';

/// Service logo on the left (hidden when there is none, or it fails to load),
/// TAP logo on the right.
class AppReceiptHeader extends StatelessWidget {
  const AppReceiptHeader({
    required this.tapLogo,
    required this.logoBox,
    super.key,
    this.logoUrl,
  });

  final String? logoUrl;
  final KitVisual tapLogo;

  /// Side of the square each logo is fitted into, logical pixels.
  final double logoBox;

  /// The service logo as drawn — and as precached before a capture, so both
  /// read the same decoded entry. `null` when there is no logo.
  static KitVisual? serviceLogo(String? url, double logoBox) {
    if (url == null || url.trim().isEmpty) return null;
    return KitVisual.network(url: url.trim(), size: logoBox);
  }

  @override
  Widget build(BuildContext context) {
    final logo = serviceLogo(logoUrl, logoBox);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (logo != null)
          SizedBox(
            width: logoBox,
            height: logoBox,
            // Nothing while loading and nothing on failure: a broken service
            // logo must not leave a hole or a glyph on the paper.
            child: KitVisualView(visual: logo, quiet: true),
          )
        else
          const SizedBox.shrink(),
        SizedBox(
          width: logoBox,
          height: logoBox,
          child: KitVisualView(visual: tapLogo),
        ),
      ],
    );
  }
}
