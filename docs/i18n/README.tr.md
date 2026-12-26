<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Jailbreak yapılmış iPhone ve iPad'leri bilinen birçok iOS açığına karşı korur.</b><br>Açık kaynak, rootless jailbreak'ler için. iOS'in veya jailbreak'in hiçbir dosyası değiştirilmez.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <b>Türkçe</b> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Ayarlar'da Hisn"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Size Özel Ayarlar"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Koruma Düzeyi"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Güvenlik Açığı Raporu"></picture>
</p>

Jailbreak yapılmış bir telefon genellikle eski bir iOS sürümünde kalır; bu yüzden Apple'ın sonradan düzelttiği açıklar telefonda açık kalır. Hisn bunların onlarcasını kapatır, çok daha fazlasının kullanılmasını zorlaştırır: web sayfalarında, mesajlarda, resimlerde ve bağlantılarda. Arka planda sürekli çalışan bir şey yoktur.

> **Hisn, iOS güncellemesinin yerini tutmaz.** Bilinen açıkların çoğu, özellikle çekirdektekiler, jailbreak ile düzeltilemez. Hisn her CVE için işe yarayıp yaramadığını açıkça söyler.

## Neleri kapsar

| iOS | İşlemciler |
|---|---|
| **15.0 ile 17.3.1 arası** | tümü |
| **17.4 ile 18.7.1 arası** | A13'e kadar |
| **26.0 ile 26.0.1 arası** | A12 ve A13 |

Bunlar Dopamine 3'ün desteklediği sürümlerdir. iOS 16.5 yüklü bir iPhone 14'te sınandı; diğer sürümler için Apple'ın yayımladığı kaynakları karşılaştırdık. [Sürümünüzde neler çalışır](../VERSIONS.md)

| Açıkların kaydedildiği yıl | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Tümü |
|---|---|---|---|---|---|---|---|
| Veritabanındaki CVE'ler | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Yardımınıza ihtiyacımız var

Hisn şimdiye kadar yalnızca tek bir aygıtta çalıştı. En çok iPad'lerden, A8 ile A11 arası işlemcilerden ve iOS 15.0-15.3, 17, 18 ve 26 sürümlerinden rapor gerekiyor. [En çok aranan raporlar](../VERSIONS.md#most-wanted-reports)

