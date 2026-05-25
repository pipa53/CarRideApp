import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/ride_provider.dart';
import '../l10n/app_localizations.dart';

/// @file settings_screen.dart
/// @author Тимофей Бельский
/// @version 1.0
/// @brief Экран пользовательских настроек приложения.

/// @class SettingsScreen
/// @brief Виджет настроек профиля и интерфейса.
/// 
/// Позволяет изменять язык (L10n), тему (ThemeMode) и управлять локальным кешем данных.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Получение текущих настроек темы, языка и локализации.
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          // Секция выбора языка приложения.
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            trailing: DropdownButton<String>(
              value: locale.languageCode,
              onChanged: (code) {
                if (code != null) {
                  // Обновление локали через Riverpod.
                  ref.read(localeProvider.notifier).setLocale(Locale(code));
                }
              },
              items: const [
                DropdownMenuItem(value: 'ru', child: Text('Русский')),
                DropdownMenuItem(value: 'en', child: Text('English')),
                DropdownMenuItem(value: 'be', child: Text('Беларуская')),
              ],
            ),
          ),
          const Divider(),
          // Секция выбора цветовой темы (Светлая/Темная/Системная).
          ListTile(
            leading: const Icon(Icons.palette),
            title: Text(l10n.theme),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              onChanged: (mode) {
                if (mode != null) {
                  // Обновление темы оформления.
                  ref.read(themeProvider.notifier).setTheme(mode);
                }
              },
              items: [
                DropdownMenuItem(value: ThemeMode.system, child: Text(l10n.themeSystem)),
                DropdownMenuItem(value: ThemeMode.light, child: Text(l10n.themeLight)),
                DropdownMenuItem(value: ThemeMode.dark, child: Text(l10n.themeDark)),
              ],
            ),
          ),
          const Divider(),
          // Информационный блок о текущей версии ПО.
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.version),
          ),
          const Divider(),
          // Функция полной очистки локального кеша (Hive).
          ListTile(
            leading: const Icon(Icons.cleaning_services, color: Colors.orange),
            title: Text(l10n.clearCache, style: const TextStyle(color: Colors.orange)),
            onTap: () async {
              await ref.read(storageServiceProvider).clearCache();
              await ref.read(rideProvider.notifier).loadRides();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.refresh)));
              }
            },
          ),
          // Кнопка принудительного выхода из учетной записи.
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(l10n.logout, style: const TextStyle(color: Colors.red)),
            onTap: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}
