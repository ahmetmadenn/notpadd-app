import 'package:material_ui/material_ui.dart';

import '../controllers/records_controller.dart';
import '../models/record.dart';
import '../services/excel_export.dart';
import '../widgets/feedback.dart';
import '../widgets/filter_bar.dart';
import '../widgets/page_content.dart';
import '../widgets/record_card.dart';
import '../widgets/record_form.dart';
import '../widgets/record_type_selector.dart';
import '../widgets/summary_card.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key, required this.controller});
  final RecordsController controller;

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  DateTimeRange? _range;
  Currency? _currency;
  RecordType _type = RecordType.received;
  bool _exporting = false;

  List<LedgerRecord> _filtered({required RecordType? type}) {
    final range = _range;
    final records = widget.controller.records.reversed
        .where((record) {
          final date = DateUtils.dateOnly(record.date);
          return (type == null || record.type == type) &&
              (_currency == null || record.currency == _currency) &&
              (range == null ||
                  (!date.isBefore(range.start) && !date.isAfter(range.end)));
        })
        .indexed
        .toList();
    records.sort((a, b) {
      final byDate = b.$2.date.compareTo(a.$2.date);
      return byDate == 0 ? a.$1.compareTo(b.$1) : byDate;
    });
    return records.map((entry) => entry.$2).toList();
  }

  Future<void> _pickRange() async {
    final range = await showDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200, 12, 31),
    );
    if (range != null && mounted) setState(() => _range = range);
  }

  Future<void> _export() async {
    if (_exporting) return;
    final bothTypes = await fadeDialog<bool>(
      context,
      (dialog) => AlertDialog(
        title: const Text('Excele Aktar'),
        content: const Text('Tarih ve para birimi filtreleri uygulanır.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text('Yalnızca ${_type.label}'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Alınan ve Verilen birlikte'),
          ),
        ],
      ),
    );
    if (!mounted || bothTypes == null || _exporting) return;
    final records = _filtered(type: bothTypes ? null : _type);
    if (records.isEmpty) {
      showMessage(context, 'Aktarılacak kayıt yok.');
      return;
    }
    setState(() => _exporting = true);
    try {
      await ExcelExport().share(records);
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Excel dosyası oluşturulamadı veya paylaşılamadı.',
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _delete(LedgerRecord record) async {
    final confirmed = await fadeDialog<bool>(
      context,
      (dialog) => AlertDialog(
        title: const Text('Kayıt silinsin mi?'),
        content: Text('${record.name} adlı kayıt silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialog).colorScheme.error,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final index = await widget.controller.remove(record);
      if (!mounted || index < 0) return;
      final messenger = ScaffoldMessenger.of(context);
      final controller = widget.controller;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Kayıt silindi.'),
            action: SnackBarAction(
              label: 'Geri Al',
              onPressed: () async {
                try {
                  await controller.restore(record, index);
                } catch (_) {
                  if (mounted) showMessage(context, 'Kayıt geri yüklenemedi.');
                }
              },
            ),
          ),
        );
    } catch (_) {
      if (mounted) showMessage(context, 'Kayıt silinemedi. Tekrar deneyin.');
    }
  }

  void _edit(LedgerRecord record) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 180),
      ),
      builder: (sheet) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          24 + MediaQuery.viewInsetsOf(sheet).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Kaydı Düzenle',
                      style: Theme.of(sheet).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(sheet),
                    tooltip: 'Kapat',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              RecordForm(
                record: record,
                onSave: (updated) async {
                  try {
                    await widget.controller.save(updated);
                  } catch (_) {
                    if (sheet.mounted) {
                      await fadeDialog<void>(
                        sheet,
                        (dialog) => AlertDialog(
                          title: const Text('Kayıt güncellenemedi'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialog),
                              child: const Text('Tamam'),
                            ),
                          ],
                        ),
                      );
                    }
                    return false;
                  }
                  if (sheet.mounted &&
                      ModalRoute.of(sheet)?.isCurrent == true) {
                    Navigator.pop(sheet);
                  }
                  return true;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final records = _filtered(type: _type);
    final totals = <Currency, int>{};
    for (final record in records) {
      totals.update(
        record.currency,
        (value) => value + record.amountInCents,
        ifAbsent: () => record.amountInCents,
      );
    }
    return PageContent(
      children: [
        Text('Kayıt Listesi', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(
          '${records.length} kayıt',
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 18),
        RecordTypeSelector(
          type: _type,
          onChanged: (type) => setState(() => _type = type),
        ),
        const SizedBox(height: 12),
        SummaryCard(totals: totals),
        const SizedBox(height: 12),
        FilterBar(
          range: _range,
          currency: _currency,
          onRange: _pickRange,
          onCurrency: (value) => setState(() => _currency = value),
          onClear: () => setState(() {
            _range = null;
            _currency = null;
          }),
          onExport: _export,
          exporting: _exporting,
        ),
        const SizedBox(height: 18),
        if (records.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 32,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _range != null || _currency != null
                        ? 'Filtrelere uygun kayıt yok'
                        : '${_type.label} kayıt yok',
                  ),
                ],
              ),
            ),
          ),
        for (final record in records) ...[
          RecordCard(
            key: ValueKey(record.id),
            record: record,
            onEdit: () => _edit(record),
            onDelete: () => _delete(record),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
