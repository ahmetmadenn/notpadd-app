import 'package:material_ui/material_ui.dart';

import '../models/record.dart';
import 'amount_text.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.totals});
  final Map<Currency, int> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Toplamlar', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final currency in Currency.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Text(
                      currency.label,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: AmountText(totals[currency] ?? 0, currency),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
