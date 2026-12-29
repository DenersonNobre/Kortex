import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports Flutter imports inside `domain/` or `reactive/` layers (`INV-05`).
class KortexNoFlutterInDomain extends AnalysisRule {
  /// Lint code reported when Flutter is imported in pure Dart layers.
  static const LintCode code = LintCode(
    'kortex_no_flutter_in_domain',
    "Avoid importing '{0}' inside domain/ or reactive/ layers.",
    correctionMessage: 'Keep domain and reactive layers pure Dart without Flutter dependencies.',
  );

  /// Creates the rule instance.
  KortexNoFlutterInDomain()
    : super(
        name: 'kortex_no_flutter_in_domain',
        description:
            'Disallow Flutter imports inside domain/ and reactive/ layers.',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final path = context.definingUnit.file.path.replaceAll('\\', '/');
    if (!path.contains('/domain/') && !path.contains('/reactive/')) return;
    registry.addImportDirective(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitImportDirective(ImportDirective node) {
    final uri = node.uri.stringValue;
    if (uri == null || !uri.startsWith('package:flutter/')) return;
    rule.reportAtNode(node, arguments: [uri]);
  }
}
