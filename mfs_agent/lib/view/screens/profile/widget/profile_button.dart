import 'package:agentapp/util/dimensions.dart';
import 'package:agentapp/util/styles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool? isButtonActive;
  final Function onTap;

  const ProfileButton({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isButtonActive,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap as void Function()?,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.PADDING_SIZE_SMALL,
          vertical: isButtonActive != null
              ? Dimensions.PADDING_SIZE_EXTRA_SMALL
              : Dimensions.PADDING_SIZE_DEFAULT,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: Colors.grey[Get.isDarkMode ? 800 : 200]!,
              spreadRadius: 1,
              blurRadius: 5,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 25),
            SizedBox(width: Dimensions.PADDING_SIZE_SMALL),
            Expanded(child: Text(title, style: robotoRegular)),
            isButtonActive != null
                ? Switch(
                    value: isButtonActive!,
                    onChanged: (bool isActive) => onTap(),
                    // Use thumbColor instead of activeThumbColor
                    thumbColor: WidgetStateProperty.resolveWith<Color?>((
                      states,
                    ) {
                      if (states.contains(WidgetState.selected)) {
                        return Theme.of(context).primaryColor;
                      }
                      return null; // Fallback to default for unselected
                    }),
                    // Use trackColor instead of activeTrackColor
                    trackColor: WidgetStateProperty.resolveWith<Color?>((
                      states,
                    ) {
                      if (states.contains(WidgetState.selected)) {
                        return Theme.of(
                          context,
                        ).primaryColor.withValues(alpha: 0.5);
                      }
                      return null;
                    }),
                  )
                : SizedBox(),
          ],
        ),
      ),
    );
  }
}
