import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/helper/ui_utils.dart';
import 'package:flutter/material.dart';

/// Custom Download Button.
///
/// It will take minimum space.
class CustomDownloadButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const CustomDownloadButton({
    Key key,
    @required this.text,
    @required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding:
            EdgeInsets.symmetric(horizontal: 6, vertical: 6), // Minimum padding
        primary: PrimaryColor,
        textStyle: TextStyle(
          color: Theme.of(context).primaryColor,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusExtraSmall,
        ),
        minimumSize: Size(0, 0), // Override default minimum size constraints
        tapTargetSize:
            MaterialTapTargetSize.shrinkWrap, // Shrink button to content size
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 8),
      ),
    );
  }
}
