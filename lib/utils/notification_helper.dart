import 'package:flutter/material.dart';
import 'in_app_notification_widget.dart';

void showInAppNotification(BuildContext context, String title, String message) {
  final overlay = Overlay.of(context);
  if (overlay == null) {
    debugPrint("⚠️ Overlay context is null, cannot show notification");
    return;
  }

  final overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: 50,
      left: 0,
      right: 0,
      child: InAppNotification(title: title, message: message),
    ),
  );

  overlay.insert(overlayEntry);

  // Remove after 3 seconds
  Future.delayed(const Duration(seconds: 3), () {
    overlayEntry.remove();
  });
}
