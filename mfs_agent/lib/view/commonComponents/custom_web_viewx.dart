import 'package:agentapp/helper/size_config.dart';
import 'package:flutter/material.dart';
import 'package:webviewx/webviewx.dart';

class CustomWebViewX extends StatelessWidget {
  final String url;
  final WebViewXController webViewController;
  final initialContent =
      '<h4> This is some hardcoded HTML code embedded inside the webview <h4> <h2> Hello world! <h2>';

  const CustomWebViewX({Key key, @required this.url, this.webViewController})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: SizeConfig.screenHeight * 0.8,
        width: SizeConfig.screenWidth,
        child: WebViewX(
          initialContent: initialContent,
          initialSourceType: SourceType.html,
          onWebViewCreated: (WebViewXController webViewController) {
            webViewController = webViewController;
            webViewController.loadContent(this.url, SourceType.url);
          },
        ),
      ),
    );
  }
}
