# NOVAGAMES Teknik Mimari

## Teknoloji
- Motor: Godot 4.3+ (ücretsiz, açık kaynak), dil: GDScript
- Render: Mobile renderer (3D destekli), dikey ekran, 1080x1920 taban
- Depolama: yerel JSON (`user://novagames_save.json`), sunucu yok, ücretsiz
- Sürüm kontrolü: GitHub (ücretsiz)

## Klasör yapısı
```
novagames/
  project.godot
  autoload/        global sistemler (tüm sahnelerden erişilir)
    loc.gd           dil (TR/EN)
    game_registry.gd 100 oyun kaydı (data/games.json)
    game_state.gd    altın, puan, görev, başarı, rekor, kayıt
  data/games.json  100 oyun tanımı
  scenes/          ana menü
  games/
    base/base_game.gd  tüm oyunların temel sınıfı
    <oyun_id>/<oyun_id>.tscn + .gd   her oyun kendi klasöründe
  assets/          ortak görsel/ses
  docs/
```

## Modülerlik kuralı
Her mini oyun `games/<id>/` içinde bağımsızdır; `BaseGame`'i extend eder, bitince
`end_game(skor)` çağırır. Menü, `games.json` içindeki `scene` yolu varsa oyunu açar.
Yeni oyun eklemek = klasör + sahne + games.json'da `scene` alanını doldurmak.
Menü kodu değişmez.

## Oyun durumları (menüde)
- playable: sahne dosyası var, açılır
- dev: ilk sürüm planında, sahne henüz yok ("Geliştiriliyor")
- locked: ileride ("Yakında")

## Bilinen kısıtlar (dürüst notlar)
- Kodlar Godot'ta henüz ÇALIŞTIRILARAK test edilmedi (bu ortamda Godot yok). İlk açılışta hata çıkarsa bana yazın, düzeltelim.
- iPhone sürümü derlemek için macOS + Xcode gerekir. Ücretsiz yol: GitHub Actions macOS runner (açık depolarda ücretsiz) veya bir Mac. Bu, ileride ayrı bir adım olacak.
- Menü 2D arayüzdür. 3D grafikler oyunlarda (özellikle Uzay Kaçışı) kullanılacak.
- Google Play yayını için tek seferlik ücret vardır, Apple yayını için yıllık ücret vardır. Geliştirme ve test ücretsizdir, mağaza yayını ayrı konudur.
