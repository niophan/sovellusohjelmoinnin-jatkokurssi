import 'package:material_ui/material_ui.dart';

import 'screens/history/progress_screen.dart';
import 'screens/workouts/workouts_screen.dart';

void main() => runApp(const MoroApp());

class MoroApp extends StatelessWidget {
  const MoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Product Card',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFFD9CBB2)),
      ),
      home: MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentPageIndex = 0;
  final _historyScreenKey = GlobalKey<HistoryScreenState>();
  late final screens = [
    const SessionsScreen(),
    HistoryScreen(key: _historyScreenKey),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: currentPageIndex, children: screens),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFFF6F3EE),
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
          if (index == 1) {
            _historyScreenKey.currentState?.refresh();
          }
        },
        indicatorColor: const Color(0xFFE8DEF8),
        selectedIndex: currentPageIndex,
        destinations: const <Widget>[
          NavigationDestination(
            selectedIcon: Icon(Icons.event_note),
            icon: Icon(Icons.event_note_outlined),
            label: 'Workouts',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.history),
            icon: Icon(Icons.history),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
