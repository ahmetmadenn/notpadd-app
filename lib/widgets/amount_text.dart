import 'package:material_ui/material_ui.dart';

import '../models/record.dart';
import '../utils/format.dart';

class AmountText extends StatelessWidget {
  const AmountText(this.cents, this.currency, {super.key, this.style});
  final int cents;
  final Currency currency;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    formatMoney(cents, currency),
    style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );
}
