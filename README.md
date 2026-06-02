# YanYana

Erişilebilir destek ve topluluk platformu — Flutter + Firebase ile geliştirilmiş mezuniyet projesi.

## Amaç

YanYana; engelli bireyler, gönüllüler, işletmeler ve topluluk üyelerini bir araya getirerek SOS acil destek, güvenilir kişi / güvenli arama, erişilebilirlik haritası, topluluk odaları ve profil tamamlama gibi özellikler sunar.

## Sorumlu modüller (öğrenci kapsamı)

- **Giriş / Kayıt / Kimlik doğrulama** — `lib/features/auth/`
- **Ana sayfa paneli** — `lib/features/home/home_page.dart`
- **Alt navigasyon kabuğu** — `lib/features/home/main_page.dart`

## Teknolojiler

- Flutter 3.x
- Firebase Authentication (e-posta/şifre, Google)
- Cloud Firestore
- `BackendOrchestrator` ile istemci tarafı servis koordinasyonu
- SharedPreferences (cihazda son giriş e-postaları)

## Kurulum

```bash
cd YanYana2026V1
flutter pub get
flutterfire configure   # Firebase yapılandırması
flutter run
```

## Testler

```bash
flutter test
flutter analyze
```

## MVP sınırlamaları

- Güvenli arama ve bazı acil işlemler **sistemde kayıt altına alınır**; gerçek SMS/telefon araması otomatik başlatılmayabilir.
- Gönüllü eşleştirme skor modeli örnek (seed) veri ile çalışır; üretimde Firestore + Cloud Functions ile genişletilebilir.

## Öne çıkan özellikler

- E-posta doğrulama akışı ve kritik işlem kısıtları
- Canlı şifre gücü göstergesi (kayıt)
- Cihazda saklanan e-posta önerileri (sunucuda e-posta araması yok)
- Ana sayfada güvenlik durumu kartı ve öncelikli öneriler
- SOS ile konum paylaşımı (izin varsa)
