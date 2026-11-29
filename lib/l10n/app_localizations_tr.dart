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
  String get sharingEmpty => 'Paylaşım bu sürümde henüz açık değil.';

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

  @override
  String get starterItemCookwareSet => 'Tencere seti';

  @override
  String get starterItemPanSet => 'Tava seti';

  @override
  String get starterItemPressureCooker => 'Düdüklü tencere';

  @override
  String get starterItemCutlerySet => 'Çatal bıçak kaşık takımı';

  @override
  String get starterItemDinnerSet => 'Yemek takımı';

  @override
  String get starterItemBreakfastSet => 'Kahvaltı takımı';

  @override
  String get starterItemTeaSet => 'Çay takımı';

  @override
  String get starterItemCoffeeCupSet => 'Türk kahvesi fincan takımı';

  @override
  String get starterItemGlassSet => 'Su bardağı takımı';

  @override
  String get starterItemTeapot => 'Çaydanlık';

  @override
  String get starterItemStorageContainers => 'Saklama kabı seti';

  @override
  String get starterItemBakingDishSet => 'Fırın kabı seti';

  @override
  String get starterItemKnifeSet => 'Bıçak seti';

  @override
  String get starterItemCuttingBoard => 'Kesme tahtası';

  @override
  String get starterItemSpiceRack => 'Baharatlık seti';

  @override
  String get starterItemMattress => 'Yatak';

  @override
  String get starterItemBedBase => 'Baza ve başlık';

  @override
  String get starterItemWardrobe => 'Gardırop';

  @override
  String get starterItemDresser => 'Şifonyer';

  @override
  String get starterItemDuvetCoverSet => 'Nevresim takımı';

  @override
  String get starterItemDuvet => 'Yorgan';

  @override
  String get starterItemPillow => 'Yastık';

  @override
  String get starterItemBlanket => 'Battaniye';

  @override
  String get starterItemCoverlet => 'Pike';

  @override
  String get starterItemBedspread => 'Yatak örtüsü';

  @override
  String get starterItemMattressProtector => 'Alez';

  @override
  String get starterItemBedsideLamp => 'Gece lambası';

  @override
  String get starterItemBathrobeSet => 'Bornoz seti';

  @override
  String get starterItemTowelSet => 'Havlu seti';

  @override
  String get starterItemBathMatSet => 'Banyo paspası seti';

  @override
  String get starterItemBathAccessorySet => 'Banyo aksesuar seti';

  @override
  String get starterItemLaundryBasket => 'Kirli sepeti';

  @override
  String get starterItemBathCabinet => 'Banyo dolabı';

  @override
  String get starterItemShowerCurtain => 'Duş perdesi';

  @override
  String get starterItemScale => 'Tartı';

  @override
  String get starterItemSofaSet => 'Koltuk takımı';

  @override
  String get starterItemDiningTable => 'Yemek masası ve sandalyeler';

  @override
  String get starterItemCoffeeTableSet => 'Sehpa takımı';

  @override
  String get starterItemTvUnit => 'TV ünitesi';

  @override
  String get starterItemRug => 'Halı';

  @override
  String get starterItemChandelier => 'Avize';

  @override
  String get starterItemCurtain => 'Fon perde';

  @override
  String get starterItemBookcase => 'Kitaplık';

  @override
  String get starterItemDecor => 'Dekoratif obje';

  @override
  String get starterItemFridge => 'Buzdolabı';

  @override
  String get starterItemWashingMachine => 'Çamaşır makinesi';

  @override
  String get starterItemDishwasher => 'Bulaşık makinesi';

  @override
  String get starterItemOven => 'Fırın';

  @override
  String get starterItemHob => 'Ocak';

  @override
  String get starterItemTelevision => 'Televizyon';

  @override
  String get starterItemVacuumCleaner => 'Elektrikli süpürge';

  @override
  String get starterItemIron => 'Ütü';

  @override
  String get starterItemMicrowave => 'Mikrodalga fırın';

  @override
  String get starterItemTeaMachine => 'Çay makinesi';

  @override
  String get starterItemCoffeeMachine => 'Kahve makinesi';

  @override
  String get starterItemBlenderSet => 'Blender seti';

  @override
  String get starterItemToaster => 'Tost makinesi';

  @override
  String get starterItemKettle => 'Su ısıtıcısı';

  @override
  String get starterItemHairDryer => 'Saç kurutma makinesi';

  @override
  String get starterItemTablecloth => 'Masa örtüsü';

  @override
  String get starterItemKitchenTowelSet => 'Mutfak havlusu seti';

  @override
  String get starterItemCushion => 'Kırlent';

  @override
  String get starterItemSofaCover => 'Koltuk örtüsü';

  @override
  String get starterItemLaceSet => 'Dantel takımı';

  @override
  String get starterItemPrayerRug => 'Seccade';

  @override
  String get starterItemDoorMat => 'Kapı paspası';

  @override
  String get starterItemSheerCurtain => 'Tül perde';

  @override
  String get starterListTitle => 'Hazır çeyiz listesi';

  @override
  String get starterListOpen => 'Hazır listeden ekle';

  @override
  String get starterListSelectAll => 'Tümünü seç';

  @override
  String get starterListClearAll => 'Seçimi kaldır';

  @override
  String get starterListAlreadyAdded => 'Listende var';

  @override
  String starterListAddSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşyayı ekle',
      zero: 'Eşya seçin',
    );
    return '$_temp0';
  }

  @override
  String starterListAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count eşya eklendi.',
    );
    return '$_temp0';
  }

  @override
  String get starterListAllAdded =>
      'Hazır listedeki tüm eşyalar zaten listende.';

  @override
  String get priceSearchButton => 'En ucuzunu bul';

  @override
  String priceSearchTitle(String name) {
    return '\"$name\" için fiyat karşılaştır';
  }

  @override
  String get priceSearchHint => 'Seçtiğiniz sitede arama tarayıcıda açılır.';

  @override
  String get priceSearchFailed => 'Bağlantı açılamadı.';

  @override
  String get siteAkakce => 'Akakçe';

  @override
  String get siteCimri => 'Cimri';

  @override
  String get siteTrendyol => 'Trendyol';

  @override
  String get siteHepsiburada => 'Hepsiburada';

  @override
  String get itemPhotosTitle => 'Fotoğraflar';

  @override
  String get photosEmpty => 'Henüz fotoğraf yok.';

  @override
  String get photoAdd => 'Fotoğraf ekle';

  @override
  String get photoFromCamera => 'Kamerayla çek';

  @override
  String get photoFromGallery => 'Galeriden seç';

  @override
  String get photoOpen => 'Fotoğrafı aç';

  @override
  String get photoAddFailed => 'Fotoğraf eklenemedi.';

  @override
  String photoLimitReached(int max) {
    return 'Bir eşyaya en fazla $max fotoğraf eklenebilir.';
  }

  @override
  String photoViewerTitle(int index, int count) {
    return '$index / $count';
  }

  @override
  String get photoDeleteTitle => 'Fotoğraf silinsin mi?';

  @override
  String get photoDeleteMessage => 'Bu fotoğraf eşyadan kaldırılacak.';

  @override
  String get photoDeleted => 'Fotoğraf silindi.';

  @override
  String get itemsHeaderTitle => 'Sandığım';

  @override
  String itemsHeaderFilled(int percent) {
    return '%$percent dolu';
  }

  @override
  String itemsHeaderProgress(int bought, int total) {
    return '$bought / $total eşya alındı';
  }

  @override
  String itemsHeaderSpent(String amount) {
    return '$amount harcandı';
  }

  @override
  String get itemsEmptyTitle => 'Sandığın seni bekliyor';

  @override
  String get itemsNoCategoryTitle => 'Önce bir kategori aç';

  @override
  String get categoriesHeaderTitle => 'Odalar ve';

  @override
  String get categoriesHeaderAccent => 'kategoriler';

  @override
  String categoriesHeaderSummary(int categories, int items) {
    String _temp0 = intl.Intl.pluralLogic(
      categories,
      locale: localeName,
      other: '$categories kategori',
      zero: 'Henüz kategori yok',
    );
    String _temp1 = intl.Intl.pluralLogic(
      items,
      locale: localeName,
      other: '$items eşya',
      zero: 'eşya yok',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get budgetHeaderTitle => 'Çeyiz';

  @override
  String get budgetHeaderAccent => 'bütçesi';

  @override
  String budgetUsedPercent(int percent) {
    return 'Bütçenin %$percent kadarı kullanıldı';
  }

  @override
  String get budgetDetailsTitle => 'Hesap dökümü';

  @override
  String get sharingHeaderTitle => 'Birlikte';

  @override
  String get sharingHeaderAccent => 'hazırlayın';

  @override
  String get sharingEmptyTitle => 'Ortak sandık hazırlanıyor';

  @override
  String get itemsFilterEmptyTitle => 'Burada eşya yok';

  @override
  String get sharingYou => 'Sen';

  @override
  String get sharingPartner => 'Eşin';

  @override
  String get sharingFeaturesTitle => 'Birlikte neler yapabilirsiniz';

  @override
  String get sharingFeatureInvite => 'Davet koduyla aynı sandığa katılın';

  @override
  String get sharingFeatureSync => 'Eşyaları ve fiyatları birlikte güncelleyin';

  @override
  String get sharingFeatureSeen => 'Kimin neyi aldığını anında görün';

  @override
  String get sharingSignInTitle => 'Aynı listede buluşun';

  @override
  String get sharingSignInMessage =>
      'Eşin veya ailenle aynı çeyiz listesinde çalışmak için Google hesabınla giriş yap.';

  @override
  String get sharingSignIn => 'Google ile giriş yap';

  @override
  String get sharingSoloTitle => 'Sandığını paylaş';

  @override
  String get sharingSoloMessage =>
      'Bir davet kodu oluştur ve eşine gönder. O da kodu yazınca aynı listeyi görürsünüz.';

  @override
  String get sharingSharedTitle => 'Sandığınız ortak';

  @override
  String get sharingSharedMessage =>
      'Biriniz bir eşya eklediğinde veya aldığında diğerinin telefonunda da görünür.';

  @override
  String get sharingCreateInvite => 'Davet kodu oluştur';

  @override
  String get sharingNewInvite => 'Yeni davet kodu';

  @override
  String get sharingJoin => 'Davet koduyla katıl';

  @override
  String get sharingInviteTitle => 'Davet kodun';

  @override
  String sharingInviteExpires(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString tarihine kadar geçerli';
  }

  @override
  String get sharingCopy => 'Kopyala';

  @override
  String get sharingCopied => 'Kod kopyalandı';

  @override
  String get sharingSendWhatsApp => 'WhatsApp ile gönder';

  @override
  String sharingInviteMessage(String code) {
    return 'Çeyiz Defteri\'nde ortak listemize katıl. Uygulamada Paylaşım > Davet koduyla katıl\'a dokunup şu kodu yaz: $code';
  }

  @override
  String get sharingJoinTitle => 'Davet koduyla katıl';

  @override
  String get sharingJoinHint => 'Örn. KX7-29P';

  @override
  String get sharingJoinNote =>
      'Ortak listeye geçeceksin. Kendi listen silinmez; ayrılırsan ona dönersin.';

  @override
  String get sharingJoinAction => 'Katıl';

  @override
  String get sharingJoined => 'Ortak listeye katıldın';

  @override
  String get sharingMembersTitle => 'Sandıktakiler';

  @override
  String get sharingOwner => 'Sandığın sahibi';

  @override
  String get sharingMember => 'Üye';

  @override
  String sharingYouSuffix(String name) {
    return '$name (sen)';
  }

  @override
  String get sharingUnknownName => 'İsimsiz';

  @override
  String get sharingAccountTitle => 'Hesap';

  @override
  String sharingSignedInAs(String email) {
    return '$email ile giriş yapıldı';
  }

  @override
  String get sharingSignOut => 'Çıkış yap';

  @override
  String get sharingSignOutNote =>
      'Listen telefonda kalır; tekrar giriş yapınca eşitleme sürer.';

  @override
  String get sharingLeave => 'Ortak listeden ayrıl';

  @override
  String get sharingLeaveTitle => 'Ortak listeden ayrılınsın mı?';

  @override
  String get sharingLeaveMessage =>
      'Bu listeyi artık görmeyeceksin ve kendi listene döneceksin. Tekrar katılmak için yeni bir davet kodu gerekir.';

  @override
  String get sharingLeft => 'Ortak listeden ayrıldın';

  @override
  String get sharingSyncNote =>
      'Fotoğraflar şimdilik yalnızca çekildiği telefonda görünür.';

  @override
  String get sharingErrorNetwork =>
      'İnternete bağlanılamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get sharingErrorInvalidCode =>
      'Bu kod geçerli değil. Harfleri kontrol edip tekrar dene.';

  @override
  String get sharingErrorExpiredCode =>
      'Bu kodun süresi dolmuş. Eşinden yeni bir kod iste.';

  @override
  String get sharingErrorNotSignedIn => 'Önce Google ile giriş yapmalısın.';

  @override
  String get sharingErrorUnavailable => 'Paylaşım bu sürümde henüz açık değil.';

  @override
  String get sharingErrorOwnerCannotLeave =>
      'Sandığın sahibi ortak listeden ayrılamaz.';

  @override
  String get sharingErrorGeneric => 'Bir şeyler ters gitti. Tekrar dene.';

  @override
  String get sharingLeaveAction => 'Ayrıl';
}
