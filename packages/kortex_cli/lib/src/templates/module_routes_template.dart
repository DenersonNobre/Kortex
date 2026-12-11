String moduleRoutesTemplate(String pascal, String moduleName) =>
    '''
import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';

import '${moduleName}_controller.dart';
import '${moduleName}_page.dart';

// DESIGN NOTE (UC-16.03): this route-level KortexScope is intentionally KEPT even
// though the generated page is now self-contained (its own internal scope shadows
// this provider with an identical create). It is not a leak: the outer scope is
// disposed together with the route, and modules relying on scoped injection of
// other dependencies keep working unchanged.
Route<dynamic> build${pascal}Route() {
  return MaterialPageRoute<void>(
    builder: (_) => KortexScope(
      providers: [
        KortexProvider<${pascal}Controller>(create: (_) => ${pascal}Controller()),
      ],
      child: const ${pascal}Page(),
    ),
  );
}
''';
