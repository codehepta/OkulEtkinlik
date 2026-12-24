# Bulmaca Koyu kâğıt denemesi: kılavuz

## 1. Ne lazım
Siyah-beyaz yazıcı, makas, cetvel, bir madeni para (1 TL), kalem, boş bir A4, saat, Bilgi Adası kurulu bir telefon (veli panelinde günlük süre 15 dakika).

## 2. Yazdırma
- `bulmaca-koyu-kagit.pdf` bir kez (11 sayfa); `bulmaca-koyu-formlar.pdf` çocuk sayısı kadar (3 sayfa).
- Tek yüz, **"Gerçek boyut" / %100** ("sayfaya sığdır" kapalı).
- Sayfa 3'ün altındaki çizgiyi cetvelle ölç: 10 cm olmalı; para sayfa 1'deki kesik daireye sığmalı.

## 3. Kesme ve katlama
- Sayfa 9'daki 16 kareyi ve ok kartını düz çizgilerden kes (yaklaşık 5 dakika).
- Sayfa 1, 4 ve 8'i ortadaki çizgiden katla.

## 4. Ziyaret
1. Onam: veli imzalar, çocuğa sorulur (form sayfa 1).
2. B0: telefonda 15 dakika (`docs/gozlem-protokolu.md`, form sayfa 2). Bitince yüz kartı gösterilir: sayfa 8'in alt yarısı.
3. 5 dakika ara.
4. B1: en çok 15 dakika (yetişkin kartı sayfa 10–11, form sayfa 3).

Çocuk yorulduysa B1 başka güne kalır. Kardeşler ayrı ayrı. En az 3 çocuk: her sınıftan biri, biri henüz okuyamayan. Her çocuğa bir numara ver ve aynı numarayı iki forma da yaz.

## 5. Sonucu bildirme
Doldurulmuş form sayfalarının (sayfa 2 ve 3) fotoğrafını ya da yazıya dökülmüş hâlini sohbete ver; başka bir şey gerekmez. **Onam kâğıdını gönderme.** Özet PR'ı birleşince kâğıt notları imha et, telefonundaki form fotoğraflarını sil. Sohbete verdiğin fotoğraflar oturum geçmişinde kalır; istemezsen formları yazıya dökerek ver. Veli onayını geri alırsa o çocuğun formlarını ve fotoğraflarını imha et ve sohbette söyle; özete katılmaz.

## 6. Kâğıdın ölçmedikleri
Zorluk eşikleri, cihaz sesi, süre, geri al. Kayıkta kaymayı sen yaptığın için Kayık Yolu'nun kararı ekranda (B2g) verilir. Yer değiştirmenin kâğıtta ayrı bir gösterimi yok; bu yüzden olduğundan zor görünebilir.

## 7. Yeniden üretme
Depo kökünden; `<klasör>` deponun dışında bir önizleme klasörüdür:
```bash
docs/deneme/uret.sh <klasör>
python3 docs/deneme/kagit_dogrula.py docs/deneme/bulmaca-koyu-kagit.html assets/images/items/hayvan
python3 docs/deneme/sayfa_denetle.py <klasör>
```

## 8. Kaynak
`img/*.jpg`, `assets/images/items/hayvan/*.png` dosyalarının 480 px'e küçültülmüş gri kopyalarıdır (Pillow, 2026-12); ayrı lisans kaydı gerekmez, kaynak görsellerin kaydı geçerlidir. `balik.png` ve `kelebek.png` `asset-requests/004-sayma-nesneleri.md` partisindendir; öbür sekizi `docs/assets/image-provenance.jsonl` dosyasında kayıtlıdır.
