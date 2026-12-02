<p align="center">
  <img src="docs/screenshots/ikon.png" width="128" alt="Weekboard ikonu">
</p>

<h1 align="center">Weekboard</h1>

<p align="center">
  Haftanı ve projelerini tek bir tabloda gör.<br>
  macOS için koyu, sade, tablo düzeninde bir haftalık planlayıcı ve masaüstü widget'ı.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-14%2B-15100C?style=flat-square" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Swift-5-E0662A?style=flat-square" alt="Swift 5">
  <img src="https://img.shields.io/badge/SwiftUI-WidgetKit-C9A96E?style=flat-square" alt="SwiftUI + WidgetKit">
  <img src="https://img.shields.io/badge/lisans-MIT-7D8A5A?style=flat-square" alt="MIT lisansı">
</p>

![Weekboard ana ekranı](docs/screenshots/hafta.png)

## Neler yapar?

- **Tablo gibi hafta.** Günler sütun, işler satır. Satırlar yedi gün boyunca hizalı; bugünün sütunu turuncuyla öne çıkar.
- **Projeleri günlere yerleştir.** Bir günün `+` simgesine tıkla: projelerin ve son işlerin listelenir, tek tıkla eklenir.
- **Tarih aralığına toplu ekle.** `+ EKLE` (⌘N) ile bir projeyi ya da işi seçili günlere yay: "Bu hafta", "2 hafta", "Gelecek ay" gibi kısayollar, iki tarih alanı ve Pzt…Paz tek tek seçilebilen günler. Kaç güne ekleneceğini önceden görürsün.
- **Seriler.** Aralıkla eklenenler bir seri olur; sağ tık → "Seriyi bu günden itibaren sil" ile topluca kaldırılır.
- **Yay.** Var olan bir işi sağ tıkla haftanın kalanına ya da bir aya (her gün, hafta içi, haftada bir) kopyala.
- **Sürükle bırak.** Bir işi başka bir güne sürükleyerek taşı.
- **Masaüstü widget'ı.** Aynı tablo küçük boyutta; işleri widget'tan tikleyebilirsin. Orta boy 3 gün, büyük boy 4 gün, ekstra büyük bütün haftayı gösterir.
- **Yerel ve gizli.** Hiçbir hesap, sunucu ya da internet bağlantısı yok. Plan, bilgisayarında tek bir JSON dosyasında durur.

<table>
  <tr>
    <td><img src="docs/screenshots/araliga-ekle.png" alt="Tarih aralığına ekleme"></td>
    <td><img src="docs/screenshots/hizli-secim.png" alt="Gün hücresinde hızlı seçim" width="260"></td>
  </tr>
  <tr>
    <td align="center"><b>+ EKLE</b>: bir projeyi tarih aralığındaki günlere yerleştir</td>
    <td align="center"><b>+</b>: projelerden ya da son işlerden seç</td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/widget-buyuk.png" width="300" alt="Büyük widget">
  <img src="docs/screenshots/widget-ekstra-buyuk.png" width="560" alt="Ekstra büyük widget">
</p>

## Klavye kısayolları

| Kısayol | Ne yapar |
| --- | --- |
| ⌘N | Tarih aralığına ekle |
| ⌘← / ⌘→ | Önceki / sonraki hafta |
| ⌘T | Bu haftaya dön |

## Kurulum

Gerekenler: macOS 14 veya üstü, Xcode 15 veya üstü ve [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
brew install xcodegen
git clone https://github.com/buraksunlu/weekboard.git
cd weekboard
./kur.sh
```

`kur.sh`, Xcode projesini `project.yml`'den üretir, uygulamayı derler, `/Applications` klasörüne kopyalar ve açar.
Kod değiştikten sonra güncel sürümü denemek için aynı komutu yeniden çalıştırman yeterli.

Widget'ı eklemek için masaüstüne sağ tıkla → **Widget'ları Düzenle** → **Weekboard**.

Xcode'da çalışmak istersen:

```bash
xcodegen generate
open Weekboard.xcodeproj
```

## Testler

```bash
xcodegen generate
xcodebuild test -project Weekboard.xcodeproj -scheme Weekboard \
  CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO
```

## Proje yapısı

```
App/        Uygulama ekranları: hafta tablosu, gün sütunu, iş satırı, düzenleyici,
            hızlı seçim listesi, tarih aralığına ekleme sayfası
Widget/     Masaüstü widget'ı (WidgetKit)
Shared/     Uygulama ile widget'ın paylaştığı her şey: veri modeli, kayıt, tarih hesapları,
            "Yay" ve aralıkla ekleme mantığı, tema renkleri
Tests/      Birim testleri (XCTest)
project.yml XcodeGen proje tanımı
kur.sh      Derle, kur, aç
```

Veri, uygulama ile widget'ın ikisinin de görebildiği App Group klasöründe `plan.json` olarak saklanır.
Gün, saat dilimi değişince kaymasın diye tarih yerine `yyyy-MM-dd` metni olarak tutulur.

## Lisans

[MIT](LICENSE)
