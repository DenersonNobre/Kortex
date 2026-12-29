import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

/// Quick fix that replaces `signal()` with `signal.value`.
class UseSignalValueFix extends ResolvedCorrectionProducer {
  /// Fix kind metadata shown in the IDE lightbulb menu.
  static const FixKind _fixKind = FixKind(
    'kortex.fix.useSignalValue',
    50,
    "Replace with '.value'",
  );

  /// Creates the correction producer.
  UseSignalValueFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final target = node;
    if (target is! FunctionExpressionInvocation) return;
    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(range.node(target.argumentList), '.value');
    });
  }
}
