import 'package:material_ui/material_ui.dart';

import '../models/record.dart';
import '../utils/format.dart';
import 'amount_text.dart';

class RecentRecords extends StatelessWidget {
  const RecentRecords({
    super.key,
    required this.records,
    required this.onViewAll,
  });
  final Iterable<LedgerRecord> records;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Son Kayıtlar', style: theme.textTheme.titleLarge),
            ),
            TextButton(onPressed: onViewAll, child: const Text('Tümünü Gör')),
          ],
        ),
        const SizedBox(height: 6),
        Card(
          child: records.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Henüz kayıt yok',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (final (index, record) in records.indexed) ...[
                      if (index > 0)
                        Divider(height: 1, color: colors.outlineVariant),
                      ListTile(
                        title: Text(
                          record.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(formatDate(record.date)),
                        trailing: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 150),
                          child: AmountText(
                            record.amountInCents,
                            record.currency,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
