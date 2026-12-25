String coreTemplate() => r'''
/// Central core utilities barrel for the application.
library;

export 'session/session.dart';
export 'types/types.dart';
export 'ui/error_feedback_mixin.dart';
export 'ui/error_snackbar_listener.dart';
''';

String coreTypesTemplate() => r'''
/// Shared application result aliases.
library;

import 'package:kortex/kortex.dart';

/// Expected business failure with a stable [code] and a human [message].
final class AppFailure {
  /// Creates a failure with [code] and [message].
  const AppFailure(this.code, this.message);

  /// Stable code for branching (never free text).
  final String code;

  /// Human-readable message for display/logging.
  final String message;
}

/// Standard app result: Success<T, AppFailure> or Failure<T, AppFailure>.
typedef AppResult<T> = IResult<T, AppFailure>;

/// Standard async app result.
typedef AppResultAsync<T> = Future<IResult<T, AppFailure>>;
''';

String coreSessionTemplate() => r'''
/// Session module barrel.
library;

export 'session_failures.dart';
export 'session_provider.dart';
''';

String coreSessionProviderTemplate() => r'''
/// Minimal session provider contract.
library;

import 'package:kortex/kortex.dart';

/// Represents the current user session.
class SessionUser {
  const SessionUser({required this.id, required this.name});
  final String id;
  final String name;
}

/// Session provider abstraction.
abstract interface class ISessionProvider {
  SessionUser get currentUser;
}

/// In-memory session provider for local/dev usage.
class InMemorySessionProvider implements ISessionProvider {
  InMemorySessionProvider(this._user);
  final SessionUser _user;

  @override
  SessionUser get currentUser => _user;

  factory InMemorySessionProvider.demo() =>
      InMemorySessionProvider(const SessionUser(id: 'demo', name: 'Demo'));
}
''';

String coreSessionFailuresTemplate() => r'''
/// Session-related failures.
library;

abstract final class SessionFailures {
  static const unauthenticated = 'session.unauthenticated';
}
''';

String coreErrorFeedbackMixinTemplate() => r'''
/// Error feedback mixin for controllers.
library;

import 'package:kortex/kortex.dart';

mixin KortexErrorMixin on IKortexController {
  final KortexSignal<String> error = KortexSignal<String>('');

  void publishError(String message) {
    error.value = message;
  }
}
''';

String coreErrorSnackbarListenerTemplate() => r'''
/// Listens to an error signal and shows a SnackBar.
library;

import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

class KortexErrorSnackBarListener extends StatelessWidget {
  const KortexErrorSnackBarListener({
    super.key,
    required this.error,
    required this.child,
  });

  final KortexSignal<String> error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, _) {
        final message = error.value;
        if (message.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message)),
            );
            error.value = '';
          });
        }
        return child;
      },
    );
  }
}
''';
