import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('tr')];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çeyiz Defteri'**
  String get appTitle;

  /// No description provided for @navItems.
  ///
  /// In tr, this message translates to:
  /// **'Eşyalar'**
  String get navItems;

  /// No description provided for @navCategories.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler'**
  String get navCategories;

  /// No description provided for @navBudget.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe'**
  String get navBudget;

  /// No description provided for @navSharing.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşım'**
  String get navSharing;

  /// No description provided for @itemsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz eşya eklemediniz. + ile ilk eşyanızı ekleyin.'**
  String get itemsEmpty;

  /// No description provided for @categoriesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kategori yok. + ile kategori ekleyin.'**
  String get categoriesEmpty;

  /// No description provided for @budgetEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Eşya ekledikçe kategori özetleri burada görünecek.'**
  String get budgetEmpty;

  /// No description provided for @sharingEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Eşinizle veya ailenizle ortak kullanım yakında.'**
  String get sharingEmpty;

  /// No description provided for @itemDetailTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eşya detayı'**
  String get itemDetailTitle;

  /// No description provided for @localSpaceName.
  ///
  /// In tr, this message translates to:
  /// **'Çeyizim'**
  String get localSpaceName;

  /// No description provided for @seedCategoryKitchen.
  ///
  /// In tr, this message translates to:
  /// **'Mutfak'**
  String get seedCategoryKitchen;

  /// No description provided for @seedCategoryBedroom.
  ///
  /// In tr, this message translates to:
  /// **'Yatak Odası'**
  String get seedCategoryBedroom;

  /// No description provided for @seedCategoryBathroom.
  ///
  /// In tr, this message translates to:
  /// **'Banyo'**
  String get seedCategoryBathroom;

  /// No description provided for @seedCategoryLivingRoom.
  ///
  /// In tr, this message translates to:
  /// **'Salon'**
  String get seedCategoryLivingRoom;

  /// No description provided for @seedCategoryElectronics.
  ///
  /// In tr, this message translates to:
  /// **'Elektronik'**
  String get seedCategoryElectronics;

  /// No description provided for @seedCategoryTextile.
  ///
  /// In tr, this message translates to:
  /// **'Tekstil'**
  String get seedCategoryTextile;

  /// No description provided for @actionSave.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get actionEdit;

  /// No description provided for @loadError.
  ///
  /// In tr, this message translates to:
  /// **'Veriler yüklenemedi.'**
  String get loadError;

  /// No description provided for @categoryAdd.
  ///
  /// In tr, this message translates to:
  /// **'Kategori ekle'**
  String get categoryAdd;

  /// No description provided for @categoryEdit.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriyi düzenle'**
  String get categoryEdit;

  /// No description provided for @categoryNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kategori adı'**
  String get categoryNameLabel;

  /// No description provided for @categoryIconLabel.
  ///
  /// In tr, this message translates to:
  /// **'Simge'**
  String get categoryIconLabel;

  /// No description provided for @categoryItemCount.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Eşya yok} other{{count} eşya}}'**
  String categoryItemCount(int count);

  /// No description provided for @categoryDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kategori silinsin mi?'**
  String get categoryDeleteTitle;

  /// No description provided for @categoryDeleteMessage.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" silinecek.'**
  String categoryDeleteMessage(String name);

  /// No description provided for @categoryDeleteWithItemsMessage.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" ve içindeki {count, plural, other{{count} eşya}} silinecek.'**
  String categoryDeleteWithItemsMessage(String name, int count);

  /// No description provided for @categoryDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Kategori silindi.'**
  String get categoryDeleted;

  /// No description provided for @itemAdd.
  ///
  /// In tr, this message translates to:
  /// **'Eşya ekle'**
  String get itemAdd;

  /// No description provided for @itemEdit.
  ///
  /// In tr, this message translates to:
  /// **'Eşyayı düzenle'**
  String get itemEdit;

  /// No description provided for @itemNameLabel.
  ///
  /// In tr, this message translates to:
  /// **'Eşya adı'**
  String get itemNameLabel;

  /// No description provided for @itemCategoryLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get itemCategoryLabel;

  /// No description provided for @itemQuantityLabel.
  ///
  /// In tr, this message translates to:
  /// **'Adet'**
  String get itemQuantityLabel;

  /// No description provided for @itemPlannedPriceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan fiyat (₺)'**
  String get itemPlannedPriceLabel;

  /// No description provided for @itemPaidPriceLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ödenen fiyat (₺)'**
  String get itemPaidPriceLabel;

  /// No description provided for @itemNoteLabel.
  ///
  /// In tr, this message translates to:
  /// **'Not'**
  String get itemNoteLabel;

  /// No description provided for @itemNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Bu eşya bulunamadı.'**
  String get itemNotFound;

  /// No description provided for @itemDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eşya silinsin mi?'**
  String get itemDeleteTitle;

  /// No description provided for @itemDeleteMessage.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" silinecek.'**
  String itemDeleteMessage(String name);

  /// No description provided for @itemDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Eşya silindi.'**
  String get itemDeleted;

  /// No description provided for @itemQuantityValue.
  ///
  /// In tr, this message translates to:
  /// **'{count} adet'**
  String itemQuantityValue(int count);

  /// No description provided for @itemNoPrice.
  ///
  /// In tr, this message translates to:
  /// **'Fiyat yok'**
  String get itemNoPrice;

  /// No description provided for @itemsNeedCategory.
  ///
  /// In tr, this message translates to:
  /// **'Eşya eklemek için önce bir kategori oluşturun.'**
  String get itemsNeedCategory;

  /// No description provided for @filterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get filterAll;

  /// No description provided for @validationRequired.
  ///
  /// In tr, this message translates to:
  /// **'Bu alan zorunlu.'**
  String get validationRequired;

  /// No description provided for @validationTooLong.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {max} karakter olabilir.'**
  String validationTooLong(int max);

  /// No description provided for @validationQuantity.
  ///
  /// In tr, this message translates to:
  /// **'Adet 1 veya daha büyük bir tam sayı olmalı.'**
  String get validationQuantity;

  /// No description provided for @validationPrice.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir tutar girin, örneğin 1.250,50.'**
  String get validationPrice;

  /// No description provided for @actionConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get actionConfirm;

  /// No description provided for @itemStatusLabel.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get itemStatusLabel;

  /// No description provided for @statusPlanned.
  ///
  /// In tr, this message translates to:
  /// **'Alınacak'**
  String get statusPlanned;

  /// No description provided for @statusBought.
  ///
  /// In tr, this message translates to:
  /// **'Alındı'**
  String get statusBought;

  /// No description provided for @itemMarkBought.
  ///
  /// In tr, this message translates to:
  /// **'Alındı olarak işaretle'**
  String get itemMarkBought;

  /// No description provided for @itemMarkPlanned.
  ///
  /// In tr, this message translates to:
  /// **'Alınacaklara geri al'**
  String get itemMarkPlanned;

  /// No description provided for @markBoughtTitle.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" alındı'**
  String markBoughtTitle(String name);

  /// No description provided for @markBoughtHint.
  ///
  /// In tr, this message translates to:
  /// **'Ödediğiniz tutarı girin. Bilmiyorsanız boş bırakabilirsiniz.'**
  String get markBoughtHint;

  /// No description provided for @itemMarkedBought.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" alındı olarak işaretlendi.'**
  String itemMarkedBought(String name);

  /// No description provided for @itemMarkedPlanned.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" alınacaklara geri alındı.'**
  String itemMarkedPlanned(String name);

  /// No description provided for @itemsEmptyForFilter.
  ///
  /// In tr, this message translates to:
  /// **'Bu filtreye uyan eşya yok.'**
  String get itemsEmptyForFilter;

  /// No description provided for @budgetTotalLabel.
  ///
  /// In tr, this message translates to:
  /// **'Toplam bütçe'**
  String get budgetTotalLabel;

  /// No description provided for @budgetNotSet.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe belirlenmedi'**
  String get budgetNotSet;

  /// No description provided for @budgetSet.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe belirle'**
  String get budgetSet;

  /// No description provided for @budgetEdit.
  ///
  /// In tr, this message translates to:
  /// **'Bütçeyi düzenle'**
  String get budgetEdit;

  /// No description provided for @budgetAmountHint.
  ///
  /// In tr, this message translates to:
  /// **'0 girerseniz bütçe kaldırılır.'**
  String get budgetAmountHint;

  /// No description provided for @budgetSaved.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe kaydedildi.'**
  String get budgetSaved;

  /// No description provided for @budgetSpentLabel.
  ///
  /// In tr, this message translates to:
  /// **'Harcanan'**
  String get budgetSpentLabel;

  /// No description provided for @budgetRemainingLabel.
  ///
  /// In tr, this message translates to:
  /// **'Kalan'**
  String get budgetRemainingLabel;

  /// No description provided for @budgetOverLabel.
  ///
  /// In tr, this message translates to:
  /// **'Aşılan'**
  String get budgetOverLabel;

  /// No description provided for @budgetPlannedLabel.
  ///
  /// In tr, this message translates to:
  /// **'Planlanan toplam'**
  String get budgetPlannedLabel;

  /// No description provided for @budgetPlannedRemainingLabel.
  ///
  /// In tr, this message translates to:
  /// **'Alınacakların tutarı'**
  String get budgetPlannedRemainingLabel;

  /// No description provided for @budgetExpectedLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini toplam'**
  String get budgetExpectedLabel;

  /// No description provided for @budgetOverWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bütçeyi {amount} aştınız.'**
  String budgetOverWarning(String amount);

  /// No description provided for @budgetExpectedOverWarning.
  ///
  /// In tr, this message translates to:
  /// **'Alınacaklarla birlikte bütçe {amount} aşılacak.'**
  String budgetExpectedOverWarning(String amount);

  /// No description provided for @budgetByCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategorilere göre'**
  String get budgetByCategory;

  /// No description provided for @budgetBoughtCount.
  ///
  /// In tr, this message translates to:
  /// **'{bought}/{total} alındı'**
  String budgetBoughtCount(int bought, int total);

  /// No description provided for @budgetCategoryAmounts.
  ///
  /// In tr, this message translates to:
  /// **'Ödenen {spent} · Planlanan {planned}'**
  String budgetCategoryAmounts(String spent, String planned);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
