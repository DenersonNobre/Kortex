String mainTemplate() => '''
import 'app/app.dart';
import 'app/app_bootstrap.dart';

/// Application entry point.
Future<void> main() => AppBootstrap.run(const App());
''';
