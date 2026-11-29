# Çeyiz Defteri

Android çeyiz alışverişi takip uygulaması (Flutter).

## Geliştirme

```bash
flutter pub get
dart run build_runner build   # Drift kodunu üretir
flutter analyze
flutter test
```

## Yapı

- `lib/core/`: tema, router, yardımcılar, ortak widget'lar
- `lib/data/drift/`: yerel veritabanı şeması (Drift)
- `lib/features/`: ekranlar (items, categories, budget, sharing)
- `lib/l10n/`: Türkçe metinler (`app_tr.arb`)

Fiyatlar veritabanında kuruş cinsinden tam sayı olarak tutulur.

## Fiyat karşılaştırma ve ortaklık bağlantıları

Eşya detayındaki "En ucuzunu bul" butonu, eşyanın adıyla Akakçe, Cimri,
Trendyol veya Hepsiburada aramasını tarayıcıda açar. Fiyat çekilmez.

Ortaklık kimlikleri repoda tutulmaz. Derlerken sorgu parametresi olarak verilir,
verilmezse düz arama linki açılır:

```bash
flutter build appbundle \
  --dart-define=HEPSIBURADA_AFFILIATE_PARAMS='param=deger' \
  --dart-define=TRENDYOL_AFFILIATE_PARAMS='param=deger'
```

Parametre adları ve değerleri ortaklık programının verdiği bağlantıdan alınır.
