import 'package:material_ui/material_ui.dart';

import '../models/record.dart';
import '../utils/format.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.range,
    required this.currency,
    required this.onRange,
    required this.onCurrency,
    required this.onClear,
    required this.onExport,
    required this.exporting,
  });

  final DateTimeRange? range;
  final Currency? currency;
  final VoidCallback onRange, onClear, onExport;
  final ValueChanged<Currency?> onCurrency;
  final bool exporting;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Filtreler', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onRange,
            icon: const Icon(Icons.date_range_outlined, size: 19),
            label: Text(
              range == null
                  ? 'Tarih Aralığı'
                  : '${formatDate(range!.start)} – ${formatDate(range!.end)}',
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<Currency>(
            key: ValueKey(currency),
            initialValue: currency,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Para Birimi'),
            items: [
              const DropdownMenuItem<Currency>(child: Text('Tümü')),
              for (final option in Currency.values)
                DropdownMenuItem(value: option, child: Text(option.label)),
            ],
            onChanged: onCurrency,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.end,
            children: [
              TextButton(
                onPressed: range != null || currency != null ? onClear : null,
                child: const Text('Temizle'),
              ),
              FilledButton.tonalIcon(
                onPressed: exporting ? null : onExport,
                icon: exporting
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.file_download_outlined, size: 19),
                label: const Text('Excele Aktar'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
