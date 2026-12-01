import 'package:material_ui/material_ui.dart';

import '../controllers/records_controller.dart';
import '../utils/format.dart';
import '../widgets/home_totals.dart';
import '../widgets/page_content.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/recent_records.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onAdd,
    required this.onList,
    required this.onToggleTheme,
  });
  final RecordsController controller;
  final VoidCallback onAdd, onList;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return PageContent(
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Notpadd', style: theme.textTheme.headlineLarge),
            ),
            const SizedBox(width: 12),
            IconButton.outlined(
              onPressed: onToggleTheme,
              tooltip: dark ? 'Açık temaya geç' : 'Koyu temaya geç',
              icon: Icon(
                dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Bugün: ${formatDate(DateTime.now())}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        HomeTotals(records: controller.records),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final add = QuickActionCard(
              title: 'Yeni Kayıt Ekle',
              description: 'Yeni bir kayıt oluştur',
              icon: Icons.add_rounded,
              filled: true,
              onTap: onAdd,
            );
            final list = QuickActionCard(
              title: 'Kayıt Listesi',
              description: 'Kayıtlarını görüntüle',
              icon: Icons.list_alt_outlined,
              detail: '${controller.records.length} kayıt',
              onTap: onList,
            );
            if (constraints.maxWidth >= 580) {
              return Row(
                children: [
                  Expanded(child: add),
                  const SizedBox(width: 12),
                  Expanded(child: list),
                ],
              );
            }
            return Column(children: [add, const SizedBox(height: 12), list]);
          },
        ),
        const SizedBox(height: 24),
        RecentRecords(records: controller.recent, onViewAll: onList),
      ],
    );
  }
}
