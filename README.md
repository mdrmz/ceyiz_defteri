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
