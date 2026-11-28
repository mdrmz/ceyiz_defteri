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
  String get itemsEmpty =>
      'Henüz eşya eklemediniz. + ile ilk eşyanızı ekleyin.';

  @override
  String get categoriesEmpty => 'Henüz kategori yok. + ile kategori ekleyin.';

  @override
  String get budgetEmpty =>
      'Eşya ekledikçe kategori özetleri burada görünecek.';

  @override
  String get sharingEmpty => 'Eşinizle veya ailenizle ortak kullanım yakında.';

  @override
  String get itemDetailTitle => 'Eşya detayı';

  @override
  String get localSpaceName => 'Çeyizim';

  @override
  String get seedCategoryKitchen => 'Mutfak';

  @override
  String get seedCategoryBedroom => 'Yatak Odası';

  @override
  String get seedCategoryBathroom => 'Banyo';

  @override
  String get seedCategoryLivingRoom => 'Salon';

  @override
  String get seedCategoryElectronics => 'Elektronik';

  @override
  String get seedCategoryTextile => 'Tekstil';

  @override
  String get actionSave => 'Kaydet';

  @override
  String get actionCancel => 'Vazgeç';

  @override
  String get actionDelete => 'Sil';

  @override
  String get actionEdit => 'Düzenle';

  @override
  String get loadError => 'Veriler yüklenemedi.';

  @override
  String get categoryAdd => 'Kategori ekle';

  @override
  String get categoryEdit => 'Kategoriyi düzenle';

  @override
  String get categoryNameLabel => 'Kategori adı';

  @override
  String get categoryIconLabel => 'Simge';

  @override
  String categoryItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşya',
      zero: 'Eşya yok',
    );
    return '$_temp0';
  }

  @override
  String get categoryDeleteTitle => 'Kategori silinsin mi?';

  @override
  String categoryDeleteMessage(String name) {
    return '\"$name\" silinecek.';
  }

  @override
  String categoryDeleteWithItemsMessage(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşya',
    );
    return '\"$name\" ve içindeki $_temp0 silinecek.';
  }

  @override
  String get categoryDeleted => 'Kategori silindi.';

  @override
  String get itemAdd => 'Eşya ekle';

  @override
  String get itemEdit => 'Eşyayı düzenle';

  @override
  String get itemNameLabel => 'Eşya adı';

  @override
  String get itemCategoryLabel => 'Kategori';

  @override
  String get itemQuantityLabel => 'Adet';

  @override
  String get itemPlannedPriceLabel => 'Planlanan fiyat (₺)';

  @override
  String get itemPaidPriceLabel => 'Ödenen fiyat (₺)';

  @override
  String get itemNoteLabel => 'Not';

  @override
  String get itemNotFound => 'Bu eşya bulunamadı.';

  @override
  String get itemDeleteTitle => 'Eşya silinsin mi?';

  @override
  String itemDeleteMessage(String name) {
    return '\"$name\" silinecek.';
  }

  @override
  String get itemDeleted => 'Eşya silindi.';

  @override
  String itemQuantityValue(int count) {
    return '$count adet';
  }

  @override
  String get itemNoPrice => 'Fiyat yok';

  @override
  String get itemsNeedCategory =>
      'Eşya eklemek için önce bir kategori oluşturun.';

  @override
  String get filterAll => 'Tümü';

  @override
  String get validationRequired => 'Bu alan zorunlu.';

  @override
  String validationTooLong(int max) {
    return 'En fazla $max karakter olabilir.';
  }

  @override
  String get validationQuantity =>
      'Adet 1 veya daha büyük bir tam sayı olmalı.';

  @override
  String get validationPrice => 'Geçerli bir tutar girin, örneğin 1.250,50.';

  @override
  String get actionConfirm => 'Onayla';

  @override
  String get itemStatusLabel => 'Durum';

  @override
  String get statusPlanned => 'Alınacak';

  @override
  String get statusBought => 'Alındı';

  @override
  String get itemMarkBought => 'Alındı olarak işaretle';

  @override
  String get itemMarkPlanned => 'Alınacaklara geri al';

  @override
  String markBoughtTitle(String name) {
    return '\"$name\" alındı';
  }

  @override
  String get markBoughtHint =>
      'Ödediğiniz tutarı girin. Bilmiyorsanız boş bırakabilirsiniz.';

  @override
  String itemMarkedBought(String name) {
    return '\"$name\" alındı olarak işaretlendi.';
  }

  @override
  String itemMarkedPlanned(String name) {
    return '\"$name\" alınacaklara geri alındı.';
  }

  @override
  String get itemsEmptyForFilter => 'Bu filtreye uyan eşya yok.';

  @override
  String get budgetTotalLabel => 'Toplam bütçe';

  @override
  String get budgetNotSet => 'Bütçe belirlenmedi';

  @override
  String get budgetSet => 'Bütçe belirle';

  @override
  String get budgetEdit => 'Bütçeyi düzenle';

  @override
  String get budgetAmountHint => '0 girerseniz bütçe kaldırılır.';

  @override
  String get budgetSaved => 'Bütçe kaydedildi.';

  @override
  String get budgetSpentLabel => 'Harcanan';

  @override
  String get budgetRemainingLabel => 'Kalan';

  @override
  String get budgetOverLabel => 'Aşılan';

  @override
  String get budgetPlannedLabel => 'Planlanan toplam';

  @override
  String get budgetPlannedRemainingLabel => 'Alınacakların tutarı';

  @override
  String get budgetExpectedLabel => 'Tahmini toplam';

  @override
  String budgetOverWarning(String amount) {
    return 'Bütçeyi $amount aştınız.';
  }

  @override
  String budgetExpectedOverWarning(String amount) {
    return 'Alınacaklarla birlikte bütçe $amount aşılacak.';
  }

  @override
  String get budgetByCategory => 'Kategorilere göre';

  @override
  String budgetBoughtCount(int bought, int total) {
    return '$bought/$total alındı';
  }

  @override
  String budgetCategoryAmounts(String spent, String planned) {
    return 'Ödenen $spent · Planlanan $planned';
  }
}
