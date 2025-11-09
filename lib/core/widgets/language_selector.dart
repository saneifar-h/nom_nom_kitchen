import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../utils/utils.dart';

class LanguageSelector extends StatelessWidget {
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChanged;
  final bool showLabel;

  const LanguageSelector({
    super.key,
    required this.currentLocale,
    required this.onLocaleChanged,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel) ...[
          Text(
            'Language / اللغة / زبان',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.divider),
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            color: AppColors.surface,
          ),
          child: DropdownButton<Locale>(
            value: currentLocale,
            onChanged: (Locale? newLocale) {
              if (newLocale != null) {
                onLocaleChanged(newLocale);
              }
            },
            underline: const SizedBox(), // Remove default underline
            isExpanded: true,
            items: AppConstants.supportedLocales.map((Locale locale) {
              return DropdownMenuItem<Locale>(
                value: locale,
                child: Row(
                  children: [
                    Text(
                      LocaleUtils.getCountryFlag(locale),
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        LocaleUtils.getLanguageName(locale),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class CompactLanguageSelector extends StatelessWidget {
  final Locale currentLocale;
  final ValueChanged<Locale> onLocaleChanged;

  const CompactLanguageSelector({
    super.key,
    required this.currentLocale,
    required this.onLocaleChanged,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Locale>(
      onSelected: onLocaleChanged,
      itemBuilder: (BuildContext context) {
        return AppConstants.supportedLocales.map((Locale locale) {
          return PopupMenuItem<Locale>(
            value: locale,
            child: Row(
              children: [
                Text(
                  LocaleUtils.getCountryFlag(locale),
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(width: 8),
                Text(LocaleUtils.getLanguageName(locale)),
              ],
            ),
          );
        }).toList();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              LocaleUtils.getCountryFlag(currentLocale),
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, size: 16),
          ],
        ),
      ),
    );
  }
}
