import 'package:flutter/material.dart';
import 'package:kortex/kortex.dart';
import 'package:kortex_br/kortex_br.dart';
import 'package:kortex_forms/kortex_forms.dart';

/// Dropdown form field for selecting one of the 27 Brazilian [UfBr] states.
class KortexUfDropdown extends StatelessWidget {
  /// Creates a UF dropdown bound to [field].
  const KortexUfDropdown({
    super.key,
    required this.field,
    this.label = 'UF',
  });

  /// Reactive form field.
  final KortexField<UfBr?> field;

  /// Input label.
  final String label;

  @override
  Widget build(BuildContext context) {
    return KortexWatch(
      builder: (context, _) => DropdownButtonFormField<UfBr>(
        initialValue: field.value,
        decoration: InputDecoration(
          labelText: label,
          errorText: field.touched.value ? field.error.value : null,
        ),
        items: [
          for (final uf in UfBr.values)
            DropdownMenuItem<UfBr>(
              value: uf,
              child: Text('${uf.code} - ${uf.name}'),
            ),
        ],
        onChanged: (value) => field.value = value,
      ),
    );
  }
}
