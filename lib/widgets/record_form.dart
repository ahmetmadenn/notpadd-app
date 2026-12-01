import 'package:material_ui/material_ui.dart';

import '../models/record.dart';
import '../utils/amount_input_formatter.dart';
import '../utils/format.dart';
import 'record_type_selector.dart';

class RecordForm extends StatefulWidget {
  const RecordForm({super.key, this.record, required this.onSave, this.onBack});
  final LedgerRecord? record;
  final Future<bool> Function(LedgerRecord) onSave;
  final VoidCallback? onBack;

  @override
  State<RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<RecordForm> {
  static int _nextId = 0;
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.record?.name);
  late final _amount = TextEditingController(
    text: widget.record == null
        ? null
        : editableAmount(widget.record!.amountInCents),
  );
  late final _description = TextEditingController(
    text: widget.record?.description,
  );
  late DateTime _date =
      widget.record?.date ?? DateUtils.dateOnly(DateTime.now());
  late Currency _currency = widget.record?.currency ?? Currency.tl;
  late RecordType _type = widget.record?.type ?? RecordType.received;
  bool _saving = false;

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200, 12, 31),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  Future<void> _submit() async {
    if (_saving || !_key.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _saving = true);
    final saved = await widget.onSave(
      LedgerRecord(
        id:
            widget.record?.id ??
            '${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        date: _date,
        name: _name.text.trim(),
        amountInCents: parseAmount(_amount.text)!,
        currency: _currency,
        type: _type,
        description: _description.text.trim(),
      ),
    );
    if (!mounted) return;
    if (saved && widget.record == null) {
      _key.currentState!.reset();
      _name.clear();
      _amount.clear();
      _description.clear();
      _date = DateUtils.dateOnly(DateTime.now());
      _currency = Currency.tl;
      _type = RecordType.received;
    }
    setState(() => _saving = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Form(
      key: _key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: _saving ? null : _chooseDate,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 19,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('Tarih')),
                Text(formatDate(_date), style: theme.textTheme.titleSmall),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _name,
            enabled: !_saving,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Ad Soyad'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Ad soyad girin.'
                : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _amount,
            inputFormatters: const [AmountInputFormatter()],
            enabled: !_saving,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Miktar',
              hintText: '0,00',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'Miktar girin.';
              final amount = parseAmount(value);
              return amount == null ? 'Geçerli bir miktar girin.' : null;
            },
          ),
          const SizedBox(height: 18),
          Text('Kayıt Tipi', style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          RecordTypeSelector(
            type: _type,
            onChanged: _saving ? null : (type) => setState(() => _type = type),
          ),
          const SizedBox(height: 18),
          Text('Para Tipi', style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          SegmentedButton<Currency>(
            segments: [
              for (final currency in Currency.values)
                ButtonSegment(value: currency, label: Text(currency.label)),
            ],
            selected: {_currency},
            onSelectionChanged: _saving
                ? null
                : (values) => setState(() => _currency = values.single),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _description,
            enabled: !_saving,
            textCapitalization: TextCapitalization.sentences,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Açıklama',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_rounded),
            label: Text(
              widget.record == null ? 'Kaydet' : 'Değişiklikleri Kaydet',
            ),
          ),
          if (widget.onBack case final back?) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: _saving ? null : back,
              child: const Text('Listeye Dön'),
            ),
          ],
        ],
      ),
    );
  }
}
