import 'dart:async';

///  Turns the EVENT "HomeScreen has settled the welcome overlay"
/// (shown OR skipped) into a Future that anyone can await.
class StartupGate {
  StartupGate._();

  static Completer<void>? _completer;

  static Completer<void> get welcomeSettled => _completer ??= Completer<void>();

  /// HomeScreen calls this exactly once per app start:
  /// right after showing the welcome overlay, OR in the skip branch.
  static void markWelcomeSettled() {
    if (!welcomeSettled.isCompleted) welcomeSettled.complete();
  }
}
