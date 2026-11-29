// Starter trousseau list: typical items for each default category.
// Item names live in the l10n files; this file only holds their order
// and default quantities.

import '../../l10n/app_localizations.dart';

typedef LocalizedText = String Function(AppLocalizations l10n);

/// A typical item suggested in the starter list.
class StarterItem {
  const StarterItem(this.id, this.name, {this.quantity = 1});

  /// Stable key, used for widget keys and tests.
  final String id;
  final LocalizedText name;
  final int quantity;
}

/// A default category and its suggested items.
class StarterCategory {
  const StarterCategory({
    required this.icon,
    required this.name,
    required this.items,
  });

  /// Key of an icon from `CategoryIcons`.
  final String icon;
  final LocalizedText name;
  final List<StarterItem> items;
}

// Top-level functions so the list can be const.
String _seedCategoryKitchen(AppLocalizations l) => l.seedCategoryKitchen;
String _itemCookwareSet(AppLocalizations l) => l.starterItemCookwareSet;
String _itemPanSet(AppLocalizations l) => l.starterItemPanSet;
String _itemPressureCooker(AppLocalizations l) => l.starterItemPressureCooker;
String _itemCutlerySet(AppLocalizations l) => l.starterItemCutlerySet;
String _itemDinnerSet(AppLocalizations l) => l.starterItemDinnerSet;
String _itemBreakfastSet(AppLocalizations l) => l.starterItemBreakfastSet;
String _itemTeaSet(AppLocalizations l) => l.starterItemTeaSet;
String _itemCoffeeCupSet(AppLocalizations l) => l.starterItemCoffeeCupSet;
String _itemGlassSet(AppLocalizations l) => l.starterItemGlassSet;
String _itemTeapot(AppLocalizations l) => l.starterItemTeapot;
String _itemStorageContainers(AppLocalizations l) =>
    l.starterItemStorageContainers;
String _itemBakingDishSet(AppLocalizations l) => l.starterItemBakingDishSet;
String _itemKnifeSet(AppLocalizations l) => l.starterItemKnifeSet;
String _itemCuttingBoard(AppLocalizations l) => l.starterItemCuttingBoard;
String _itemSpiceRack(AppLocalizations l) => l.starterItemSpiceRack;
String _seedCategoryBedroom(AppLocalizations l) => l.seedCategoryBedroom;
String _itemMattress(AppLocalizations l) => l.starterItemMattress;
String _itemBedBase(AppLocalizations l) => l.starterItemBedBase;
String _itemWardrobe(AppLocalizations l) => l.starterItemWardrobe;
String _itemDresser(AppLocalizations l) => l.starterItemDresser;
String _itemDuvetCoverSet(AppLocalizations l) => l.starterItemDuvetCoverSet;
String _itemDuvet(AppLocalizations l) => l.starterItemDuvet;
String _itemPillow(AppLocalizations l) => l.starterItemPillow;
String _itemBlanket(AppLocalizations l) => l.starterItemBlanket;
String _itemCoverlet(AppLocalizations l) => l.starterItemCoverlet;
String _itemBedspread(AppLocalizations l) => l.starterItemBedspread;
String _itemMattressProtector(AppLocalizations l) =>
    l.starterItemMattressProtector;
String _itemBedsideLamp(AppLocalizations l) => l.starterItemBedsideLamp;
String _seedCategoryBathroom(AppLocalizations l) => l.seedCategoryBathroom;
String _itemBathrobeSet(AppLocalizations l) => l.starterItemBathrobeSet;
String _itemTowelSet(AppLocalizations l) => l.starterItemTowelSet;
String _itemBathMatSet(AppLocalizations l) => l.starterItemBathMatSet;
String _itemBathAccessorySet(AppLocalizations l) =>
    l.starterItemBathAccessorySet;
