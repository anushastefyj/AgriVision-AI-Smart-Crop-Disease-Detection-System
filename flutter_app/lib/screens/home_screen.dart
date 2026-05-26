import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/diagnosis_provider.dart';
import '../utils/constants.dart';
import '../models/crop.dart';
import '../widgets/crop_card.dart';
import 'camera_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeDashboard(),
    const HistoryScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        backgroundColor: Colors.white,
        indicatorColor: AppConstants.lightGreen.withOpacity(0.2),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home, color: AppConstants.primaryGreen),
            label: lang.str('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history, color: AppConstants.primaryGreen),
            label: lang.str('nav_history'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings, color: AppConstants.primaryGreen),
            label: lang.str('nav_settings'),
          ),
        ],
      ),
    );
  }
}

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final diag = context.watch<DiagnosisProvider>();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(AppConstants.paddingLG),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.str('app_name'),
                      style: const TextStyle(
                        fontSize: AppConstants.fontXL,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      lang.str('app_tagline'),
                      style: const TextStyle(
                        fontSize: AppConstants.fontMD,
                        color: AppConstants.textGrey,
                      ),
                    ),
                  ],
                ),
                // Language Toggle
                IconButton(
                  icon: const Icon(Icons.translate, color: AppConstants.primaryGreen),
                  onPressed: () => context.read<LanguageProvider>().toggleLanguage(),
                  tooltip: 'Toggle Language',
                ),
              ],
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CameraScreen(source: 'camera'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    label: Text(
                      lang.str('take_photo'),
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryGreen,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CameraScreen(source: 'gallery'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.photo_library, color: AppConstants.primaryGreen),
                    label: Text(
                      lang.str('upload_gallery'),
                      style: const TextStyle(color: AppConstants.primaryGreen, fontSize: 16),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: AppConstants.primaryGreen, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),

          // Supported Crops Grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG),
            child: Text(
              lang.str('select_crop'),
              style: const TextStyle(
                fontSize: AppConstants.fontLG,
                fontWeight: FontWeight.bold,
                color: AppConstants.textDark,
              ),
            ),
          ),
          const SizedBox(height: 12),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemCount: Crop.all.length,
                itemBuilder: (context, index) {
                  return CropCard(
                    crop: Crop.all[index],
                    onTap: () {}, // Decorative for now on home screen
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
