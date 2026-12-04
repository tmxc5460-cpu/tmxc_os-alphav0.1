# TMXC OS alfa — telefon işletim sistemi (AArch64 · QEMU)

Sıfırdan yazılmış, **Android'den bağımsız** bir telefon işletim sistemi. Dikey ekran (540×960), dokunmatik tarzı arayüz;
şimdilik **fare = dokunmatik**, **klavye** ile de yazılır. Ekran görüntüleri `docs/screenshots/` içinde.

## Çalıştırma

**Android telefonda (Termux + sanal makine) denemek için: `TERMUX.md` dosyasına bakın.**

Gerekenler: **QEMU** (`qemu-system-aarch64`) ve **clang + lld (LLVM)** *veya* `aarch64-none-elf-gcc`.

```
# Linux / macOS / Git Bash          # Windows (cmd)
./build.sh                          build.bat
./run.sh                            run.bat
```

Çalıştırma komutu:
```
qemu-system-aarch64 -M virt -cpu cortex-a72 -m 512M -device ramfb \
  -device virtio-keyboard-device -device virtio-tablet-device -serial stdio -kernel build/tmxc_os.elf
```
`ramfb` ekran, `virtio-keyboard` klavye, `virtio-tablet` fare/dokunmatik içindir (fareyi "yakalamaya" gerek yok).
Pencere dikey ve uzundur; küçük ekranda QEMU'da *View → Zoom to Fit* kullanın. Ekran boyutu `src/hal.h` içindeki `SCREEN_W/H`'dan değişir.
Terminaldeki `[tmxc] ...` satırları açılış günlüğüdür; bir şey çalışmazsa önce oraya bakın.

## Ne var?

**Açılış animasyonu → Kurulum (7 adım) → Kilit ekranı → Ana ekran**

- **Açılış:** logo yok. Önce **"TMXC OS"** harf harf belirir, harfler **birleşip açık bir kilidin içine akar**, kilit **kapanır**, bir an kilitli kalır, sonra **açılır** ve sistem başlar.
- **Sistem kaydı (günlük):** çekirdek ve hizmetler ne yaptıklarını kaydeder: açılış, aygıtlar (ekran, giriş, modem), kurulum adımları, uygulama açma/kapama, kilit/PIN denemeleri, tema/klavye değişimi, bildirimler, modem olayları. Kayıtlar hem seri porta (terminal) hem **Kayıtlar** uygulamasına yazılır; seviyeye göre süzülür (Tümü / Uyarı+ / Hata), **Kaydet** ile `Documents/sistem.log` dosyasına yazılır.
- **Telefon + SIM:** gerçek **AT komutlarıyla modem sürücüsü** (SIM durumu, PIN, operatör, sinyal, ağ kaydı, arama yapma/cevaplama/kapatma, gelen arama ve SMS bildirimi). Durum çubuğunda operatör ve sinyal çubukları; modem/SIM yoksa "SIM yok". Ayrıntılar aşağıda.
- **Kurulum:** karşılama (çok dilli) · dil · klavye (Türkçe Q / US) · tarih-saat ve saat dilimi · hesap (ad + **PIN**) · görünüm · özet · kurulum.
- **Kilit ekranı:** saat, bildirimler, **yukarı kaydırarak** aç, **PIN tuş takımı** (fiziksel klavyedeki rakamlar da çalışır).
- **Ana ekran + dock**, alt gezinme çubuğu (◁ Geri · ○ Ana ekran · □ Son kullanılanlar, canlı önizlemeler), **bildirim paneli** (hızlı ayarlar, parlaklık, bildirimler), **ekran klavyesi** (Türkçe Q / US / sayısal).
- **Kamera:** piksel piksel canlı görüntü (4/8/16/32 piksel), 6 filtre (Normal, Gri, Sepya, Negatif, GameBoy, Termal), deklanşör, 3x3 ızgara, **galeri** ve fotoğraf görüntüleyici (silme dahil). Fotoğraflar `Pictures/IMG_xxx.pix` olarak 48×64 piksel sanatı biçiminde kaydedilir. **Not:** sanal makinede kamera donanımı olmadığı için görüntü kaynağı **"sanal kamera"** (canlı üretilen bir sahne) ve ekranda bu açıkça yazar; gerçek kamera sürücüsü gelince yalnızca `cam_source()` değişir.
- **Klavye (hızlı):** aynı karede gelen tüm dokunuşlar işlenir (hızlı yazarken harf kaçmaz), çift dokunuşla **Caps Lock**, boş alana ilk harf otomatik büyük, tuş önizleme balonu, hızlı tekrar (basılı tut), silme tuşunda hızlı tekrar. Fiziksel klavye de aynı anda çalışır.
- **Uygulamalar:** Telefon · Kamera · Dosyalar · Notlar · **Kayıtlar** · Hesap Makinesi · Paint · Yılan · Saat · Takvim · Ayarlar. İkonlar klasik telefon ikonları tarzında: açık gümüş kutu üzerinde kalın siyah piktogram; Material/Apple ilkelerine göre bu proje için sıfırdan çizildi.

