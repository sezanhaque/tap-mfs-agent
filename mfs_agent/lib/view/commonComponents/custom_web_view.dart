import 'package:agentapp/helper/size_config.dart';
import 'package:flutter/material.dart';

import 'package:webview_flutter/webview_flutter.dart';
// #docregion platform_imports
// Import for Android features.
// Import for iOS/macOS features.

class CustomWebView extends StatelessWidget {
  final String? url;

  // WebViewController needs to be initialized in the build method or constructor
  CustomWebView({Key? key, required this.url}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    WebViewController webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading bar.
          },
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('https://www.youtube.com/')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(url!));

    return Expanded(
      child: Container(
        height: SizeConfig.screenHeight! * 0.8,
        width: SizeConfig.screenWidth,
        child: WebViewWidget(
          controller: webViewController,
        ),
      ),
    );
  }
}

