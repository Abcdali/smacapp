// import 'package:app_settings/app_settings.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';

// class NotificationsServices {
//   FirebaseMessaging messaging = FirebaseMessaging.instance;
//   void requestnotificationspermission() async {
//     NotificationSettings settings = await messaging.requestPermission(
//       alert: true,
//       announcement: true,
//       badge: true,
//       carPlay: true,
//       criticalAlert: true,
//       provisional: true,
//       sound: true,
//     );
//     if (settings.authorizationStatus == AuthorizationStatus.authorized) {
//       print("User granted Permisiion");
//     } else if (settings.authorizationStatus ==
//         AuthorizationStatus.provisional) {
//       print("User granted provisional Permisiion");
//     } else {
//       AppSettings.openAppSettings();
//       print("User Denied permission");
//     }
//   }
// }
