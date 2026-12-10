import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/create_report_screen.dart';
import 'screens/recap_screen.dart';

void main() {
  runApp(const LostFoundApp());
}

class LostFoundApp extends StatefulWidget {
  const LostFoundApp({super.key});

  @override
  State<LostFoundApp> createState() => _LostFoundAppState();
}

class _LostFoundAppState extends State<LostFoundApp> {
  bool _isDark = false;
  String _locale = 'id'; 

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '#145 | Lost & Found',
      // Orange Theme nim Ganjil
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.orange.shade800,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/home': (_) => _MainScaffold(
              isDarkMode: _isDark,
              onToggleTheme: (v) => setState(() => _isDark = v),
              locale: _locale,
              onChangeLocale: (l) => setState(() => _locale = l),
            ),
      },
    );
  }
}

// Navigation Drawer

class _MainScaffold extends StatefulWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggleTheme;
  final String locale;
  final ValueChanged<String> onChangeLocale;

  const _MainScaffold({
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.locale,
    required this.onChangeLocale,
  });

  @override
  State<_MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<_MainScaffold> {
  int _selectedIndex = 0;
  final _homeKey = GlobalKey<HomeScreenState>();

  static const _titles = [
    '#145 | Daftar Barang',
    '#145 | Rekapitulasi',
  ];

  static const _icons = [
    Icons.list_alt,
    Icons.bar_chart,
  ];

  static const _labels = ['Daftar Barang', 'Rekapitulasi'];

  void _openCreateReport() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateReportScreen(
          onCreated: (item) => _homeKey.currentState?.addItem(item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(key: _homeKey),
      RecapScreen(
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        locale: widget.locale,
        onChangeLocale: widget.onChangeLocale,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap',
            onPressed: () => widget.onToggleTheme(!widget.isDarkMode),
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openCreateReport,
              icon: const Icon(Icons.add),
              label: const Text('Buat Laporan'),
            )
          : null,
      //Navigation Drawer
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).appBarTheme.backgroundColor,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.search, size: 48, color: Colors.white),
                  SizedBox(height: 8),
                  Text(
                    'Lost & Found',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'NIM #145',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            for (int i = 0; i < _labels.length; i++)
              ListTile(
                leading: Icon(
                  _icons[i],
                  color: _selectedIndex == i ? Colors.orange : null,
                ),
                title: Text(
                  _labels[i],
                  style: TextStyle(
                    fontWeight: _selectedIndex == i
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: _selectedIndex == i ? Colors.orange : null,
                  ),
                ),
                selected: _selectedIndex == i,
                onTap: () {
                  setState(() => _selectedIndex = i);
                  Navigator.pop(context);
                },
              ),
            // "Buat Laporan" di drawer
            ListTile(
              leading: Icon(
                Icons.add_circle_outline,
                color: Colors.orange.shade700,
              ),
              title: const Text('Buat Laporan'),
              onTap: () {
                Navigator.pop(context);
                _openCreateReport();
              },
            ),
            const Divider(),
            ListTile(
              leading: Icon(
                widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
              ),
              title: Text(widget.isDarkMode ? 'Mode Terang' : 'Mode Gelap'),
              onTap: () {
                widget.onToggleTheme(!widget.isDarkMode);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: pages[_selectedIndex],
    );
  }
}
