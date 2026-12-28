import 'dart:async';

/// Firestore keeps a write made offline on the device and sends it when the
/// connection is back, but the returned Future only completes after the
/// server confirms it. Waiting for it offline would keep a spinner running
/// forever, so we wait a short time and otherwise treat the write as queued.
///
/// Returns true if the server confirmed the write, false if it is queued.
Future<bool> waitForServer(
  Future<void> write, {
  Duration timeout = const Duration(seconds: 6),
}) async {
  final confirmed = write.then((_) => true);
  try {
    return await confirmed.timeout(timeout);
  } on TimeoutException {
    // The write is still pending; ignore a late error so it is not reported
    // as unhandled.
    confirmed.ignore();
    return false;
  }
}

/// Message shown when a change was saved on the device only.
const offlineSavedMessage =
    'You are offline. Saved on this device, it will sync when you are back online.';
