import 'package:material_ui/material_ui.dart';

import '../models/record.dart';
import 'amount_text.dart';

class HomeTotals extends StatelessWidget {
  const HomeTotals({super.key, required this.records});

  final Iterable<LedgerRecord> records;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totals = <(Currency, RecordType), int>{};
    for (final record in records) {
      final key = (record.currency, record.type);
      totals[key] = (totals[key] ?? 0) + record.amountInCents;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Toplamlar', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Table(
              columnWidths: const {0: IntrinsicColumnWidth()},
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  children: [
                    const SizedBox(),
                    Text(
                      'Gelen',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelLarge,
                    ),
                    Text(
                      'Giden',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
                for (final currency in Currency.values)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(
                          currency.label,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      for (final type in RecordType.values)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, left: 6),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: AmountText(
                              totals[(currency, type)] ?? 0,
                              currency,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
