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

import 'package:kortex_lib/kortex_lib.dart';

typedef AppFailure = IFailure;
typedef AppResult<T> = IResult<T, IFailure>;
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

import 'package:kortex_lib/kortex_lib.dart';

/// Represents the current user session.
class SessionUser {
  const SessionUser({required this.id, required this.name});
  final String id;
  final String name;
}

/// Session provider abstraction.
abstract interface class ISessionProvider implements IKortexRepository {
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

import 'package:kortex_lib/kortex_lib.dart';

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
import 'package:kortex_lib/kortex_lib.dart';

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

String deviceOrientationTemplate() => '''
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Locks portrait orientation on phone-sized screens while keeping tablets/desktop free.
Future<void> configurePreferredOrientations({
  double phoneBreakpoint = 600,
}) async {
  if (kIsWeb) {
    return;
  }
  final view = PlatformDispatcher.instance.views.first;
  final logicalSize = view.physicalSize / view.devicePixelRatio;
  if (logicalSize.shortestSide < phoneBreakpoint) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
}
''';
