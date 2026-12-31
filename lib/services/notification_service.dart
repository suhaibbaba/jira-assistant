import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:triage/config/app_info.dart';

/// Shows native notifications on macOS and Windows. A failure is never worth
/// interrupting a sync for, so it is only logged.
class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;
  int _lastId = 0;

  /// Called when a notification is clicked.
  VoidCallback? onOpen;

  /// Sets the plugin up; the first time, macOS then asks for permission.
  Future<void> prepare() => _ready ??= _init();

  Future<void> _init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          macOS: DarwinInitializationSettings(
              requestBadgePermission: false, requestSoundPermission: true),
          windows: WindowsInitializationSettings(
            appName: AppInfo.appNameFull,
            appUserModelId: 'CodeSonix.Desk',
            // Never change it: Windows finds the app of a notification by it.
            guid: 'afba9168-fcef-4dbd-8d87-f447ebe38a98',
          ),
        ),
        onDidReceiveNotificationResponse: (_) => onOpen?.call(),
      );
    } catch (e) {
      debugPrint('[Notifications] not available: $e');
    }
  }

  Future<void> show(String title, String body) async {
    await prepare();
    try {
      await _plugin.show(id: ++_lastId, title: title, body: body);
    } catch (e) {
      debugPrint('[Notifications] not shown: $e');
    }
  }
}
