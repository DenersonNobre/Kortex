import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:kortex_lint/src/fixes/use_signal_value_fix.dart';
import 'package:kortex_lint/src/rules/avoid_kortex_side_effect_in_computed.dart';
import 'package:kortex_lint/src/rules/avoid_kortex_signal_in_build.dart';
import 'package:kortex_lint/src/rules/avoid_undisposed_kortex_signal.dart';
import 'package:kortex_lint/src/rules/kortex_dispose_effect.dart';
import 'package:kortex_lint/src/rules/kortex_no_flutter_in_domain.dart';
import 'package:kortex_lint/src/rules/kortex_no_global_locator.dart';
import 'package:kortex_lint/src/rules/kortex_use_signal_value.dart';
import 'package:kortex_lint/src/rules/require_i_prefix_for_abstractions.dart';

/// Entrypoint for the Kortex analyzer plugin.
final plugin = KortexLintPlugin();

/// Registers Kortex static analysis rules.
class KortexLintPlugin extends Plugin {
  @override
  String get name => 'kortex_lint';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(AvoidUndisposedKortexSignal());
    registry.registerWarningRule(AvoidKortexSignalInBuild());
    registry.registerWarningRule(AvoidKortexSideEffectInComputed());
    registry.registerWarningRule(RequireIPrefixForAbstractions());
    registry.registerWarningRule(KortexNoFlutterInDomain());
    registry.registerWarningRule(KortexUseSignalValue());
    registry.registerWarningRule(KortexDisposeEffect());
    registry.registerWarningRule(KortexNoGlobalLocator());
    registry.registerFixForRule(
      KortexUseSignalValue.code,
      UseSignalValueFix.new,
    );
  }
}
