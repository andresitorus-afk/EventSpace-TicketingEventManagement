import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_colors.dart';

import 'home_screen.dart';
import 'explore_screen.dart';
import 'my_tickets_screen.dart';
import 'organizer_dashboard_screen.dart';
import 'create_event_screen.dart';
import 'ticket_scanner_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  String _userRole = 'User';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      if (doc.exists) {
        setState(() {
          _userRole = doc.data()?['role'] ?? 'User';
          _isLoading = false;
        });
      }
    } else {
      setState(() => _isLoading = false);
    }
  }

  // Buka CreateEventScreen sebagai halaman baru via push — BUKAN sebagai tab
  Future<void> _openCreateEvent() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreateEventScreen()),
    );

    if (result == true && mounted) {
      // Kembali ke tab Dashboard (index 0) setelah event berhasil dibuat
      setState(() => _currentIndex = 0);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event berhasil dibuat!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isAdmin = _userRole == 'Admin';

    // Untuk admin: tab "Buat Event" (index 1) tidak punya screen sendiri,
    // langsung trigger push saat di-tap
    final List<Widget> screens = isAdmin
        ? [
            const OrganizerDashboardScreen(),
            const SizedBox.shrink(), // placeholder — tidak pernah ditampilkan
            const TicketScannerScreen(),
            const ProfileScreen(),
          ]
        : [
            const HomeScreen(),
            const ExploreScreen(),
            const MyTicketsScreen(),
            const ProfileScreen(),
          ];

    return Scaffold(
      // Untuk admin, tampilkan body screen yang dipilih.
      // Tap "Buat Event" akan intercept di onTap sebelum mengubah _currentIndex.
      body: isAdmin ? screens[_currentIndex] : screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.gold.withOpacity(0.15), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            // Intercept tap "Buat Event" untuk Admin (index 1)
            if (isAdmin && index == 1) {
              _openCreateEvent();
              return; // jangan ubah _currentIndex
            }
            setState(() => _currentIndex = index);
          },
          backgroundColor: AppColors.surface,
          selectedItemColor: AppColors.gold,
          unselectedItemColor: AppColors.textSecondary,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          elevation: 0,
          items: isAdmin
              ? const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.dashboard_rounded),
                    activeIcon: Icon(Icons.dashboard_rounded, size: 26),
                    label: 'Dashboard',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.add_circle_outline),
                    activeIcon: Icon(Icons.add_circle, size: 26),
                    label: 'Buat Event',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.qr_code_scanner_rounded),
                    activeIcon: Icon(Icons.qr_code_scanner_rounded, size: 26),
                    label: 'Scan',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline_rounded),
                    activeIcon: Icon(Icons.person_rounded, size: 26),
                    label: 'Profil',
                  ),
                ]
              : const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_rounded),
                    activeIcon: Icon(Icons.home_rounded, size: 26),
                    label: 'Beranda',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.explore_outlined),
                    activeIcon: Icon(Icons.explore_rounded, size: 26),
                    label: 'Jelajahi',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.confirmation_number_outlined),
                    activeIcon:
                        Icon(Icons.confirmation_number_rounded, size: 26),
                    label: 'Tiket Saya',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline_rounded),
                    activeIcon: Icon(Icons.person_rounded, size: 26),
                    label: 'Profil',
                  ),
                ],
        ),
      ),
    );
  }
}