**Kısayollar:** Esc = Geri · Win/Meta = Ana ekran · Alt+Tab = Son kullanılanlar · Alt+F4 = uygulamayı kapat.
Kurulumu hızlı geçmek için karşılama ekranında **"Kurulumu atla"**.

## SIM / Modem

TMXC OS modemle **virtio-console** (sanal seri port) üzerinden AT komutlarıyla konuşur. QEMU bu portu gerçek bir donanıma bağlayabilir:

- **Gerçek modem (USB GSM/LTE modem, SIM'li):** modemin AT portunu verin. Linux örneği:
  `qemu-system-aarch64 ... -chardev serial,id=modem,path=/dev/ttyUSB2 -device virtio-serial-device -device virtconsole,chardev=modem`
  Windows'ta `path=COM5` gibi. Gerçek bir telefon donanımında aynı AT katmanı modem UART'ına bağlanır.
- **Modem yoksa (deneme):** `./run_sim.sh` (Windows: `run_sim.bat`) QEMU'yu **sahte modemle** (`tools/fake_modem.py`) başlatır. Sahte modem terminalinde: `r` gelen arama, `s` SMS, `p` SIM PIN iste (doğru PIN 1234), `o` SIM çıkar/tak.
- Normal `run.sh` modem bağlamaz: durum çubuğunda **"SIM yok"** görünür, Telefon uygulaması aramayı reddeder.

**Önemli:** Sahte modem yalnızca arayüzü denemek içindir; gerçek şebeke/arama için gerçek modem ve SIM gerekir. Ses (mikrofon/hoparlör) henüz yok, aramada ses aktarılmaz.

## Telefon için yok olanlar (dürüst liste)

Sanal makinede varsayılan olarak **Wi-Fi, pil, kamera, sensör, ses ve gerçek dokunmatik** yoktur (SIM/modem yukarıdaki gibi bağlanabilir). Pil simgesi bu yüzden gösterilmez; sinyal çubukları yalnızca modem varsa çıkar.
Fare dokunmatik yerine geçer (dokun = tıkla, kaydır = sürükle). Dosyalar (fotoğraflar dahil) RAM diskte tutulur, kapatınca silinir (kurulum her açılışta yeniden başlar).

## Eski koddaki yanlışlar (neden baştan yazıldı)

Eski proje `legacy/` klasöründe duruyor (89 MB'lık `zipler/` ikili dosyaları hariç). Tespitler:

- **Çekirdek QEMU'da olmayan adreslere bağlanmıştı.** `virt` makinesinde RAM `0x40000000`'da başlar; eski kod `0x80000000` civarını kullanıyordu. Verdiğiniz loglardaki *prefetch/data abort* (`0x8006fff0` gibi) bundan geliyordu. Yeni çekirdek `0x40080000`'a bağlı.
- `bss`/yığın `--defsym` hileleriyle ayarlanmıştı; boot kodu düzgün bir EL2→EL1 geçişi, yığın ve bss temizliği yapmıyordu.
- **Hiç ekran sürücüsü yoktu** (sadece UART). Yeni sürüm QEMU `ramfb`'yi fw_cfg DMA ile yapılandırır.
- **Hiç giriş sürücüsü yoktu.** Yeni sürüm virtio-mmio (legacy + modern) üzerinden virtio-input klavye/tablet/fare okur.
- 140 `.c` dosyasının **133'ü derlenmiyordu** (eksik başlıklar, olmayan fonksiyonlar); `net/`, `security/`, `ui/` vb. çekirdeğe hiç bağlanmamıştı. `README` "build passing" diyordu ama derleme zinciri yoktu.
- `run.sh`/`run.bat` olmayan `make iso` hedefini çağırıyordu; `grub.cfg` x86 içindi, proje ise ARM.

## Mimari

Tek adres alanı, tek çekirdek, **kooperatif olay döngüsü** (MMU/önbellek kapalı, kesme yok, yoklama ile giriş). Uygulamalar çekirdek içinde çalışır;
kullanıcı modu / ön-alımlı çoklu görev / ağ / disk yok. Yazı tipi DejaVu (Bitstream Vera lisansı), `tools/genfont.py` ile gömülür.
Sonraki adımlar: MMU + önbellek, GIC + zamanlayıcı kesmesi, virtio-blk (kalıcı disk), EL0 süreçleri, virtio-net, virtio-gpu.

## Dizin
```
boot/boot.S, linker.ld   açılış, EL2->EL1, istisna vektörleri
src/hal_qemu.c           UART, RTC, fw_cfg+ramfb, virtio-input, DTB, PSCI güç
src/gfx.c ui.c osk.c     çizim motoru, arayüz bileşenleri + klavye düzenleri, ekran klavyesi
src/shell.c              açılış animasyonu, kurulum, kilit, ana ekran, son kullanılanlar, bildirim paneli
src/klog.c               sistem kaydı (günlük)
src/modem.c              AT modem/SIM hizmeti (virtio-console, hal_qemu.c içinde)
tools/fake_modem.py      sahte modem (deneme)
src/app_*.c apps.c       uygulamalar
host/ tools/host.sh      aynı arayüz kodunu x86'da çalıştırıp ekran görüntüsü üretir
legacy/                  eski proje
```
