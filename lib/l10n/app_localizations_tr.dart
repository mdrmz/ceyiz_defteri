// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Çeyiz Defteri';

  @override
  String get navItems => 'Eşyalar';

  @override
  String get navCategories => 'Kategoriler';

  @override
  String get navBudget => 'Bütçe';

  @override
  String get navSharing => 'Paylaşım';

  @override
  String get itemsEmpty => 'Henüz eşya eklemediniz.';

  @override
  String get categoriesEmpty => 'Henüz kategori yok.';

  @override
  String get budgetEmpty => 'Bütçe özeti burada görünecek.';

  @override
  String get sharingEmpty => 'Eşinizle veya ailenizle ortak kullanım yakında.';

  @override
  String get itemDetailTitle => 'Eşya detayı';
}
