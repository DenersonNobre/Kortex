import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports `kortexEffect(...)` or `KortexEffect(...)` created without
/// storing its disposer or registering it with `KortexAutoDispose`.
class KortexDisposeEffect extends AnalysisRule {
  /// Lint code reported when an effect disposer is ignored.
  static const LintCode code = LintCode(
    'kortex_dispose_effect',
    "Store or register the disposer returned by '{0}' so it is cleaned up on dispose().",
    correctionMessage: 'Assign the returned disposer to a field and call it in dispose(), or use KortexAutoDispose.',
  );

  /// Creates the rule instance.
  KortexDisposeEffect()
    : super(
        name: 'kortex_dispose_effect',
        description:
            'Warn when kortexEffect/KortexEffect disposer is discarded.',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addExpressionStatement(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  static const _effectNames = {'kortexEffect', 'KortexEffect'};

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    final expr = node.expression;
    if (expr is MethodInvocation &&
        _effectNames.contains(expr.methodName.name)) {
      rule.reportAtNode(expr, arguments: [expr.methodName.name]);
    } else if (expr is InstanceCreationExpression &&
        _effectNames.contains(expr.constructorName.type.name.lexeme)) {
      rule.reportAtNode(
        expr,
        arguments: [expr.constructorName.type.name.lexeme],
      );
    }
  }
}
