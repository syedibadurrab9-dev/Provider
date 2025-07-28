import 'package:flutter/material.dart';

class CustomSnackBar {
  static void show({
    required BuildContext context,
    required String message,
    String? heading,
    Color backgroundColor = const Color(0xFF323232),
    Color textColor = Colors.white,
    Duration duration = const Duration(seconds: 4),
    SnackBarAction? action,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16.0),
    ShapeBorder shape = const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
    TextStyle? messageStyle,
    TextStyle? headingStyle,
    IconData? icon,
    Color iconColor = Colors.white,
  }) {
    final snackBarContent = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, color: iconColor),
          SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (heading != null)
                Text(heading,
                    style: headingStyle ??
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
              if (heading != null) SizedBox(height: 4),
              Text(message, style: messageStyle ?? TextStyle(fontSize: 14, color: textColor)),
            ],
          ),
        ),
      ],
    );

    final snackBar = SnackBar(
      content: Padding(padding: padding, child: snackBarContent),
      backgroundColor: backgroundColor,
      duration: duration,
      action: action,
      shape: shape,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      elevation: 10.0,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }
}
