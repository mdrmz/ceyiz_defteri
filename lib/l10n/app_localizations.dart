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
  /// **'Paylaşım bu sürümde henüz açık değil.'**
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

  /// No description provided for @starterItemCookwareSet.
  ///
  /// In tr, this message translates to:
  /// **'Tencere seti'**
  String get starterItemCookwareSet;

  /// No description provided for @starterItemPanSet.
  ///
  /// In tr, this message translates to:
  /// **'Tava seti'**
  String get starterItemPanSet;

  /// No description provided for @starterItemPressureCooker.
  ///
  /// In tr, this message translates to:
  /// **'Düdüklü tencere'**
  String get starterItemPressureCooker;

  /// No description provided for @starterItemCutlerySet.
  ///
  /// In tr, this message translates to:
  /// **'Çatal bıçak kaşık takımı'**
  String get starterItemCutlerySet;

  /// No description provided for @starterItemDinnerSet.
  ///
  /// In tr, this message translates to:
  /// **'Yemek takımı'**
  String get starterItemDinnerSet;

  /// No description provided for @starterItemBreakfastSet.
  ///
  /// In tr, this message translates to:
  /// **'Kahvaltı takımı'**
  String get starterItemBreakfastSet;

  /// No description provided for @starterItemTeaSet.
  ///
  /// In tr, this message translates to:
  /// **'Çay takımı'**
  String get starterItemTeaSet;

  /// No description provided for @starterItemCoffeeCupSet.
  ///
  /// In tr, this message translates to:
  /// **'Türk kahvesi fincan takımı'**
  String get starterItemCoffeeCupSet;

  /// No description provided for @starterItemGlassSet.
  ///
  /// In tr, this message translates to:
  /// **'Su bardağı takımı'**
  String get starterItemGlassSet;

  /// No description provided for @starterItemTeapot.
  ///
  /// In tr, this message translates to:
  /// **'Çaydanlık'**
  String get starterItemTeapot;

  /// No description provided for @starterItemStorageContainers.
  ///
  /// In tr, this message translates to:
  /// **'Saklama kabı seti'**
  String get starterItemStorageContainers;

  /// No description provided for @starterItemBakingDishSet.
  ///
  /// In tr, this message translates to:
  /// **'Fırın kabı seti'**
  String get starterItemBakingDishSet;

  /// No description provided for @starterItemKnifeSet.
  ///
  /// In tr, this message translates to:
  /// **'Bıçak seti'**
  String get starterItemKnifeSet;

  /// No description provided for @starterItemCuttingBoard.
  ///
  /// In tr, this message translates to:
  /// **'Kesme tahtası'**
  String get starterItemCuttingBoard;

  /// No description provided for @starterItemSpiceRack.
  ///
  /// In tr, this message translates to:
  /// **'Baharatlık seti'**
  String get starterItemSpiceRack;

  /// No description provided for @starterItemMattress.
  ///
  /// In tr, this message translates to:
  /// **'Yatak'**
  String get starterItemMattress;

  /// No description provided for @starterItemBedBase.
  ///
  /// In tr, this message translates to:
  /// **'Baza ve başlık'**
  String get starterItemBedBase;

  /// No description provided for @starterItemWardrobe.
  ///
  /// In tr, this message translates to:
  /// **'Gardırop'**
  String get starterItemWardrobe;

  /// No description provided for @starterItemDresser.
  ///
  /// In tr, this message translates to:
  /// **'Şifonyer'**
  String get starterItemDresser;

  /// No description provided for @starterItemDuvetCoverSet.
  ///
  /// In tr, this message translates to:
  /// **'Nevresim takımı'**
  String get starterItemDuvetCoverSet;

  /// No description provided for @starterItemDuvet.
  ///
  /// In tr, this message translates to:
  /// **'Yorgan'**
  String get starterItemDuvet;

  /// No description provided for @starterItemPillow.
  ///
  /// In tr, this message translates to:
  /// **'Yastık'**
  String get starterItemPillow;

  /// No description provided for @starterItemBlanket.
  ///
  /// In tr, this message translates to:
  /// **'Battaniye'**
  String get starterItemBlanket;

  /// No description provided for @starterItemCoverlet.
  ///
  /// In tr, this message translates to:
  /// **'Pike'**
  String get starterItemCoverlet;

  /// No description provided for @starterItemBedspread.
  ///
  /// In tr, this message translates to:
  /// **'Yatak örtüsü'**
  String get starterItemBedspread;

  /// No description provided for @starterItemMattressProtector.
  ///
  /// In tr, this message translates to:
  /// **'Alez'**
  String get starterItemMattressProtector;

  /// No description provided for @starterItemBedsideLamp.
  ///
  /// In tr, this message translates to:
  /// **'Gece lambası'**
  String get starterItemBedsideLamp;

  /// No description provided for @starterItemBathrobeSet.
  ///
  /// In tr, this message translates to:
  /// **'Bornoz seti'**
  String get starterItemBathrobeSet;

  /// No description provided for @starterItemTowelSet.
  ///
  /// In tr, this message translates to:
  /// **'Havlu seti'**
  String get starterItemTowelSet;

  /// No description provided for @starterItemBathMatSet.
  ///
  /// In tr, this message translates to:
  /// **'Banyo paspası seti'**
  String get starterItemBathMatSet;

  /// No description provided for @starterItemBathAccessorySet.
  ///
  /// In tr, this message translates to:
  /// **'Banyo aksesuar seti'**
  String get starterItemBathAccessorySet;

  /// No description provided for @starterItemLaundryBasket.
  ///
  /// In tr, this message translates to:
  /// **'Kirli sepeti'**
  String get starterItemLaundryBasket;

  /// No description provided for @starterItemBathCabinet.
  ///
  /// In tr, this message translates to:
  /// **'Banyo dolabı'**
  String get starterItemBathCabinet;

  /// No description provided for @starterItemShowerCurtain.
  ///
  /// In tr, this message translates to:
  /// **'Duş perdesi'**
  String get starterItemShowerCurtain;

  /// No description provided for @starterItemScale.
  ///
  /// In tr, this message translates to:
  /// **'Tartı'**
  String get starterItemScale;

  /// No description provided for @starterItemSofaSet.
  ///
  /// In tr, this message translates to:
  /// **'Koltuk takımı'**
  String get starterItemSofaSet;

  /// No description provided for @starterItemDiningTable.
  ///
  /// In tr, this message translates to:
  /// **'Yemek masası ve sandalyeler'**
  String get starterItemDiningTable;

  /// No description provided for @starterItemCoffeeTableSet.
  ///
  /// In tr, this message translates to:
  /// **'Sehpa takımı'**
  String get starterItemCoffeeTableSet;

  /// No description provided for @starterItemTvUnit.
  ///
  /// In tr, this message translates to:
  /// **'TV ünitesi'**
  String get starterItemTvUnit;

  /// No description provided for @starterItemRug.
  ///
  /// In tr, this message translates to:
  /// **'Halı'**
  String get starterItemRug;

  /// No description provided for @starterItemChandelier.
  ///
  /// In tr, this message translates to:
  /// **'Avize'**
  String get starterItemChandelier;

  /// No description provided for @starterItemCurtain.
  ///
  /// In tr, this message translates to:
  /// **'Fon perde'**
  String get starterItemCurtain;

  /// No description provided for @starterItemBookcase.
  ///
  /// In tr, this message translates to:
  /// **'Kitaplık'**
  String get starterItemBookcase;

  /// No description provided for @starterItemDecor.
  ///
  /// In tr, this message translates to:
  /// **'Dekoratif obje'**
  String get starterItemDecor;

  /// No description provided for @starterItemFridge.
  ///
  /// In tr, this message translates to:
  /// **'Buzdolabı'**
  String get starterItemFridge;

  /// No description provided for @starterItemWashingMachine.
  ///
  /// In tr, this message translates to:
  /// **'Çamaşır makinesi'**
  String get starterItemWashingMachine;

  /// No description provided for @starterItemDishwasher.
  ///
  /// In tr, this message translates to:
  /// **'Bulaşık makinesi'**
  String get starterItemDishwasher;

  /// No description provided for @starterItemOven.
  ///
  /// In tr, this message translates to:
  /// **'Fırın'**
  String get starterItemOven;

  /// No description provided for @starterItemHob.
  ///
  /// In tr, this message translates to:
  /// **'Ocak'**
  String get starterItemHob;

  /// No description provided for @starterItemTelevision.
  ///
  /// In tr, this message translates to:
  /// **'Televizyon'**
  String get starterItemTelevision;

  /// No description provided for @starterItemVacuumCleaner.
  ///
  /// In tr, this message translates to:
  /// **'Elektrikli süpürge'**
  String get starterItemVacuumCleaner;

  /// No description provided for @starterItemIron.
  ///
  /// In tr, this message translates to:
  /// **'Ütü'**
  String get starterItemIron;

  /// No description provided for @starterItemMicrowave.
  ///
  /// In tr, this message translates to:
  /// **'Mikrodalga fırın'**
  String get starterItemMicrowave;

  /// No description provided for @starterItemTeaMachine.
  ///
  /// In tr, this message translates to:
  /// **'Çay makinesi'**
  String get starterItemTeaMachine;

  /// No description provided for @starterItemCoffeeMachine.
  ///
  /// In tr, this message translates to:
  /// **'Kahve makinesi'**
  String get starterItemCoffeeMachine;

  /// No description provided for @starterItemBlenderSet.
  ///
  /// In tr, this message translates to:
  /// **'Blender seti'**
  String get starterItemBlenderSet;

  /// No description provided for @starterItemToaster.
  ///
  /// In tr, this message translates to:
  /// **'Tost makinesi'**
  String get starterItemToaster;

  /// No description provided for @starterItemKettle.
  ///
  /// In tr, this message translates to:
  /// **'Su ısıtıcısı'**
  String get starterItemKettle;

  /// No description provided for @starterItemHairDryer.
  ///
  /// In tr, this message translates to:
  /// **'Saç kurutma makinesi'**
  String get starterItemHairDryer;

  /// No description provided for @starterItemTablecloth.
  ///
  /// In tr, this message translates to:
  /// **'Masa örtüsü'**
  String get starterItemTablecloth;

  /// No description provided for @starterItemKitchenTowelSet.
  ///
  /// In tr, this message translates to:
  /// **'Mutfak havlusu seti'**
  String get starterItemKitchenTowelSet;

  /// No description provided for @starterItemCushion.
  ///
  /// In tr, this message translates to:
  /// **'Kırlent'**
  String get starterItemCushion;

  /// No description provided for @starterItemSofaCover.
  ///
  /// In tr, this message translates to:
  /// **'Koltuk örtüsü'**
  String get starterItemSofaCover;

  /// No description provided for @starterItemLaceSet.
  ///
  /// In tr, this message translates to:
  /// **'Dantel takımı'**
  String get starterItemLaceSet;

  /// No description provided for @starterItemPrayerRug.
  ///
  /// In tr, this message translates to:
  /// **'Seccade'**
  String get starterItemPrayerRug;

  /// No description provided for @starterItemDoorMat.
  ///
  /// In tr, this message translates to:
  /// **'Kapı paspası'**
  String get starterItemDoorMat;

  /// No description provided for @starterItemSheerCurtain.
  ///
  /// In tr, this message translates to:
  /// **'Tül perde'**
  String get starterItemSheerCurtain;

  /// No description provided for @starterListTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hazır çeyiz listesi'**
  String get starterListTitle;

  /// No description provided for @starterListOpen.
  ///
  /// In tr, this message translates to:
  /// **'Hazır listeden ekle'**
  String get starterListOpen;

  /// No description provided for @starterListSelectAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü seç'**
  String get starterListSelectAll;

  /// No description provided for @starterListClearAll.
  ///
  /// In tr, this message translates to:
  /// **'Seçimi kaldır'**
  String get starterListClearAll;

  /// No description provided for @starterListAlreadyAdded.
  ///
  /// In tr, this message translates to:
  /// **'Listende var'**
  String get starterListAlreadyAdded;

  /// No description provided for @starterListAddSelected.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Eşya seçin} other{{count} eşyayı ekle}}'**
  String starterListAddSelected(int count);

  /// No description provided for @starterListAdded.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, other{{count} eşya eklendi.}}'**
  String starterListAdded(int count);

  /// No description provided for @starterListAllAdded.
  ///
  /// In tr, this message translates to:
  /// **'Hazır listedeki tüm eşyalar zaten listende.'**
  String get starterListAllAdded;

  /// No description provided for @priceSearchButton.
  ///
  /// In tr, this message translates to:
  /// **'En ucuzunu bul'**
  String get priceSearchButton;

  /// No description provided for @priceSearchTitle.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" için fiyat karşılaştır'**
  String priceSearchTitle(String name);

  /// No description provided for @priceSearchHint.
  ///
  /// In tr, this message translates to:
  /// **'Seçtiğiniz sitede arama tarayıcıda açılır.'**
  String get priceSearchHint;

  /// No description provided for @priceSearchFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı açılamadı.'**
  String get priceSearchFailed;

  /// No description provided for @siteAkakce.
  ///
  /// In tr, this message translates to:
  /// **'Akakçe'**
  String get siteAkakce;

  /// No description provided for @siteCimri.
  ///
  /// In tr, this message translates to:
  /// **'Cimri'**
  String get siteCimri;

  /// No description provided for @siteTrendyol.
  ///
  /// In tr, this message translates to:
  /// **'Trendyol'**
  String get siteTrendyol;

  /// No description provided for @siteHepsiburada.
  ///
  /// In tr, this message translates to:
  /// **'Hepsiburada'**
  String get siteHepsiburada;

  /// No description provided for @itemPhotosTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar'**
  String get itemPhotosTitle;

  /// No description provided for @photosEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz fotoğraf yok.'**
  String get photosEmpty;

  /// No description provided for @photoAdd.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get photoAdd;

  /// No description provided for @photoFromCamera.
  ///
  /// In tr, this message translates to:
  /// **'Kamerayla çek'**
  String get photoFromCamera;

  /// No description provided for @photoFromGallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden seç'**
  String get photoFromGallery;

  /// No description provided for @photoOpen.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı aç'**
  String get photoOpen;

  /// No description provided for @photoAddFailed.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf eklenemedi.'**
  String get photoAddFailed;

  /// No description provided for @photoLimitReached.
  ///
  /// In tr, this message translates to:
  /// **'Bir eşyaya en fazla {max} fotoğraf eklenebilir.'**
  String photoLimitReached(int max);

  /// No description provided for @photoViewerTitle.
  ///
  /// In tr, this message translates to:
  /// **'{index} / {count}'**
  String photoViewerTitle(int index, int count);

  /// No description provided for @photoDeleteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf silinsin mi?'**
  String get photoDeleteTitle;

  /// No description provided for @photoDeleteMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bu fotoğraf eşyadan kaldırılacak.'**
  String get photoDeleteMessage;

  /// No description provided for @photoDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf silindi.'**
  String get photoDeleted;

  /// No description provided for @itemsHeaderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sandığım'**
  String get itemsHeaderTitle;

  /// No description provided for @itemsHeaderFilled.
  ///
  /// In tr, this message translates to:
  /// **'%{percent} dolu'**
  String itemsHeaderFilled(int percent);

  /// No description provided for @itemsHeaderProgress.
  ///
  /// In tr, this message translates to:
  /// **'{bought} / {total} eşya alındı'**
  String itemsHeaderProgress(int bought, int total);

  /// No description provided for @itemsHeaderSpent.
  ///
  /// In tr, this message translates to:
  /// **'{amount} harcandı'**
  String itemsHeaderSpent(String amount);

  /// No description provided for @itemsEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sandığın seni bekliyor'**
  String get itemsEmptyTitle;

  /// No description provided for @itemsNoCategoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir kategori aç'**
  String get itemsNoCategoryTitle;

  /// No description provided for @categoriesHeaderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Odalar ve'**
  String get categoriesHeaderTitle;

  /// No description provided for @categoriesHeaderAccent.
  ///
  /// In tr, this message translates to:
  /// **'kategoriler'**
  String get categoriesHeaderAccent;

  /// No description provided for @categoriesHeaderSummary.
  ///
  /// In tr, this message translates to:
  /// **'{categories, plural, =0{Henüz kategori yok} other{{categories} kategori}} · {items, plural, =0{eşya yok} other{{items} eşya}}'**
  String categoriesHeaderSummary(int categories, int items);

  /// No description provided for @budgetHeaderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çeyiz'**
  String get budgetHeaderTitle;

  /// No description provided for @budgetHeaderAccent.
  ///
  /// In tr, this message translates to:
  /// **'bütçesi'**
  String get budgetHeaderAccent;

  /// No description provided for @budgetUsedPercent.
  ///
  /// In tr, this message translates to:
  /// **'Bütçenin %{percent} kadarı kullanıldı'**
  String budgetUsedPercent(int percent);

  /// No description provided for @budgetDetailsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesap dökümü'**
  String get budgetDetailsTitle;

  /// No description provided for @sharingHeaderTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte'**
  String get sharingHeaderTitle;

  /// No description provided for @sharingHeaderAccent.
  ///
  /// In tr, this message translates to:
  /// **'hazırlayın'**
  String get sharingHeaderAccent;

  /// No description provided for @sharingEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ortak sandık hazırlanıyor'**
  String get sharingEmptyTitle;

  /// No description provided for @itemsFilterEmptyTitle.
  ///
  /// In tr, this message translates to:
  /// **'Burada eşya yok'**
  String get itemsFilterEmptyTitle;

  /// No description provided for @sharingYou.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get sharingYou;

  /// No description provided for @sharingPartner.
  ///
  /// In tr, this message translates to:
  /// **'Eşin'**
  String get sharingPartner;

  /// No description provided for @sharingFeaturesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte neler yapabilirsiniz'**
  String get sharingFeaturesTitle;

  /// No description provided for @sharingFeatureInvite.
  ///
  /// In tr, this message translates to:
  /// **'Davet koduyla aynı sandığa katılın'**
  String get sharingFeatureInvite;

  /// No description provided for @sharingFeatureSync.
  ///
  /// In tr, this message translates to:
  /// **'Eşyaları ve fiyatları birlikte güncelleyin'**
  String get sharingFeatureSync;

  /// No description provided for @sharingFeatureSeen.
  ///
  /// In tr, this message translates to:
  /// **'Kimin neyi aldığını anında görün'**
  String get sharingFeatureSeen;

  /// No description provided for @sharingSignInTitle.
  ///
  /// In tr, this message translates to:
  /// **'Aynı listede buluşun'**
  String get sharingSignInTitle;

  /// No description provided for @sharingSignInMessage.
  ///
  /// In tr, this message translates to:
  /// **'Eşin veya ailenle aynı çeyiz listesinde çalışmak için Google hesabınla giriş yap.'**
  String get sharingSignInMessage;

  /// No description provided for @sharingSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Google ile giriş yap'**
  String get sharingSignIn;

  /// No description provided for @sharingSoloTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sandığını paylaş'**
  String get sharingSoloTitle;

  /// No description provided for @sharingSoloMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bir davet kodu oluştur ve eşine gönder. O da kodu yazınca aynı listeyi görürsünüz.'**
  String get sharingSoloMessage;

  /// No description provided for @sharingSharedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sandığınız ortak'**
  String get sharingSharedTitle;

  /// No description provided for @sharingSharedMessage.
  ///
  /// In tr, this message translates to:
  /// **'Biriniz bir eşya eklediğinde veya aldığında diğerinin telefonunda da görünür.'**
  String get sharingSharedMessage;

  /// No description provided for @sharingCreateInvite.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodu oluştur'**
  String get sharingCreateInvite;

  /// No description provided for @sharingNewInvite.
  ///
  /// In tr, this message translates to:
  /// **'Yeni davet kodu'**
  String get sharingNewInvite;

  /// No description provided for @sharingJoin.
  ///
  /// In tr, this message translates to:
  /// **'Davet koduyla katıl'**
  String get sharingJoin;

  /// No description provided for @sharingInviteTitle.
  ///
  /// In tr, this message translates to:
  /// **'Davet kodun'**
  String get sharingInviteTitle;

  /// No description provided for @sharingInviteExpires.
  ///
  /// In tr, this message translates to:
  /// **'{date} tarihine kadar geçerli'**
  String sharingInviteExpires(DateTime date);

  /// No description provided for @sharingCopy.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get sharingCopy;

  /// No description provided for @sharingCopied.
  ///
  /// In tr, this message translates to:
  /// **'Kod kopyalandı'**
  String get sharingCopied;

  /// No description provided for @sharingSendWhatsApp.
  ///
  /// In tr, this message translates to:
  /// **'WhatsApp ile gönder'**
  String get sharingSendWhatsApp;

  /// No description provided for @sharingInviteMessage.
  ///
  /// In tr, this message translates to:
  /// **'Çeyiz Defteri\'nde ortak listemize katıl. Uygulamada Paylaşım > Davet koduyla katıl\'a dokunup şu kodu yaz: {code}'**
  String sharingInviteMessage(String code);

  /// No description provided for @sharingJoinTitle.
  ///
  /// In tr, this message translates to:
  /// **'Davet koduyla katıl'**
  String get sharingJoinTitle;

  /// No description provided for @sharingJoinHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn. KX7-29P'**
  String get sharingJoinHint;

  /// No description provided for @sharingJoinNote.
  ///
  /// In tr, this message translates to:
  /// **'Ortak listeye geçeceksin. Kendi listen silinmez; ayrılırsan ona dönersin.'**
  String get sharingJoinNote;

  /// No description provided for @sharingJoinAction.
  ///
  /// In tr, this message translates to:
  /// **'Katıl'**
  String get sharingJoinAction;

  /// No description provided for @sharingJoined.
  ///
  /// In tr, this message translates to:
  /// **'Ortak listeye katıldın'**
  String get sharingJoined;

  /// No description provided for @sharingMembersTitle.
  ///
  /// In tr, this message translates to:
  /// **'Sandıktakiler'**
  String get sharingMembersTitle;

  /// No description provided for @sharingOwner.
  ///
  /// In tr, this message translates to:
  /// **'Sandığın sahibi'**
  String get sharingOwner;

  /// No description provided for @sharingMember.
  ///
  /// In tr, this message translates to:
  /// **'Üye'**
  String get sharingMember;

  /// No description provided for @sharingYouSuffix.
  ///
  /// In tr, this message translates to:
  /// **'{name} (sen)'**
  String sharingYouSuffix(String name);

  /// No description provided for @sharingUnknownName.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz'**
  String get sharingUnknownName;

  /// No description provided for @sharingAccountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesap'**
  String get sharingAccountTitle;

  /// No description provided for @sharingSignedInAs.
  ///
  /// In tr, this message translates to:
  /// **'{email} ile giriş yapıldı'**
  String sharingSignedInAs(String email);

  /// No description provided for @sharingSignOut.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get sharingSignOut;

  /// No description provided for @sharingSignOutNote.
  ///
  /// In tr, this message translates to:
  /// **'Listen telefonda kalır; tekrar giriş yapınca eşitleme sürer.'**
  String get sharingSignOutNote;

  /// No description provided for @sharingLeave.
  ///
  /// In tr, this message translates to:
  /// **'Ortak listeden ayrıl'**
  String get sharingLeave;

  /// No description provided for @sharingLeaveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ortak listeden ayrılınsın mı?'**
  String get sharingLeaveTitle;

  /// No description provided for @sharingLeaveMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bu listeyi artık görmeyeceksin ve kendi listene döneceksin. Tekrar katılmak için yeni bir davet kodu gerekir.'**
  String get sharingLeaveMessage;

  /// No description provided for @sharingLeft.
  ///
  /// In tr, this message translates to:
  /// **'Ortak listeden ayrıldın'**
  String get sharingLeft;

  /// No description provided for @sharingSyncNote.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraflar şimdilik yalnızca çekildiği telefonda görünür.'**
  String get sharingSyncNote;

  /// No description provided for @sharingErrorNetwork.
  ///
  /// In tr, this message translates to:
  /// **'İnternete bağlanılamadı. Bağlantını kontrol edip tekrar dene.'**
  String get sharingErrorNetwork;

  /// No description provided for @sharingErrorInvalidCode.
  ///
  /// In tr, this message translates to:
  /// **'Bu kod geçerli değil. Harfleri kontrol edip tekrar dene.'**
  String get sharingErrorInvalidCode;

  /// No description provided for @sharingErrorExpiredCode.
  ///
  /// In tr, this message translates to:
  /// **'Bu kodun süresi dolmuş. Eşinden yeni bir kod iste.'**
  String get sharingErrorExpiredCode;

  /// No description provided for @sharingErrorNotSignedIn.
  ///
  /// In tr, this message translates to:
  /// **'Önce Google ile giriş yapmalısın.'**
  String get sharingErrorNotSignedIn;

  /// No description provided for @sharingErrorUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşım bu sürümde henüz açık değil.'**
  String get sharingErrorUnavailable;

  /// No description provided for @sharingErrorOwnerCannotLeave.
  ///
  /// In tr, this message translates to:
  /// **'Sandığın sahibi ortak listeden ayrılamaz.'**
  String get sharingErrorOwnerCannotLeave;

  /// No description provided for @sharingErrorGeneric.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti. Tekrar dene.'**
  String get sharingErrorGeneric;

  /// No description provided for @sharingLeaveAction.
  ///
  /// In tr, this message translates to:
  /// **'Ayrıl'**
  String get sharingLeaveAction;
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