String _itemLaundryBasket(AppLocalizations l) => l.starterItemLaundryBasket;
String _itemBathCabinet(AppLocalizations l) => l.starterItemBathCabinet;
String _itemShowerCurtain(AppLocalizations l) => l.starterItemShowerCurtain;
String _itemScale(AppLocalizations l) => l.starterItemScale;
String _seedCategoryLivingRoom(AppLocalizations l) => l.seedCategoryLivingRoom;
String _itemSofaSet(AppLocalizations l) => l.starterItemSofaSet;
String _itemDiningTable(AppLocalizations l) => l.starterItemDiningTable;
String _itemCoffeeTableSet(AppLocalizations l) => l.starterItemCoffeeTableSet;
String _itemTvUnit(AppLocalizations l) => l.starterItemTvUnit;
String _itemRug(AppLocalizations l) => l.starterItemRug;
String _itemChandelier(AppLocalizations l) => l.starterItemChandelier;
String _itemCurtain(AppLocalizations l) => l.starterItemCurtain;
String _itemBookcase(AppLocalizations l) => l.starterItemBookcase;
String _itemDecor(AppLocalizations l) => l.starterItemDecor;
String _seedCategoryElectronics(AppLocalizations l) =>
    l.seedCategoryElectronics;
String _itemFridge(AppLocalizations l) => l.starterItemFridge;
String _itemWashingMachine(AppLocalizations l) => l.starterItemWashingMachine;
String _itemDishwasher(AppLocalizations l) => l.starterItemDishwasher;
String _itemOven(AppLocalizations l) => l.starterItemOven;
String _itemHob(AppLocalizations l) => l.starterItemHob;
String _itemTelevision(AppLocalizations l) => l.starterItemTelevision;
String _itemVacuumCleaner(AppLocalizations l) => l.starterItemVacuumCleaner;
String _itemIron(AppLocalizations l) => l.starterItemIron;
String _itemMicrowave(AppLocalizations l) => l.starterItemMicrowave;
String _itemTeaMachine(AppLocalizations l) => l.starterItemTeaMachine;
String _itemCoffeeMachine(AppLocalizations l) => l.starterItemCoffeeMachine;
String _itemBlenderSet(AppLocalizations l) => l.starterItemBlenderSet;
String _itemToaster(AppLocalizations l) => l.starterItemToaster;
String _itemKettle(AppLocalizations l) => l.starterItemKettle;
String _itemHairDryer(AppLocalizations l) => l.starterItemHairDryer;
String _seedCategoryTextile(AppLocalizations l) => l.seedCategoryTextile;
String _itemTablecloth(AppLocalizations l) => l.starterItemTablecloth;
String _itemKitchenTowelSet(AppLocalizations l) => l.starterItemKitchenTowelSet;
String _itemCushion(AppLocalizations l) => l.starterItemCushion;
String _itemSofaCover(AppLocalizations l) => l.starterItemSofaCover;
String _itemLaceSet(AppLocalizations l) => l.starterItemLaceSet;
String _itemPrayerRug(AppLocalizations l) => l.starterItemPrayerRug;
String _itemDoorMat(AppLocalizations l) => l.starterItemDoorMat;
String _itemSheerCurtain(AppLocalizations l) => l.starterItemSheerCurtain;

