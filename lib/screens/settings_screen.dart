import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/audio_provider.dart';
import '../services/permission_service.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final audioProvider = context.watch<AudioProvider>();
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF243B55), AppColors.background],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.tune, color: AppColors.primary, size: 34),
              SizedBox(height: 14),
              Text(
                'Settings',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 32,
                  height: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Tune playback and local library access',
                style: TextStyle(color: AppColors.mutedText),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          child: Column(
            children: [
              _SettingsSection(
                title: 'Playback',
                children: [
                  _SettingTile(
                    icon: Icons.shuffle,
                    title: 'Shuffle',
                    subtitle: 'Random order for the current queue',
                    trailing: Switch(
                      value: audioProvider.isShuffleEnabled,
                      onChanged: (_) => audioProvider.toggleShuffle(),
                    ),
                  ),
                  _SettingTile(
                    icon: Icons.repeat,
                    title: 'Repeat',
                    subtitle: audioProvider.loopMode.name,
                    trailing: IconButton.filledTonal(
                      tooltip: 'Change repeat mode',
                      icon: const Icon(Icons.repeat),
                      onPressed: audioProvider.toggleRepeat,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.volume_down,
                          color: AppColors.mutedText,
                        ),
                        Expanded(
                          child: Slider(
                            value: audioProvider.volume,
                            min: 0,
                            max: 1,
                            divisions: 10,
                            label: '${(audioProvider.volume * 100).round()}%',
                            onChanged: audioProvider.setVolume,
                          ),
                        ),
                        const Icon(Icons.volume_up, color: AppColors.mutedText),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _SettingsSection(
                title: 'Library',
                children: [
                  _SettingTile(
                    icon: Icons.folder_open,
                    title: 'App permissions',
                    subtitle: 'Manage music folder access',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: PermissionService().openSettings,
                  ),
                  const _SettingTile(
                    icon: Icons.audio_file,
                    title: 'Supported formats',
                    subtitle: 'MP3, M4A, AAC, WAV, FLAC and OGG',
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const _SettingsSection(
                title: 'About',
                children: [
                  _SettingTile(
                    icon: Icons.music_note,
                    title: AppStrings.appName,
                    subtitle: 'Week 5 Lab 6 - Simple Offline Music App',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.text.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minLeadingWidth: 36,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.text.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.text, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.mutedText),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
