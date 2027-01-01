import 'package:flutter/services.dart';

/// Notifications permission — first-entry native request
/// (Hamza, 2027-01-01; Agent.md «الإشعارات وإذنها»).
///
/// Flutter side of the contract. The native half is ChatGPT's job
/// (Agent.md: Swift on iPhone, Kotlin on Android) and must register
/// the `atlas/notifications` MethodChannel with exactly these
/// methods:
///
/// * `requestIfFirstEntry` -> bool? — on the very first entry only,
///   show the OS prompt (Android 13+ `POST_NOTIFICATIONS` runtime
///   permission; iOS `UNUserNotificationCenter.requestAuthorization`
///   with alert/badge/sound). Returns true = granted, false =
///   declined, null = already asked on an earlier entry (never ask
///   again, never nag). The native side persists the "asked" flag
///   (UserDefaults / SharedPreferences) so a decline is respected
///   forever until the user re-enables it themselves.
/// * `status` -> String — 'granted' | 'denied' | 'notDetermined'.
/// * `openSettings` -> bool — open this app's system notification
///   settings (the Settings re-enable path after a decline).
///
/// Until that native code lands, every call fails soft: the channel
/// is unregistered, [requestIfFirstEntry] returns null, and the app
/// runs fully — declining or missing permission never blocks any
/// feature, and the in-app notifications centre keeps working.
abstract final class AtlasNotifications {
  static const _channel = MethodChannel('atlas/notifications');

  static bool _askedThisRun = false;

  /// Call once when the user first reaches the entry screen.
  /// Fire-and-forget: never await it in a way that blocks entry.
  static Future<bool?> requestIfFirstEntry() async {
    if (_askedThisRun) return null;
    _askedThisRun = true;
    try {
      return await _channel.invokeMethod<bool>('requestIfFirstEntry');
    } on MissingPluginException {
      // Native half not registered yet (ChatGPT, Swift/Kotlin).
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// 'granted' | 'denied' | 'notDetermined' | 'unavailable'.
  static Future<String> status() async {
    try {
      return await _channel.invokeMethod<String>('status') ?? 'unavailable';
    } on MissingPluginException {
      return 'unavailable';
    } on PlatformException {
      return 'unavailable';
    }
  }

  /// Settings re-enable: sends the user to the OS settings page for
  /// this app's notifications. Returns false while native is absent.
  static Future<bool> openSettings() async {
    try {
      return await _channel.invokeMethod<bool>('openSettings') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
