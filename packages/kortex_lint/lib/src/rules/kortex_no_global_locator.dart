import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports global Service Locator patterns (`INV-06`).
class KortexNoGlobalLocator extends AnalysisRule {
  /// Lint code reported when a global Service Locator call is detected.
  static const LintCode code = LintCode(
    'kortex_no_global_locator',
    "Avoid global Service Locator '{0}'; inject dependencies via KortexScope instead.",
    correctionMessage: 'Provide dependencies through KortexScope and read them via BuildContext.',
  );

  /// Creates the rule instance.
  KortexNoGlobalLocator()
    : super(
        name: 'kortex_no_global_locator',
        description: 'Disallow global Service Locator patterns (INV-06).',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addMethodInvocation(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  static const _locatorTargets = {'GetIt', 'Get', 'sl', 'locator'};
  static const _locatorMethods = {'put', 'find', 'get', 'registerSingleton'};

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final targetName = node.target?.toSource();
    if (targetName == null) return;
    if (_locatorTargets.contains(targetName) &&
        _locatorMethods.contains(node.methodName.name)) {
      rule.reportAtNode(
        node,
        arguments: ['$targetName.${node.methodName.name}'],
      );
    }
  }
}
