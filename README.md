# FreeSlapMac 💥👋

MacBook'una vur, o da cevap versin! SlapMyMac uygulamasının ücretsiz, açık kaynaklı ve Apple Silicon özel versiyonu.

FreeSlapMac, MacBook'unuzun dahili ivmeölçerini (accelerometer) kullanarak fiziksel vuruşları (slap) algılar ve seçtiğiniz ses paketine göre tepki verir.

## Özellikler

- **Dahili İvmeölçer Desteği:** M1/M2/M3/M4 işlemcili Apple Silicon MacBook'lardaki dahili sensörü donanım seviyesinde okur.
- **Ayarlanabilir Hassasiyet:** Menü çubuğundan (👋) hassasiyet (Sensitivity) ayarını Ultra (hafif dokunuş) ile Low (sert vuruş) arasında değiştirebilirsiniz.
- **9 Farklı Ses Paketi:** Pain, Meme, Fart, Halo, WTF, Gentleman, Sexy, Yamete ve Creak. İstediğiniz paketi seçin, her vuruşta ilgili paketten rastgele bir ses çalsın.
- **Görsel Bildirim:** Her vuruşta ekranda ufak bir 💥 animasyonu belirir.
- **Gizlenebilir Pencere:** Ana pencereyi kapattığınızda uygulama menü çubuğuna (👋) saklanır ve arka planda çalışmaya devam eder.

## ✨ İndirme & Kurulum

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
> **Sistem Ayarları > Gizlilik ve Güvenlik > Girdi İzleme (System Settings > Privacy & Security > Input Monitoring)** böümüne gidin ve `FreeSlapMac` için izin verin. (Gerekirse uygulamayı yeniden başlatın).

## Geliştiriciler İçin (Build)

Projeyi kendi makinenizde derlemek istiyorsanız:

```bash
git clone git@github.com:muratersoy/SlapMyMacFree.git
cd SlapMyMacFree
bash build.sh
```

Derlenmiş uygulama `build/FreeSlapMac.app` klasörüne çıkacaktır.

## Sistem Gereksinimleri

- **İşletim Sistemi:** macOS 14.0 (Sonoma) veya daha yenisi
- **Donanım:** Sadece Apple Silicon (M1, M2, M3, M4) işlemcili MacBook'lar. Intel modellerinde çalışmaz (AppleSPU sensörü gerektirir).

## Yasal Uyarı

Bu uygulama sadece eğlence amaçlıdır. MacBook'unuza çok sert vurarak verebileceğiniz fiziksel zararlardan (ekran kırılması, menteşe hasarı vb.) geliştirici sorumlu tutulamaz. Hassasiyeti "Ultra" seviyesinde tutarak hafif dokunuşlarla kullanmanız tavsiye edilir. Lütfen bilgisayarınıza şefkat gösterin. 🥰
