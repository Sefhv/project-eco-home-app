import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'products_screen.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const HomeScreen({super.key, required this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _userDisplay = '';
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _loadUserStats();
  }

  Future<void> _loadUserStats() async {
    final user = await AuthService.getUser();
    final stats = await AuthService.getMyStats();
    setState(() {
      _user = user;
      if (stats != null) {
        _userDisplay = stats['display'] ?? user?['name'] ?? '';
      } else {
        _userDisplay = user?['name'] ?? '';
      }
    });
  }

  Future<void> _handleLogout() async {
    await AuthService.logout();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      ProductsScreen(onProductCreated: _loadUserStats),
      const ChatScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_userDisplay.isNotEmpty ? _userDisplay : 'EcoHome Store'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
        ],
      ),
    );
  }
}
