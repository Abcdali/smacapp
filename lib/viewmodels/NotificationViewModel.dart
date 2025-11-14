import 'package:flutter/material.dart';
import 'package:smac/services/socket_service.dart';

/// Notification ViewModel to handle socket notifications
class NotificationViewModel extends ChangeNotifier {
  List<Map<String, dynamic>> notifications = [];

  bool _socketConnected = false;

  /// Call this once when the provider is initialized
  void connectSocketIfNeeded() {
    if (_socketConnected) return;
    _socketConnected = true;

    final socket = SocketService.instance.socket;

    socket.on('newNotification', (data) {
      print("Socket notification received: $data");

      // store notification in list
      notifications.insert(0, Map<String, dynamic>.from(data));

      notifyListeners();
    });

    print("Notification Socket Connected ✅");
  }

  /// Clear all notifications
  void clearNotifications() {
    notifications.clear();
    notifyListeners();
  }
}

/// Show in-app popup notification (like WhatsApp)
void showInAppNotification(BuildContext context, String title, String message) {
  final overlay = Overlay.of(context);
  if (overlay == null) return;

  // Use 'late' to reference OverlayEntry inside its builder
  late OverlayEntry overlayEntry;

  overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      top: 50,
      left: 16,
      right: 16,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Icon(Icons.message, color: Colors.blue),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text(message),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () => overlayEntry.remove(),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  overlay.insert(overlayEntry);

  // Auto remove after 3 seconds
  Future.delayed(Duration(seconds: 3), () {
    overlayEntry.remove();
  });
}
