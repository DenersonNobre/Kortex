import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports `signal()` call-syntax invocations in favor of `.value` / `.peek()`.
class KortexUseSignalValue extends AnalysisRule {
  /// Lint code reported when a reactive signal is invoked as a function.
  static const LintCode code = LintCode(
    'kortex_use_signal_value',
    "Avoid invoking '{0}' with call syntax; use '.value' or '.peek()' instead.",
    correctionMessage: 'Replace signal() with signal.value.',
  );

  /// Creates the rule instance.
  KortexUseSignalValue()
    : super(
        name: 'kortex_use_signal_value',
        description:
            'Enforce .value / .peek() syntax instead of signal() call syntax.',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addFunctionExpressionInvocation(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  static const _signalTypes = <String>{
    'KortexSignal',
    'KortexComputed',
    'IKortexReadonlySignal',
    'KortexList',
    'KortexMap',
    'KortexSet',
  };

  @override
  void visitFunctionExpressionInvocation(FunctionExpressionInvocation node) {
    final typeName = node.function.staticType?.element?.name;
    if (typeName == null || !_signalTypes.contains(typeName)) return;
    rule.reportAtNode(node, arguments: [typeName]);
  }
}
