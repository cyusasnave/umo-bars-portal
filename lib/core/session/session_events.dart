import 'dart:async';

enum SessionEvent { expired }

/// Raised by the API layer when a refresh fails; the session controller opens
/// the sign-in sheet over the current screen so the user keeps their place.
class SessionEvents {
  final _controller = StreamController<SessionEvent>.broadcast();

  Stream<SessionEvent> get stream => _controller.stream;

  void expired() => _controller.add(SessionEvent.expired);

  void dispose() => _controller.close();
}
