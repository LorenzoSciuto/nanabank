import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/section_title.dart';
import '../../../l10n/app_localizations.dart';
import 'locale_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(localeProvider).value?.languageCode;
    final options = {null: l.systemLanguage, 'en': l.english, 'it': l.italian};
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: RadioGroup<String?>(
        groupValue: current,
        onChanged: (code) => ref
            .read(localeProvider.notifier)
            .set(code == null ? null : Locale(code)),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SectionTitle(l.language),
            ),
            for (final e in options.entries)
              RadioListTile<String?>(value: e.key, title: Text(e.value)),
          ],
        ),
      ),
    );
  }
}
