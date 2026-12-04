# TMXC OS alfa - Android'de Termux ile sanal makinede çalıştırma

Telefonun kendi işletim sistemi **değişmez**. TMXC OS, Termux içinde QEMU ile sanal bir makinede çalışır;
ekranı bir **VNC görüntüleyici** uygulamasında görürsün. Ekran 540×960 dikey, telefon ekranına çok uygundur.

## 1) Hazırlık (bir kez)
1. **Termux'u F-Droid'den** kur (Play Store sürümü eski, paketleri kurmaz).
2. Bir **VNC görüntüleyici** kur: *bVNC* veya *RealVNC Viewer* (Play Store ya da F-Droid).
3. `TMXC_OS_alfa.zip` dosyasını telefona at (örn. İndirilenler klasörü).

## 2) Termux'ta komutlar
```
termux-setup-storage                       # depolama izni ver (Termux'a izin penceresi açılır)
pkg update && pkg upgrade
pkg install unzip
cd ~
unzip ~/storage/downloads/TMXC_OS_alfa.zip
cd TMXC_OS_alfa
chmod +x build.sh termux_run.sh
./termux_run.sh
```
`termux_run.sh` eksik paketleri (qemu, clang, lld, python) kendisi kurar, sistemi derler (`./build.sh`) ve QEMU'yu başlatır.
Paket adı farklıysa: `pkg search qemu` yazıp `qemu-system-aarch64...` paketini elle kur.

## 3) Ekrana bağlan
VNC uygulamasında yeni bağlantı: adres **`localhost`** (veya `127.0.0.1`), port **`5900`**, şifre yok.
- Dokunmatik modu seç ("touchscreen / direct touch"): **dokunma = fare tıklaması**, sürükleme = sürükle (kilidi yukarı kaydırma, kaydırma listeleri).
- Yazı için OS'un **kendi ekran klavyesini** kullan (Türkçe Q: ğ ü ş ı ö ç). Android klavyesi de çalışır ama Türkçe harfler VNC'den geçmeyebilir.

## 4) SIM / Telefon uygulamasını denemek
Telefonun gerçek SIM'i sanal makineye verilemez (Android bunu izin vermez). Arayüzü denemek için sahte modemle başlat:
```
./termux_run.sh sim
```
Sahte modem arka planda çalışır: Telefon uygulamasında arama yapabilir, Ayarlar > SIM ve mobil ağ'da operatör/sinyal görebilirsin.
Normal `./termux_run.sh` ile başlatırsan durum çubuğunda "SIM yok" yazar (dürüst durum).

## 4b) Kamera
Kamera uygulaması Termux/VNC üzerinde de çalışır ama görüntü kaynağı **sanal kamera**dır (telefonun gerçek kamerası sanal makineye verilemez). Piksel boyutu ve filtreyi değiştirip fotoğraf çekebilir, Galeri'den görebilirsin.

## 5) Kapatma ve ipuçları
- Çıkmak için Termux'ta **Ctrl+C** (ya da OS'ta güç menüsünden *Kapat*, sonra Ctrl+C).
- Sistem açılışta ~4 sn animasyon oynatır, sonra kurulum başlar. Kayıtlar uygulaması çalışırken olan her şeyi gösterir; aynı satırlar Termux'a da yazılır.
- Telefonda **KVM yok**, bu yüzden QEMU yazılımla (TCG) çalışır: biraz yavaş olabilir, telefon ısınabilir. Uygulamayı arka plana atınca Android Termux'u uyutabilir: `termux-wake-lock` betikte açılıyor, ayrıca bildirimden "Wake lock"u açık tut.
- Hata olursa Termux'taki `[ ... ] ... ` kayıt satırlarını bana gönder.
- Bilgisayarda derleyip sadece `build/tmxc_os.elf` dosyasını telefona atmak da olur: o zaman Termux'ta yalnızca `pkg install qemu-system-aarch64-headless` yeterli, `termux_run.sh` hazır ELF'i görünce derlemez.
