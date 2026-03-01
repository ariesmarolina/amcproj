// main.dart
// Key change: AppState.init() is now awaited before the app launches.
// This loads all saved data from shared_preferences so the app
// starts with your last state instead of blank defaults.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'state/app_state.dart';

void main() async {
  // Required before any async work in main()
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Create state and load saved data from disk BEFORE showing the app
  final appState = AppState();
  await appState.init(); // ← reads shared_preferences and populates all lists

  runApp(ArxxApp(appState: appState));
}

class ArxxApp extends StatelessWidget {
  final AppState appState;
  const ArxxApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AppStateProvider(
      state: appState, // ← pre-loaded state passed in
      child: MaterialApp(
        title: 'Arxx',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFFAFAFF),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFFAFAFF),
            foregroundColor: Color(0xFF0D0D1A),
            elevation: 0,
            surfaceTintColor: Colors.transparent,
          ),
        ),
        home: const MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    MessagesScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateProvider.of(context);
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        messageBadge: state.totalUnreadMessages,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final int messageBadge;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.currentIndex, required this.messageBadge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFF),
        border: Border(top: BorderSide(color: const Color(0xFF6C63FF).withOpacity(0.12), width: 1)),
        boxShadow: [BoxShadow(color: const Color(0xFF6C63FF).withOpacity(0.06), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(children: [
            _NavItem(icon: Icons.home_rounded, outlinedIcon: Icons.home_outlined, selected: currentIndex == 0, onTap: () => onTap(0)),
            _NavItem(icon: Icons.chat_bubble_rounded, outlinedIcon: Icons.chat_bubble_outline_rounded, selected: currentIndex == 1, onTap: () => onTap(1), badge: messageBadge),
            _NavItem(icon: Icons.favorite_rounded, outlinedIcon: Icons.favorite_border_rounded, selected: currentIndex == 2, onTap: () => onTap(2)),
            _NavItem(icon: Icons.person_rounded, outlinedIcon: Icons.person_outline_rounded, selected: currentIndex == 3, onTap: () => onTap(3)),
          ]),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData outlinedIcon;
  final bool selected;
  final VoidCallback onTap;
  final int? badge;
  const _NavItem({required this.icon, required this.outlinedIcon, required this.selected, required this.onTap, this.badge});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(selected ? icon : outlinedIcon, size: 26,
                  color: selected ? const Color(0xFF6C63FF) : const Color(0xFFB0B0C8)),
              if (badge != null && badge! > 0)
                Positioned(
                  top: -4, right: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFF4D6D), Color(0xFFFF6B8A)]),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text('$badge', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}