import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme.dart';
import 'features/settings/presentation/locale_provider.dart';
import 'features/wallets/presentation/wallet_providers.dart';
import 'features/wallets/presentation/wallets_page.dart';
import 'l10n/app_localizations.dart';

class NanabankApp extends ConsumerStatefulWidget {
  const NanabankApp({super.key});

  @override
  ConsumerState<NanabankApp> createState() => _NanabankAppState();
}

class _NanabankAppState extends ConsumerState<NanabankApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Interest and recurring deposits are applied whenever the app comes back.
    _lifecycle = AppLifecycleListener(
      onResume: () => mutate(ref, (_) async {}),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: ref.watch(localeProvider).value,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const WalletsPage(),
    );
  }
}
