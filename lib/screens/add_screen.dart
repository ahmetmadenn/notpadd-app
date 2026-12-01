import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../controllers/records_controller.dart';
import '../widgets/feedback.dart';
import '../widgets/page_content.dart';
import '../widgets/record_form.dart';

class AddScreen extends StatelessWidget {
  const AddScreen({super.key, required this.controller, required this.onList});
  final RecordsController controller;
  final VoidCallback onList;

  @override
  Widget build(BuildContext context) => PageContent(
    children: [
      Text('Yeni Kayıt', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 22),
      RecordForm(
        onBack: onList,
        onSave: (record) async {
          try {
            await controller.save(record);
          } catch (_) {
            if (context.mounted) {
              showMessage(context, 'Kayıt kaydedilemedi. Tekrar deneyin.');
            }
            return false;
          }
          if (context.mounted) {
            unawaited(
              fadeDialog<void>(
                context,
                (dialog) => AlertDialog(
                  icon: Icon(
                    Icons.check_circle_outline,
                    color: Theme.of(dialog).colorScheme.primary,
                    size: 36,
                  ),
                  title: const Text('Kayıt başarılı bir şekilde işlendi'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialog),
                      child: const Text('Tamam'),
                    ),
                  ],
                ),
              ),
            );
          }
          return true;
        },
      ),
    ],
  );
}
