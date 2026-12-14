# MiniCatalog – Flutter Mobil Uygulaması

MiniCatalog, Flutter ile geliştirilmiş bir mobil ürün katalogu ve sepet simülasyonudur. Kullanıcılar ürünleri inceleyebilir, arayabilir, kategorilere göre filtreleyebilir ve sepete ekleyebilir.

## Proje Hakkında

Uygulama, mobil geliştirme sürecinde Flutter ile ekran oluşturma, sayfalar arası gezinme, API üzerinden veri alma, yerel veri yedeği kullanma ve uygulama içi durum yönetimi konularını bir araya getirir.

### Temel Özellikler

- Ürünleri iki sütunlu katalog görünümünde listeleme
- Ürün adına ve açıklamasına göre arama
- Kategoriye göre filtreleme
- Ürün detaylarını görüntüleme
- Sepete ürün ekleme ve çıkarma
- Ürün adetlerini artırma ve azaltma
- Sepet toplamını otomatik hesaplama
- API erişilemediğinde yerel JSON verilerine geçiş
- Çevrimdışı kullanım için yerel görsel yedekleri
- Demo sipariş akışı (gerçek ödeme veya backend bağlantısı içermez)

## Kullanılan Teknolojiler

- Flutter 3.29.0
- Dart 3.7.0
- Material Design
- `HttpClient` ve `dart:convert`
- JSON tabanlı veri yönetimi
- `Navigator` ile sayfa yönlendirme
- `ChangeNotifier` ile sepet durum yönetimi
- Flutter widget testleri

## Ekran Görüntüleri

| Ana Sayfa | Ürün Detayı |
|:---:|:---:|
| ![Ana Sayfa](screenshots/01-ana-sayfa.png) | ![Ürün Detayı](screenshots/02-urun-detay.png) |

| Sepet – Dolu | Sepet – Boş |
|:---:|:---:|
| ![Sepet Dolu](screenshots/03-sepet-dolu.png) | ![Sepet Boş](screenshots/04-sepet-bos.png) |

## Kurulum

Projeyi bilgisayarınıza klonlayın:

```bash
git clone https://github.com/enesbirer/MiniCatalog-Flutter-Kopyala.git
cd MiniCatalog-Flutter-Kopyala
```

Bağımlılıkları yükleyin ve uygulamayı çalıştırın:

```bash
flutter pub get
flutter run
```

Kod analizi ve testler:

```bash
flutter analyze
flutter test
```

## Geliştirici

**Enes Birer** – Amasya Üniversitesi Bilgisayar Mühendisliği öğrencisi.

İlgi alanları arasında backend geliştirme, yapay zekâ uygulamaları, web ve mobil yazılım geliştirme ile veritabanı sistemleri yer almaktadır.

## Software Persona – 20. Dönem

Bu proje, **Software Persona 20. Dönem** (TNC Group) kapsamındaki mobil uygulama geliştirme çalışması olarak hazırlanmıştır. Çalışma kapsamında Flutter kullanılarak ürün listeleme, ürün detaylarını görüntüleme, arama ve filtreleme ile sepet işlemlerini içeren çalışan bir mobil uygulama geliştirilmiştir.

Bu depo, dönem projesinin kaynak kodlarını, proje dosyalarını ve uygulamanın ekran görüntülerini içermektedir.

---
**Geliştiren:** Enes Birer