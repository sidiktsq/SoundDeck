import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/audio_provider.dart';
import '../widgets/ambient_background.dart';
import '../widgets/glass_bottom_nav.dart';
import 'home/home_dashboard_screen.dart';
import 'converter/audio_converter_screen.dart';
import 'library/audio_library_screen.dart';
import 'uploads/upload_manager_screen.dart';
import 'profile/profile_settings_screen.dart';

class MainNavigationShell extends ConsumerStatefulWidget {
  final int initialIndex;

  const MainNavigationShell({super.key, this.initialIndex = 0});

  @override
  ConsumerState<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends ConsumerState<MainNavigationShell> {
  late int _currentIndex;

  final List<Widget> _screens = const [
    HomeDashboardScreen(),
    AudioConverterScreen(),
    AudioLibraryScreen(),
    UploadManagerScreen(),
    ProfileSettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioLibraryProvider.notifier).loadInitialData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AmbientBackground(
        child: Stack(
          children: [
            IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
            GlassBottomNav(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() => _currentIndex = index);
              },
            ),
          ],
        ),
      ),
    );
  }
}