1. Safari'de bir web sitesi açın, Mesajlar uygulamasını da açın. Ardından **Ayarlar → Hisn → Hisn'e Katkıda Bulun** sayfasını açın. Birkaç saniye içinde sürümünüzde nelerin çalıştığını görürsünüz.
2. Metni okuyun. Hisn kendiliğinden hiçbir şey göndermez. Metinde aygıtınızın modeli, iOS sürümü ve Hisn ayarları yer alır; uygulamalar, hesaplar ve dosyalar yer almaz.
3. **GitHub'da Devam Et** düğmesine dokunun. GitHub hesabınız yoksa **Kopyala veya Paylaş** düğmesine dokunup metni X'te [@yousef_dev921](https://x.com/yousef_dev921) hesabına gönderin.

İki farklı kişiden gelen sorunsuz iki rapor, bir sürümü bir işlemci türü için doğrular.

[Bir CVE'yi düzeltin veya ekleyin](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Sorun bildirin](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Düzeltme ekleyin](../ADDING_A_FIX.md)

## Dört düzey

| | 1 Dengeli | 2 Güçlendirilmiş | 3 Güçlü | 4 En Yüksek |
|---|---|---|---|---|
| **Ne fark edersiniz** | Sıradan sitelerde hiçbir şey | Az kullanılan site özellikleri durur, yavaşlama olmaz | Web uygulamaları yaklaşık üçte bir yavaşlar | Web siteleri daha sade görünür |
| **Kapatıldı** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Onarıldı** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Zorlaştırıldı** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Gerçek saldırılarda kullanılan: kapatılan + onarılan + zorlaştırılan | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Sınanan 24 web özelliğinden çalışanlar | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (Hisn olmadan: 15.4)¹ | 15.4 | 1. düzeydeki gibi² | 10.5 | 8.8 |

Sayılar iOS 16.5 içindir. Bu sürümde bilinen <!--16.5:open-->1639<!----> CVE'nin düzeltmesi yoktur, bunların <!--16.5:xopen-->37<!----> tanesi gerçek saldırılarda kullanıldı. **Kapatıldı:** saldırı açığa ulaşamaz. **Onarıldı:** Hisn hatanın kendisini uygulamalarda, web sayfalarında ve erişebildiği sistem hizmetlerinde düzeltir; diğerlerinde hata kalır. **Zorlaştırıldı:** saldırı ihtiyaç duyduğu bir şeyi kaybeder ancak başka bir yol bulabilir. **[Her düzeyde her CVE ve değerlendirmenin dayanağı](../COVERAGE.md)**

Bu açıklar gerçek saldırılarda kullanıldı. Hisn bunları, bulundukları iOS sürümlerinin çoğunda kapatır veya onarır; hangilerinin sizin sürümünüzü ilgilendirdiğini Ayarlar'daki **Güvenlik Açığı Raporu** gösterir.

| Gerçek saldırılarda kullanılan | CVE |
|---|---|
| **Kapatıldı** 1. düzeyden itibaren | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Kapatıldı** 3. düzeyden itibaren | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Kapatıldı** 4. düzeyde | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Onarıldı** her düzeyde | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Her düzey ne yapar</summary>

| Düzey | Ekledikleri | Kaybettikleriniz |
|---|---|---|
| **1 Dengeli** | iOS'in kendisindeki açıklar için düzeltmeler: sunucu sertifikaları, sıkıştırılmış web verileri, harflerin çizimi, web animasyonları, yedekler, yeniden gönderilen iMessage mesajları, kilitli telefonda USB. Safari'de, Mail'de ve mesajlaşma uygulamalarında yalnızca yaygın resim biçimleri (iOS 17.1'e kadar). WebP, TIFF ve DNG resimleri iOS açmadan önce denetlenir. Web sayfaları donanıma doğrudan erişimi ve iyileştirici JavaScript derleyicilerini kaybeder | Web sayfalarındaki ağır hesaplamalar 2 ila 10 kat yavaşlar. Web sayfalarında resim olarak gösterilen PDF dosyaları, iMessage'da Cüzdan kartlarının otomatik önizlemeleri ve XSLT |
| **2 Güçlendirilmiş** | WebGL ve WebGPU yok, Web Audio yok, az kullanılan web özellikleri yok, 3D model önizlemesi yok, bilgisayardaki yedekten geri yükleme yok, AirDrop her dosyadan önce sorar | Bazı 3D oyunlar ve haritalar, web sitelerindeki ses araçları ve klasör yükleme, bazı tarayıcı aramalarında uçtan uca şifreleme. Siz izin verene kadar bilgisayardan geri yükleme; yedekleme yine çalışır. Kendi aygıtlarınızdan gelen AirDrop dosyaları için bir dokunuş |
| **3 Güçlü** | Hiçbir JavaScript derleyicisi yok, WebAssembly yok | Ağır hesaplamalar 4 ila 50 kat yavaşlar, birkaç web uygulaması çalışmaz |
| **4 En Yüksek** | Web sayfaları için Apple Kilit Modu (iOS 16 veya sonrası), WebRTC yok. Telefon kilitliyken Siri, Bugün Görüntüsü ve Arama kapalıdır | Tarayıcıdan yapılan sesli ve görüntülü aramalar, web yazı tipleri, çevrimdışı saklama ve dosyanızı okuyan yüklemeler. Bazı modern siteler eksik kalır. Bazı hesaplamalar 100 kata kadar yavaşlar |

</details>

¹ Apple'ın Kilit Modu'nda çalışmayan web bileşenleriyle yapılmış bölümleri olmadan. ² 2. düzeyde ölçülmedi; bu düzey 1. düzeyle aynı derleyicileri kullanır.

**Size Özel Ayarlar** en fazla on basit soru sorar, örneğin tarayıcıda görüntülü arama yapıp yapmadığınızı, ve ayarları yanıtlarınıza göre seçer. Her korumanın **İleri Düzey** altında kendi anahtarı da vardır.

## Yükleme

1. `.deb` dosyasını [Releases](https://github.com/Yousef-Dev921/Hisn/releases) sayfasından indirip Sileo veya Zebra'da açın ya da root olarak `dpkg -i` komutunu çalıştırın.
2. Sistem hizmetlerinin de düzeltmeleri alması için jailbreak uygulamanızda bir kez **Userspace'i Yeniden Başlat** düğmesine dokunun.
3. **Ayarlar → Hisn** sayfasını açın ve soruları yanıtlayın ya da atlayın.

Sayfalar telefonunuzun dilini izler (16 dil). Bir değişiklikten sonra Hisn, arka planda duraklatılmış uygulamaları kapatmayı önerir; böylece açtığınızda yeni ayarlarla başlarlar. Kullandığınız uygulamalara asla dokunulmaz. Ancak duraklatılmış bir uygulamada kaydetmediğiniz veya göndermediğiniz metinler kaybolabilir.

Bir site veya uygulama düzgün çalışmazsa önce daha düşük bir düzey seçin. `hisnctl disable` bundan sonra açtığınız tüm uygulamalar için Hisn'i kapatır. Hisn başlatılırken kendisi üç kez çökerse kendini kapatır ve Ayarlar bunu size bildirir.

## Neleri yapamaz

- Çekirdekteki, sürücülerdeki veya çoğu sistem hizmetindeki açıkları düzeltemez. [Dopamine ve TrollStore'un kendilerinin kullandığı açıklar](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves) da buna dahildir.
- Telefonu zaten denetimine almış bir saldırganı durduramaz.
- Apple'ın UIWebView bileşenini hâlâ kullanan az sayıdaki eski uygulamada web sayfalarını, bir uygulamanın kendisiyle getirdiği resim çözücüleri ya da telefon güvenli moddayken veya yeniden başlatıldıktan sonra siz jailbreak'i tekrar etkinleştirene kadar herhangi bir şeyi koruyamaz.
- iOS'in iMessage mesajlarını okuduğu yalıtılmış süreç olan BlastDoor'un içinde çalışamaz.
- Bir telefonun temiz olduğunu kanıtlayamaz. Güvenlik denetimi yalnızca bilinen casus yazılımların yayımlanmış izlerini arar.

Sınırlara bir örnek: iOS 16.2 ile 16.5.1 arasında Coruna casus yazılım kiti CVE-2023-43000 üzerinden giriyordu. Hisn bunu 3. düzeyden itibaren zorlaştırır ama kapatmaz.

Sınamalarda gerçek bir istismar kodu kullanılmadı: “kapatıldı”, hatalı kodu içeren özelliğin ortadan kalktığı veya zararlı verinin reddedildiği, “onarıldı” ise düzeltilmiş kodun yerinde olduğu anlamına gelir. “Düzeltme yok”, açığın kanıtlandığı anlamına gelmez, çünkü Apple bir açığın ne zaman ortaya çıktığını söylemez. [Neler, nasıl sınandı](../TESTING.md)

<details><summary><b>Komut satırı</b></summary>

```
hisnctl status            ayarlar ve yüklü parçalar
hisnctl level 1|2|3|4     düzey seçer
hisnctl verify            Hisn açık uygulamalarda gerçekten etkin mi?
hisnctl restart           hâlâ eski ayarları kullanan duraklatılmış uygulamaları kapatır
hisnctl report            bu iOS sürümünde neyin çalıştığı, gönderilecek metin olarak
hisnctl audit             iOS sürümünüzün düzeltmediği bilinen CVE'ler
hisnctl scan              bilinen saldırıların izlerini arar (hiçbir şeyi değiştirmez)
hisnctl check FILE        bir WebP, TIFF veya DNG resmini ya da yazı tipini açmadan önce denetler
hisnctl harden --check    riskli dosya izinleri ve SSH ayarları
hisnctl disable | enable  her şeyi kapatır veya açar
```

`status`, `audit` ve `check` root olmadan çalışır; diğer komutlar root (`sudo`) gerektirir. `--json` ile çoğu komut makinece okunabilir çıktı verir.

</details>

## Derleme ve katkı

Xcode yüklü bir Mac, `~/theos` içinde [Theos](https://theos.dev), `brew install ldid xz` ve `~/theos/sdks` içinde [theos/sdks](https://github.com/theos/sdks) deposundan `iPhoneOS16.5.sdk` gerekir. Ardından `make package FINALPACKAGE=1` komutunu çalıştırın. `make test` için yalnızca Xcode yeterlidir; bir Mac'in yapabileceği tüm testleri çalıştırır.

[Katkıda bulunma](../../CONTRIBUTING.md) · [Düzeltme ekleme](../ADDING_A_FIX.md) · [Güvenlik sorunu bildirme](../../SECURITY.md) · [Hisn nasıl çalışır ve neden](../DESIGN.md) · [CVE veritabanı](../../db/README.md) · [Değişiklikler](../../CHANGELOG.md)

MIT lisansı; Google'ın `fixes/brotli` içindeki brotli çözücüsü için de geçerlidir. Veriler: Apple güvenlik duyuruları, WebKit commit'leri, CISA'nın istismar edilen açıklar listesi ve Google'ın Coruna ile DarkSword raporları.

<p align="center">Geliştirici: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Suudi Arabistan'da ❤️ ile Yapıldı</sub></p>
