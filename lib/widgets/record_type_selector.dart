import 'package:material_ui/material_ui.dart';

import '../models/record.dart';

class RecordTypeSelector extends StatelessWidget {
  const RecordTypeSelector({
    super.key,
    required this.type,
    required this.onChanged,
  });

  final RecordType type;
  final ValueChanged<RecordType>? onChanged;

  @override
  Widget build(BuildContext context) => SegmentedButton<RecordType>(
    segments: [
      for (final option in RecordType.values)
        ButtonSegment(value: option, label: Text(option.label)),
    ],
    selected: {type},
    onSelectionChanged: onChanged == null
        ? null
        : (types) => onChanged!(types.single),
  );
}
