import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'controllers/records_controller.dart';
import 'screens/add_screen.dart';
import 'screens/home_screen.dart';
import 'screens/list_screen.dart';
import 'services/storage.dart';
import 'services/theme_preferences.dart';
import 'theme/app_theme.dart';
import 'widgets/feedback.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotpaddApp.preloadFonts();
  await initializeDateFormatting('tr_TR');
  final dark = await ThemePreferences.readDarkMode();
  runApp(
    NotpaddApp(
      initialThemeMode: switch (dark) {
        true => ThemeMode.dark,
        false => ThemeMode.light,
        null => ThemeMode.system,
      },
    ),
  );
}

class NotpaddApp extends StatefulWidget {
  const NotpaddApp({
    super.key,
    this.storage,
    this.initialThemeMode = ThemeMode.system,
  });

  final ThemeMode initialThemeMode;
  final RecordStorage? storage;

  static final _themes = (
    light: appTheme(Brightness.light),
    dark: appTheme(Brightness.dark),
  );

  static Future<void> preloadFonts() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await GoogleFonts.pendingFonts([
      _themes.light.textTheme,
      _themes.dark.textTheme,
    ]);
  }

  @override
  State<NotpaddApp> createState() => _NotpaddAppState();
}

class _NotpaddAppState extends State<NotpaddApp> {
  late ThemeMode _themeMode = widget.initialThemeMode;
  bool _savingTheme = false;

  Future<void> _setDarkMode(bool dark) async {
    if (_savingTheme) return;
    setState(() => _savingTheme = true);
    try {
      await ThemePreferences.writeDarkMode(dark);
      if (mounted) _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    } finally {
      if (mounted) setState(() => _savingTheme = false);
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Notpadd',
    debugShowCheckedModeBanner: false,
    theme: NotpaddApp._themes.light,
    darkTheme: NotpaddApp._themes.dark,
    themeMode: _themeMode,
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: _LedgerShell(
      storage: widget.storage,
      setDarkMode: _savingTheme ? null : _setDarkMode,
    ),
  );
}

class _LedgerShell extends StatefulWidget {
  const _LedgerShell({this.storage, required this.setDarkMode});
  final Future<void> Function(bool)? setDarkMode;
  final RecordStorage? storage;

  @override
  State<_LedgerShell> createState() => _LedgerShellState();
}

class _LedgerShellState extends State<_LedgerShell>
    with SingleTickerProviderStateMixin {
  late final _controller = RecordsController(widget.storage ?? RecordStorage());
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    value: 1,
  );
  late Future<void> _loading;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _loading = _controller.load();
  }

  void _select(int tab) {
    if (_selected == tab) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _selected = tab);
    if (!MediaQuery.disableAnimationsOf(context)) _fade.forward(from: .55);
  }

  @override
  void dispose() {
    _fade.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _loading,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Kayıtlar okunamadı.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () =>
                        setState(() => _loading = _controller.load()),
                    child: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      return Scaffold(
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => FadeTransition(
            opacity: _fade,
            child: IndexedStack(
              index: _selected,
              children: [
                HomeScreen(
                  controller: _controller,
                  onAdd: () => _select(1),
                  onToggleTheme: widget.setDarkMode == null
                      ? null
                      : () async {
                          final dark =
                              Theme.of(context).brightness == Brightness.dark;
                          try {
                            await widget.setDarkMode!(!dark);
                          } catch (_) {
                            if (context.mounted) {
                              showMessage(
                                context,
                                'Tema tercihi kaydedilemedi.',
                              );
                            }
                          }
                        },
                  onList: () => _select(2),
                ),
                AddScreen(controller: _controller, onList: () => _select(2)),
                ListScreen(controller: _controller),
              ],
            ),
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          child: NavigationBar(
            animationDuration: const Duration(milliseconds: 100),
            selectedIndex: _selected,
            onDestinationSelected: _select,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Ana Sayfa',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_circle_outline),
                selectedIcon: Icon(Icons.add_circle),
                label: 'Ekle',
              ),
              NavigationDestination(
                icon: Icon(Icons.format_list_bulleted_rounded),
                label: 'Liste',
              ),
            ],
          ),
        ),
      );
    },
  );
}
