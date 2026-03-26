# FreeSlapMac 💥👋

*🇬🇧 English below | 🇹🇷 Türkçe aşağıda*

---

## 🇬🇧 English

Slap your MacBook. It talks back! A free, open-source, Apple Silicon-exclusive alternative to SlapMyMac.

FreeSlapMac uses your MacBook's built-in accelerometer to detect physical impacts (slaps) and plays a reaction sound from your chosen sound pack.

### Features

- **Built-in Accelerometer Support:** Reads the internal hardware sensor on Apple Silicon (M1/M2/M3/M4) MacBooks.
- **Adjustable Sensitivity:** Change the sensitivity from Ultra (light tap) to Low (hard slap) via the menu bar icon (👋).
- **9 Different Sound Packs:** Pain, Meme, Fart, Halo, WTF, Gentleman, Sexy, Yamete, and Creak. Choose a pack, and every slap plays a random sound from it.
- **Visual Notification:** A small 💥 animation appears on your screen with every slap.
- **Background Mode:** Closing the main window hides the app to your menu bar (👋) while it continues running in the background.

### ✨ Download & Install

If you don't want to compile from source, you can download the ready-to-use version:

👉 **[Download FreeSlapMac.zip](FreeSlapMac.zip)**

**Installation Steps:**

1. Download and extract `FreeSlapMac.zip` from the link above.
2. Move `FreeSlapMac.app` to your **Applications** folder.
3. MacOS may prevent unsigned open-source applications from running. To bypass Gatekeeper and allow the app to run, open Terminal and execute:
   ```bash
   xattr -cr /Applications/FreeSlapMac.app
   ```
4. Right-click the app and select **Open** for the first launch (click Open again on the warning prompt).

> ⚠️ **Important:** The app requires **Input Monitoring** permission to read accelerometer data. If you see a "⚠️ Accelerometer not found" error:
> Go to **System Settings > Privacy & Security > Input Monitoring** and allow `FreeSlapMac`. (Restart the app if necessary).

### For Developers (Build)

To compile the project on your machine:

```bash
git clone git@github.com:muratersoy/SlapMyMacFree.git
cd SlapMyMacFree
bash build.sh
```
The compiled app will be placed in `build/FreeSlapMac.app`.

### System Requirements

- **OS:** macOS 14.0 (Sonoma) or newer
- **Hardware:** Apple Silicon (M1, M2, M3, M4) MacBooks ONLY. Intel models are not supported (requires the AppleSPU sensor).

### Disclaimer

This application is for entertainment purposes only. The developer is not responsible for any physical damage (screen cracks, hinge damage, etc.) caused by hitting your MacBook too hard. We recommend keeping the sensitivity at "Ultra" and using light taps. Please be gentle with your computer. 🥰

---

## 🇹🇷 Türkçe

MacBook'una vur, o da cevap versin! SlapMyMac uygulamasının ücretsiz, açık kaynaklı ve Apple Silicon özel versiyonu.

FreeSlapMac, MacBook'unuzun dahili ivmeölçerini (accelerometer) kullanarak fiziksel vuruşları (slap) algılar ve seçtiğiniz ses paketine göre tepki verir.

### Özellikler

- **Dahili İvmeölçer Desteği:** M1/M2/M3/M4 işlemcili Apple Silicon MacBook'lardaki dahili sensörü donanım seviyesinde okur.
- **Ayarlanabilir Hassasiyet:** Menü çubuğundan (👋) hassasiyet (Sensitivity) ayarını Ultra (hafif dokunuş) ile Low (sert vuruş) arasında değiştirebilirsiniz.
- **9 Farklı Ses Paketi:** Pain, Meme, Fart, Halo, WTF, Gentleman, Sexy, Yamete ve Creak. İstediğiniz paketi seçin, her vuruşta ilgili paketten rastgele bir ses çalsın.
- **Görsel Bildirim:** Her vuruşta ekranda ufak bir 💥 animasyonu belirir.
- **Gizlenebilir Pencere:** Ana pencereyi kapattığınızda uygulama menü çubuğuna (👋) saklanır ve arka planda çalışmaya devam eder.

### ✨ İndirme & Kurulum

Bu projeyi koddan derlemekle uğraşmak istemiyorsanız, hazır derlenmiş versiyonu indirebilirsiniz:

👉 **[FreeSlapMac.zip'i İndir](FreeSlapMac.zip)**

**Kurulum Adımları:**

1. Yukarıdaki bağlantıdan `FreeSlapMac.zip` dosyasını indirin ve zipten çıkarın.
2. `FreeSlapMac.app` uygulamasını **Applications (Uygulamalar)** klasörüne taşıyın.
3. MacOS, internetten indirilen ve geliştirici imzası olmayan (açık kaynaklı) uygulamaları güvenlik nedeniyle çalıştırmayabilir. Gatekeeper hatasını geçmek ve uygulamanın çalışabilmesini sağlamak için Terminal'i açıp şu komutu çalıştırın:
   ```bash
   xattr -cr /Applications/FreeSlapMac.app
   ```
4. Uygulamaya sağ tıklayıp **Aç (Open)** diyerek ilk çalıştırmayı yapın (karşınıza çıkan uyarıda tekrar Aç'a tıklayın).

> ⚠️ **Önemli:** İvmeölçer verisini okuyabilmek için uygulamanın **Input Monitoring (Girdi İzleme)** iznine ihtiyacı vardır. Uygulamayı açtığınızda ekranda "⚠️ Accelerometer bulunamadı" hatası görürseniz:
> **Sistem Ayarları > Gizlilik ve Güvenlik > Girdi İzleme (System Settings > Privacy & Security > Input Monitoring)** bölümüne gidin ve `FreeSlapMac` için izin verin. (Gerekirse uygulamayı yeniden başlatın).

### Geliştiriciler İçin (Build)

Projeyi kendi makinenizde derlemek istiyorsanız:

```bash
git clone git@github.com:muratersoy/SlapMyMacFree.git
cd SlapMyMacFree
bash build.sh
```

Derlenmiş uygulama `build/FreeSlapMac.app` klasörüne çıkacaktır.

### Sistem Gereksinimleri

- **İşletim Sistemi:** macOS 14.0 (Sonoma) veya daha yenisi
- **Donanım:** Sadece Apple Silicon (M1, M2, M3, M4) işlemcili MacBook'lar. Intel modellerinde çalışmaz (AppleSPU sensörü gerektirir).

### Yasal Uyarı

Bu uygulama sadece eğlence amaçlıdır. MacBook'unuza çok sert vurarak verebileceğiniz fiziksel zararlardan (ekran kırılması, menteşe hasarı vb.) geliştirici sorumlu tutulamaz. Hassasiyeti "Ultra" seviyesinde tutarak hafif dokunuşlarla kullanmanız tavsiye edilir. Lütfen bilgisayarınıza şefkat gösterin. 🥰
