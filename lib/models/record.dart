enum Currency {
  tl('TL', '₺'),
  eur('EUR', '€'),
  usd('USD', r'$');

  const Currency(this.label, this.symbol);
  final String label;
  final String symbol;
}

enum RecordType {
  received('Alınan'),
  given('Verilen');

  const RecordType(this.label);
  final String label;
}

class LedgerRecord {
  const LedgerRecord({
    required this.id,
    required this.date,
    required this.name,
    required this.amountInCents,
    required this.currency,
    required this.type,
    required this.description,
  });

  final String id;
  final DateTime date;
  final String name;
  final int amountInCents;
  final Currency currency;
  final RecordType type;
  final String description;

  factory LedgerRecord.fromJson(Map<String, dynamic> json) => LedgerRecord(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    name: json['name'] as String,
    amountInCents: json['amountInCents'] as int,
    currency: Currency.values.byName(json['currency'] as String),
    type: json['type'] == null
        ? RecordType.received
        : RecordType.values.byName(json['type'] as String),
    description: json['description'] as String,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'name': name,
    'amountInCents': amountInCents,
    'currency': currency.name,
    'type': type.name,
    'description': description,
  };
}