/// Default categories in display order, each with its starter items.
const starterCategories = <StarterCategory>[
  StarterCategory(
    icon: 'kitchen',
    name: _seedCategoryKitchen,
    items: [
      StarterItem('cookwareSet', _itemCookwareSet),
      StarterItem('panSet', _itemPanSet),
      StarterItem('pressureCooker', _itemPressureCooker),
      StarterItem('cutlerySet', _itemCutlerySet),
      StarterItem('dinnerSet', _itemDinnerSet),
      StarterItem('breakfastSet', _itemBreakfastSet),
      StarterItem('teaSet', _itemTeaSet),
      StarterItem('coffeeCupSet', _itemCoffeeCupSet),
      StarterItem('glassSet', _itemGlassSet),
      StarterItem('teapot', _itemTeapot),
      StarterItem('storageContainers', _itemStorageContainers),
      StarterItem('bakingDishSet', _itemBakingDishSet),
      StarterItem('knifeSet', _itemKnifeSet),
      StarterItem('cuttingBoard', _itemCuttingBoard),
      StarterItem('spiceRack', _itemSpiceRack),
    ],
  ),
  StarterCategory(
    icon: 'bed',
    name: _seedCategoryBedroom,
    items: [
      StarterItem('mattress', _itemMattress),
      StarterItem('bedBase', _itemBedBase),
      StarterItem('wardrobe', _itemWardrobe),
      StarterItem('dresser', _itemDresser),
      StarterItem('duvetCoverSet', _itemDuvetCoverSet, quantity: 2),
      StarterItem('duvet', _itemDuvet),
      StarterItem('pillow', _itemPillow, quantity: 2),
      StarterItem('blanket', _itemBlanket),
      StarterItem('coverlet', _itemCoverlet),
      StarterItem('bedspread', _itemBedspread),
      StarterItem('mattressProtector', _itemMattressProtector),
      StarterItem('bedsideLamp', _itemBedsideLamp, quantity: 2),
    ],
  ),
  StarterCategory(
    icon: 'bathtub',
    name: _seedCategoryBathroom,
    items: [
      StarterItem('bathrobeSet', _itemBathrobeSet),
      StarterItem('towelSet', _itemTowelSet),
      StarterItem('bathMatSet', _itemBathMatSet),
      StarterItem('bathAccessorySet', _itemBathAccessorySet),
      StarterItem('laundryBasket', _itemLaundryBasket),
      StarterItem('bathCabinet', _itemBathCabinet),
      StarterItem('showerCurtain', _itemShowerCurtain),
      StarterItem('scale', _itemScale),
    ],
  ),
  StarterCategory(
    icon: 'weekend',
    name: _seedCategoryLivingRoom,
    items: [
      StarterItem('sofaSet', _itemSofaSet),
      StarterItem('diningTable', _itemDiningTable),
      StarterItem('coffeeTableSet', _itemCoffeeTableSet),
      StarterItem('tvUnit', _itemTvUnit),
      StarterItem('rug', _itemRug),
      StarterItem('chandelier', _itemChandelier),
      StarterItem('curtain', _itemCurtain),
      StarterItem('bookcase', _itemBookcase),
      StarterItem('decor', _itemDecor),
    ],
  ),
  StarterCategory(
    icon: 'tv',
    name: _seedCategoryElectronics,
    items: [
      StarterItem('fridge', _itemFridge),
      StarterItem('washingMachine', _itemWashingMachine),
      StarterItem('dishwasher', _itemDishwasher),
      StarterItem('oven', _itemOven),
      StarterItem('hob', _itemHob),
      StarterItem('television', _itemTelevision),
      StarterItem('vacuumCleaner', _itemVacuumCleaner),
      StarterItem('iron', _itemIron),
      StarterItem('microwave', _itemMicrowave),
      StarterItem('teaMachine', _itemTeaMachine),
      StarterItem('coffeeMachine', _itemCoffeeMachine),
      StarterItem('blenderSet', _itemBlenderSet),
      StarterItem('toaster', _itemToaster),
      StarterItem('kettle', _itemKettle),
      StarterItem('hairDryer', _itemHairDryer),
    ],
  ),
  StarterCategory(
    icon: 'checkroom',
    name: _seedCategoryTextile,
    items: [
      StarterItem('tablecloth', _itemTablecloth, quantity: 2),
      StarterItem('kitchenTowelSet', _itemKitchenTowelSet),
      StarterItem('cushion', _itemCushion, quantity: 4),
      StarterItem('sofaCover', _itemSofaCover),
      StarterItem('laceSet', _itemLaceSet),
      StarterItem('prayerRug', _itemPrayerRug, quantity: 2),
      StarterItem('doorMat', _itemDoorMat),
      StarterItem('sheerCurtain', _itemSheerCurtain),
    ],
  ),
];
