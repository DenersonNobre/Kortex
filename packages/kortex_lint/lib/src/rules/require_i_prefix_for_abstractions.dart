import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Reports public `abstract` or `interface` classes whose name does not start
/// with the `I` prefix followed by an uppercase letter (e.g. `IUserRepository`).
class RequireIPrefixForAbstractions extends AnalysisRule {
  /// Lint code reported when a public abstract/interface class omits `I`.
  static const LintCode code = LintCode(
    'require_i_prefix_for_abstractions',
    'Public abstract and interface classes must start with the "I" prefix.',
    correctionMessage:
        'Rename the class to start with "I" followed by an uppercase letter '
        '(for example, I{0}).',
  );

  /// Creates the rule instance.
  RequireIPrefixForAbstractions()
    : super(
        name: 'require_i_prefix_for_abstractions',
        description:
            'Warn when a public abstract or interface class does not start '
            'with the "I" prefix.',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _AbstractionVisitor(onViolation: reportAtNode);
    registry.addClassDeclaration(this, visitor);
  }

  /// Collects all violating class declarations in [unit] (used by unit tests).
  static List<AstNode> findViolations(CompilationUnit unit) {
    final violations = <AstNode>[];
    unit.accept(_UnitCollector(violations.add));
    return violations;
  }
}

class _UnitCollector extends RecursiveAstVisitor<void> {
  _UnitCollector(this.onViolation);

  final void Function(AstNode node) onViolation;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    _AbstractionVisitor(onViolation: onViolation).visitClassDeclaration(node);
    super.visitClassDeclaration(node);
  }
}

class _AbstractionVisitor extends SimpleAstVisitor<void> {
  _AbstractionVisitor({required this.onViolation});

  static final RegExp _validPrefix = RegExp(r'^I[A-Z]');

  final void Function(AstNode node) onViolation;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final isAbstraction =
        node.abstractKeyword != null || node.interfaceKeyword != null;
    if (!isAbstraction) return;

    final name = node.namePart.typeName.lexeme;
    if (name.startsWith('_')) return;

    if (!_validPrefix.hasMatch(name)) {
      onViolation(node);
    }
  }
}
