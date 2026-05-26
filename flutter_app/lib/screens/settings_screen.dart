import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppConstants.backgroundLight,
      appBar: AppBar(
        title: Text(lang.str('settings_title')),
        backgroundColor: Colors.white,
        foregroundColor: AppConstants.textDark,
        elevation: 0,
      ),
      body: ListView(
        children: [
          // User Profile Section
          if (auth.user != null)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(AppConstants.paddingLG),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppConstants.primaryGreen.withOpacity(0.1),
                    child: const Icon(Icons.person, size: 36, color: AppConstants.primaryGreen),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.user!.isAnonymous ? 'Guest User' : (auth.profile?.phoneNumber ?? 'User'),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Farmer Profile',
                          style: TextStyle(color: AppConstants.textGrey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: AppConstants.severityHigh),
                    onPressed: () => auth.signOut(),
                    tooltip: 'Logout',
                  )
                ],
              ),
            ),
          
          const SizedBox(height: 16),

          // Language Setting
          _buildSectionHeader('Preferences'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.translate, color: AppConstants.primaryGreen),
                  title: Text(lang.str('language_setting')),
                  trailing: SegmentedButton<AppLanguage>(
                    segments: const [
                      ButtonSegment(value: AppLanguage.telugu, label: Text('తెలుగు')),
                      ButtonSegment(value: AppLanguage.english, label: Text('Eng')),
                    ],
                    selected: {lang.currentLanguage},
                    onSelectionChanged: (set) => lang.setLanguage(set.first),
                    style: SegmentedButton.styleFrom(
                      selectedForegroundColor: Colors.white,
                      selectedBackgroundColor: AppConstants.primaryGreen,
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.record_voice_over, color: AppConstants.primaryGreen),
                  title: Text(lang.str('voice_speed')),
                  trailing: DropdownButton<double>(
                    value: lang.ttsSpeed,
                    underline: const SizedBox(),
                    items: [
                      DropdownMenuItem(value: 0.3, child: Text(lang.str('voice_speed_slow'))),
                      DropdownMenuItem(value: 0.5, child: Text(lang.str('voice_speed_normal'))),
                      DropdownMenuItem(value: 0.8, child: Text(lang.str('voice_speed_fast'))),
                    ],
                    onChanged: (v) => v != null ? lang.setTtsSpeed(v) : null,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
          _buildSectionHeader('Information'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(lang.str('about_app')),
                  subtitle: Text(lang.str('about_desc')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: Text(lang.str('version')),
                  trailing: const Text('1.0.0'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingLG, vertical: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppConstants.textGrey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
