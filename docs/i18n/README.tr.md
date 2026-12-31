<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Rootless jailbreak'ler için bir güvenlik tweak'i:<br>bilinen iOS açıkları için yamalar ve risk azaltıcı önlemler.</b><br>iPhone ve iPad · iOS 15.0 - 18.7.1 ve 26.0 - 26.0.1</p>
<p align="center"><a href="#yükleme"><b>Yükle</b></a> · <a href="#özellikler">Özellikler</a> · <a href="#koruma-düzeyleri">Koruma düzeyleri</a> · <a href="#sınırlamalar">Sınırlamalar</a> · <a href="../COVERAGE.md">CVE listesi</a> · <a href="#belgeler">Belgeler</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <b>Türkçe</b> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

Jailbreak yapılmış aygıtlar genellikle eski bir iOS sürümünde kalır; Apple'ın sonradan düzelttiği güvenlik açıkları bu sürümde açık kalmaya devam eder. Hisn, iOS'in güvenilmeyen verileri işleyen bölümlerini korur: WebKit, görüntü çözme, iMessage, TLS, AirDrop ve yedekler.

Desteklenen tüm iOS sürümleri ve koruma düzeylerinin toplamında Hisn'in kapsadığı CVE sayıları:

<div align="center">

| Kapsanan CVE'ler | Engellenen veya yamalanan | Kapsanan ve gerçek saldırılarda kullanılan |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

Kapsanan CVE'lerden engellenmeyen ve yamalanmayanların istismarı zorlaştırılır.

Hisn'in yalnızca bir özelliği veya derleyiciyi kapattığı ve bunun bir CVE'yi etkilediğini hiçbir şeyin göstermediği durum genel sıkılaştırmadır: bu, kapsama sayılmaz.

> [!IMPORTANT]
> Hisn, iOS güncellemelerinin yerini tutmaz. Çekirdek açıkları ve sistem hizmetlerindeki hataların çoğu bir tweak ile düzeltilemez.

## Özellikler

Normal kullanımda fark edilir bir değişikliğin olmadığı düzeyden, web sayfaları için Apple Kilit Modu'nu kullanan düzeye kadar dört koruma düzeyi. Her korumanın kendi anahtarı da vardır.

| Alan | Hisn ne yapar |
|---|---|
| **WebKit sıkılaştırması** | Optimizasyon yapan JIT derleyicileri her düzeyde kapalıdır, JIT 3. düzeyden itibaren tamamen kapalıdır; WebGL, Web Audio, WebRTC, XSLT ve diğer özellikler düzeye bağlı olarak kapalıdır |
| **Yamalar** | Apple kitaplıklarındaki güvenlik açıkları için bellekte uygulanan yamalar, örneğin TLS sertifikaları (CVE-2026-114015), Brotli (CVE-2026-111497), yazı tipi işleme (CVE-2026-86950) ve iMessage (CVE-2025-43200). Bunlardan yalnızca TLS yaması yamalanmış sayılır; diğerleri zorlaştırılmış sayılır ve iMessage yaması, Apple'ın düzeltmesine ilişkin dışarıdan yapılmış bir analize dayanır. |
| **Görüntüler** | Web sayfalarında, Mail'de, Mesajlar'da, WhatsApp'ta, Telegram'da ve Signal'de WebP, TIFF ve DNG dosyaları, iOS bunları çözmeden önce denetlenir. iOS 17.1'e kadar buralarda yalnızca yaygın görüntü biçimleri açılır |
| **Güvenlik Açığı Raporu** | Apple güvenlik duyurularındaki <!--total-->2205<!----> CVE'yi (çoğu 2021 ve sonrasından) içeren bir veritabanına göre, iOS sürümünüzde düzeltilmemiş her CVE'nin durumunu gösteren bir rapor |
| **Güvenlik Taraması** | Coruna exploit kitinin ve DarkSword exploit zincirinin yayımlanmış izlerini, varsayılan parolaları, SSH ayarlarını ve dosya izinlerini denetleyen bir tarama |

- Sürekli çalışan bir daemon yoktur ve iOS sistem dosyaları değiştirilmez.
- Jailbreak dosyalarının sahibi ve izinleri yalnızca `sudo hisnctl harden --fix` komutunu çalıştırırsanız değişir (`--undo` bunları geri yükler).
- Bazı korumalar Apple'ın kendi iOS ayarlarını değiştirir; Hisn'i kaldırdığınızda bu ayarlar eski hâline döner.
- 1. düzeyin Speedometer 3.0 puanı, Hisn olmayan bir aygıtınkiyle aynıdır.
- 16 dilde ayarlar ve komut satırı için `hisnctl`.

## Desteklenen sürümler

| iOS | İşlemciler |
|---|---|
| 15.0 ile 17.3.1 arası | tümü |
| 17.4 ile 18.7.1 arası | A13'e kadar |
| 26.0 ile 26.0.1 arası | A12 ve A13 |

Bunlar Dopamine 3'ün desteklediği sürümlerdir. Hisn, iOS 16.5 ve Dopamine 3.0.13 yüklü bir iPhone 14'te test edildi; palera1n (rootless) ve RootHide gibi diğer jailbreak'ler test edilmedi. Diğer sürümlerin desteği, Apple'ın yayımladığı WebKit kaynak koduna ve SDK'lara dayanır; [her sürümde nelerin çalışmasının beklendiğine](../VERSIONS.md) bakın.

## Yükleme

Hisn, ElleKit ve PreferenceLoader bulunan bir rootless jailbreak gerektirir.

1. `.deb` dosyasını [en son sürümden](https://github.com/Yousef-Dev921/Hisn/releases/latest) indirip Sileo veya Zebra ile yükleyin ya da root olarak `dpkg -i` komutunu çalıştırın.
2. Çalışmakta olan sistem hizmetlerinin de yamalanması için jailbreak uygulamanızda **Userspace'i Yeniden Başlat** düğmesine dokunun.
3. **Ayarlar → Hisn** sayfasını açıp bir düzey seçin veya **Hızlı Kurulum** en fazla 10 soruyla ayarları sizin için seçsin.

Bir değişiklikten sonra açık uygulamaların yeniden açılması gerekir. Hisn, arka planda askıya alınmış uygulamaları sizin için kapatabilir.

### Sorun giderme

- Bir site veya uygulama çalışmazsa daha düşük bir düzey seçin veya **İleri Düzey** altında tek bir korumayı kapatın.
- `sudo hisnctl disable` Hisn'i kapatır; zaten açık olan uygulamalar ise yeniden açılana kadar Hisn'i kullanmaya devam eder.
- Hisn'in yüklenmesi 24 saat içinde üç çökmeye yol açarsa Hisn kendini kapatır.
- WhatsApp, Telegram ve Signal dışındaki App Store uygulamalarının ve sideload ile yüklenen uygulamaların çökmeleri sayılmaz; böylece bir uygulama korumayı kapatamaz. Bu uygulamalardan biri açılmaz olursa **Ayarlar → Hisn** sayfasında **Koruma** anahtarını kapatın veya `sudo hisnctl disable` komutunu çalıştırın.

### Kaldırma

Hisn'i Sileo veya Zebra ile kaldırın, sonra userspace'i yeniden başlatın. Kaldırma işlemi, Hisn'in değiştirdiği iOS ayarlarını da eski hâline getirir. `hisnctl harden --fix` komutunu çalıştırdıysanız ve eski dosya izinlerini geri istiyorsanız, Hisn'i kaldırmadan önce `sudo hisnctl harden --undo` komutunu çalıştırın.

> [!WARNING]
> Jailbreak'i kaldırmadan önce Hisn'i kaldırın. Aksi halde 4. düzeyde web sayfaları için Kilit Modu açık, Kilitli Ekran'da Siri, Bugün Görüntüsü ve Arama kapalı kalır; 2. düzeyden itibaren de AirDrop her dosyadan önce sormaya devam eder.

## Koruma düzeyleri

| | 1 Dengeli | 2 Güçlendirilmiş | 3 Yüksek | 4 En Yüksek |
|---|---|---|---|---|
| Fark edilir değişiklik | Normal sitelerde yok | Sitelerde 3D ve ses araçları kapalı, AirDrop her zaman sorar, bilgisayardan geri yükleme yok | Web uygulamaları yaklaşık %30 daha yavaş | Web siteleri daha sade görünür |
| Engellenen CVE'ler | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| Yamalanan CVE'ler | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| İstismarı zorlaştırılan CVE'ler | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Gerçek saldırılarda kullanılan: engellenen + yamalanan + zorlaştırılan | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| Yalnızca genel sıkılaştırma olan CVE'ler (sayılmaz) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Test edilen 24 web özelliğinden çalışanlar | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (Hisn olmadan 15.4)¹ | 15.4 | 1. düzeyle aynı JIT | 10.5 | 8.8 |

Sayılar iOS 16.5 içindir. Bu sürümde bilinen <!--16.5:open-->1642<!----> CVE için Apple'ın düzeltmesi yoktur; bunların <!--16.5:xopen-->38<!----> tanesi gerçek saldırılarda kullanıldı.

¹ Kilit Modu'nda çalışmayan web bileşenlerini kullanan alt testler hariç.

<details><summary><b>Her düzeyin değiştirdikleri</b></summary>

| Düzey | Koruma | Dezavantajlar |
|---|---|---|
| 1 Dengeli | Tüm yamalar. Optimizasyon yapan JIT derleyicileri kapalı. Yalnızca yaygın görüntü biçimleri (iOS 17.1'e kadar); WebP, TIFF ve DNG denetlenir. Web sayfaları için IOKit erişimi yok (iOS 16 ve sonrası). XSLT yok | Web sayfalarındaki ağır hesaplamalar 2 ila 10 kat yavaşlar. Web sayfalarında görüntü olarak kullanılan PDF dosyaları gösterilmez (iOS 16 ve sonrası); iMessage'da Cüzdan kartları, saat kadranları ve siparişler için otomatik önizleme yok. Bazı eski XML sayfaları biçimlendirmesini kaybeder (XSLT) |
| 2 Güçlendirilmiş | WebGL, WebGPU, Web Audio ve az kullanılan web özellikleri kapalı. USDZ ve Reality 3D dosyalarının önizlemesi yok. Bilgisayardaki yedekten geri yükleme yok. AirDrop her dosyadan önce sorar | Web sitelerindeki bazı 3D oyunlar, haritalar, ses araçları ve klasör yüklemeleri çalışmaz; tarayıcıdaki bazı görüşmelerde uçtan uca şifreleme yoktur. Geri yüklemeye önce izin verilmesi gerekir; yedekleme yine çalışır |
| 3 Yüksek | JIT ve WebAssembly kapalı | Ağır hesaplamalar 4 ila 50 kat yavaşlar ve birkaç web uygulaması çalışmaz |
| 4 En Yüksek | Web sayfaları için Apple Kilit Modu (iOS 16 ve sonrası). WebRTC kapalı. Aygıt kilitliyken Siri, Bugün Görüntüsü ve Arama yok | Tarayıcıda görüşme, web yazı tiplerinin çoğu ve çevrimdışı depolama yok; bazı dosya yüklemeleri çalışmaz. Matematik formülleri düz metin olarak gösterilir, daha az kullanılan video ve görüntü biçimleri yüklenmez. Bazı modern siteler eksik görünür. Bazı hesaplamalar 100 kata kadar yavaşlar |

</details>

### Durumların anlamı

| Durum | Anlamı |
|---|---|
| Engellendi | Güvenlik açığı bulunan koda Hisn'in kapsadığı saldırı yolundan ulaşılamaz veya bozuk veriler oraya ulaşmadan reddedilir |
| Yamalandı | Hisn hatayı uygulamalarda, web sayfalarında ve çoğu sistem hizmetinde bellekte düzeltir. Tweak yüklemeyen hizmetler savunmasız kalır |
| Zorlaştırıldı | Saldırmak daha zordur, ancak hata düzeltilmemiştir. Hisn hataya giden bir yolu kapatır veya ona yönelik bir saldırının ihtiyaç duyduğu bir şeyi kaldırır ve bu CVE hakkında bilinen bir şey, bunun önemli olduğunu gösterir. Saldırı yine de başarılı olabilir |
| Genel sıkılaştırma | Hisn bir özelliği veya derleyiciyi kapatmıştır, ancak bunun bu hata için herhangi bir fark yarattığını gösteren hiçbir şey yoktur. Zorlaştırılmış veya kapsanan sayılmaz: CVE'yi açık kabul edin |

Bileşenleri kapatmak, bunlardaki henüz herkese açıklanmamış hatalara karşı da koruyabilir. [CVE listesi](../COVERAGE.md), Hisn'in kapsadığı veya tespit edebildiği her CVE'yi her düzeydeki durumu ve dayanağıyla birlikte, ayrıca gerçek saldırılarda kullanılıp iOS 16.5'te kapsamadığı CVE'leri listeler. `hisnctl audit --all`, iOS sürümünüzde düzeltilmemiş tüm CVE'leri listeler. [NOT_COVERED.md](../NOT_COVERED.md), Hisn'in hiçbir iOS sürümünde kapsamadığı CVE'leri listeler; yalnızca bazı sürümlerde kapsadıkları listede yoktur.

<details><summary><b>Desteklenen sürümlerin toplamında en çok CVE'nin kapsandığı iOS bölümleri</b></summary>

*Apple çoğunlukla yalnızca "WebKit" der; burada adı geçen özellikleri Hisn düzeltmelerden çıkarmıştır, Apple'ın açıklaması değildir.*

<!--parts-->

| Bileşen | Koruma (Düzey) | CVE |
|---|---|---|
| **İyileştirici JIT Derleyicileri**<br>Web sitelerinin sık kullanılan kodunu çok hızlı makine koduna dönüştürür. | JavaScript JIT: Yalnızca Baseline (1) | Engellendi: 57, Zorlaştırıldı: 2 |
| **WebAssembly**<br>Web sitelerinde derlenmiş kodu yüksek hızda çalıştırır, örneğin oyunlarda. | JavaScript JIT: Kapalı (3) | Engellendi: 32 |
| **WebGL**<br>Web sitelerinde 3D grafikler çizer, örneğin oyunlarda ve haritalarda. | Kapatılan: 3D Grafikler (2)<br>WebGL Renk Uzayı (1)<br>Web Sayfaları İçin Kilit Modu (4) | Engellendi: 11, Zorlaştırıldı: 3 |
| **Siri**<br>Sesli istekleri dinler, soruları yanıtlar ve uygulamaları kontrol eder. | Kilitliyken Siri ve Bugün Görüntüsü Yok (4) | Zorlaştırıldı: 13 |
| **Web Audio**<br>Web sitelerinde ses oluşturur ve değiştirir, örneğin oyunlarda ve müzik araçlarında. | Kapatılan: Ses İşleme (2) | Engellendi: 9 |
| **XSLT**<br>XML sayfalarını biçimlendirir, örneğin eski web sitelerinde ve bazı RSS akışlarında. | Kapatılan: Biçimlendirilmiş XML Sayfaları (1) | Engellendi: 7, Zorlaştırıldı: 1 |
| **WebGPU**<br>Web sitelerinin 3D grafikler ve hesaplamalar için grafik çipini kullanmasını sağlar. | Kapatılan: 3D Grafikler (2) | Engellendi: 7 |
| **WebRTC**<br>Tarayıcıda sesli ve görüntülü görüşme yapılmasını sağlar. | Kapatılan: Tarayıcıda Görüşmeler (4)<br>Kapatılan: Az Kullanılan Web Özellikleri (2) | Engellendi: 5, Zorlaştırıldı: 1 |

<!--/parts-->

</details>

<details><summary><b>Gerçek saldırılarda kullanılan ve Hisn'in engellediği veya yamaladığı CVE'ler</b></summary>

Desteklenen sürümlerde. Sizin sürümünüzü etkileyenleri Ayarlar'daki **Güvenlik Açığı Raporu** gösterir.

| Durum | CVE |
|---|---|
| 1. düzeyden itibaren engellendi | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| 3. düzeyden itibaren engellendi | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| 4. düzeyde engellendi | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Her düzeyde yamalandı | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Sınırlamalar

- Çekirdekteki, sürücülerdeki ve çoğu sistem hizmetindeki güvenlik açıkları düzeltilmez. [Dopamine ve TrollStore'un kullandığı açıklar](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore) da buna dahildir.
- Uygulamanın korumalı alanı dışında zaten kod çalıştıran ya da root veya çekirdek erişimi olan bir saldırgan Hisn'i kapatabilir.
- Güvenli modda veya yeniden başlatmadan sonra siz tekrar jailbreak yapana kadar koruma yoktur.
- iMessage mesajlarını ayrıştıran, korumalı alanda çalışan BlastDoor işlemi tweak yüklemez; bu yüzden Hisn orada çalışmaz.
- WebKit'in, web sayfalarının metnini büyük olasılıkla çizen GPU işlemi tweak yüklemez. Yazı tipi yaması (CVE-2026-86950) ona ulaşmaz.
- iOS 17'den itibaren, SVG görüntüsünün içindeki bir yazı tipi 4. düzeyde de yüklenebilir.
- Görüntü denetimleri, WhatsApp, Telegram ve Signal'in bildirim ve paylaşma uzantıları gibi uygulama uzantılarında çalışmaz.
- Hâlâ UIWebView kullanan veya kendi görüntü çözücülerini getiren uygulamalar bu bölümlerde kapsanmaz.
- AirDrop: Hisn sertifika hatasını (CVE-2026-114015) yamalar, ancak tanınmayan göndericilerin kullanabildiği ve Aralık 2026 itibarıyla Apple'ın düzeltmediği ikinci bir yöntemi kapsamaz; AirDrop anahtarlarınız zaten çalınmışsa da yardımcı olamaz. AirDrop'u kullanmadığınız zaman “Alma Kapalı” olarak ayarlayın ([ayrıntılar](../DESIGN.md#airdrop)).
- Coruna'nın iOS 16.2 ile 16.5.1 arasında kullandığı CVE-2023-43000 kapsanmaz: 3. düzeyden itibaren yalnızca genel sıkılaştırma vardır ve bu sayılmaz.
- Tarama yalnızca yayımlanmış izleri arar. Temiz bir sonuç, bir aygıtın hiç ele geçirilmediğini kanıtlamaz.

Hisn, gerçek exploit'lerle değil, normal ve bozuk dosyalarla test edildi. iOS sürümünüzde Apple'ın düzeltmesi yoksa bir CVE düzeltilmemiş sayılır; Apple bir hatanın ne zaman ortaya çıktığını yayımlamaz. Bkz. [Hisn nasıl test edildi](../TESTING.md).

## Uyumluluk raporları

Hisn, iOS'in sürümden sürüme değişen özel (private) işlevlerini kullanır. Bu yüzden başka aygıtlardan gelen raporlar memnuniyetle karşılanır; özellikle iPad'lerden, A8 ile A11 arası aygıtlardan ve iOS 15.0-15.3, 17, 18 ve 26 sürümlerinden ([en çok arananlar](../VERSIONS.md#most-wanted-reports)).

1. Safari'de bir web sitesi açın ve Mesajlar'ı açın, ardından **Ayarlar → Hisn → Hisn'e Katkıda Bulun** sayfasına gidin.
2. Metni kontrol edin. Aygıtınızın modelini ve işlemcisini, iOS ve jailbreak sürümlerini, Hisn ayarlarını, aygıtınızda nelerin çalıştığını ve Hisn'in kaç görseli ve başka veriyi reddettiğini içerir; uygulama adlarını, hesapları veya dosyaları içermez. Hiçbir şey otomatik olarak gönderilmez.
3. **GitHub'da Devam Et** düğmesine dokunun. GitHub hesabınız yoksa **Kopyala veya Paylaş** düğmesine dokunup metni X'te [@yousef_dev921](https://x.com/yousef_dev921) hesabına gönderin.

Formlar: [Uyumluluk raporu](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [CVE düzeltin veya ekleyin](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Sorun bildirin](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Komut satırı

| Komut | Ne yapar |
|---|---|
| `hisnctl status` | Ayarlar ve yüklü bileşenler |
| `hisnctl level 1\|2\|3\|4` | Koruma düzeyini seçer |
| `hisnctl verify` | Hisn'in çalışan uygulamalarda etkin olup olmadığını denetler |
| `hisnctl restart` | Hâlâ eski ayarları kullanan askıya alınmış uygulamaları kapatır |
| `hisnctl report` | Bu aygıt için uyumluluk raporu |
| `hisnctl audit` | Bu iOS sürümünün düzeltmediği bilinen CVE'ler |
| `hisnctl scan` | Bilinen exploit zincirlerinin izlerini arar (salt okunur) |
| `hisnctl check FILE` | Bir WebP, TIFF veya DNG görüntüsünü ya da yazı tipini denetler |
| `hisnctl harden --check` | Güvenli olmayan dosya izinlerini, varsayılan parolaları, riskli SSH ayarlarını ve hata ayıklama sunucularını bulur |
| `hisnctl harden --fix` | Jailbreak dosyalarının sahibini ve izinlerini değiştirir |
| `hisnctl harden --undo` | Eski sahibi ve izinleri geri yükler |
| `hisnctl disable \| enable` | Hisn'i kapatır veya açar |

`status`, `audit` ve `check` root olmadan çalışır; diğer komutlar `sudo` gerektirir. Çoğu komut `--json` seçeneğini destekler.

## Derleme

Xcode yüklü bir Mac, `~/theos` içinde [Theos](https://theos.dev), `~/theos/sdks` içinde [theos/sdks](https://github.com/theos/sdks) deposundan `iPhoneOS16.5.sdk` ve `brew install ldid xz` gerekir.

```sh
make package FINALPACKAGE=1
make test
```

## Belgeler

| Sayfa | İçeriği |
|---|---|
| [CVE listesi](../COVERAGE.md) | Hisn'in kapsadığı veya tespit edebildiği her CVE, her düzeydeki durumu ve dayanağıyla |
| [Desteklenen sürümler](../VERSIONS.md) | Her iOS sürümünde nelerin çalışmasının beklendiği ve hangi raporların arandığı |
| [Tasarım](../DESIGN.md) | Hisn'in nasıl çalıştığı |
| [Testler](../TESTING.md) | Nelerin, nasıl test edildiği ve nelerin test edilmediği |
| [CVE veritabanı](../../db/README.md) | Verilerin kaynağı ve her durumun kuralları |
| [Yama ekleme](../ADDING_A_FIX.md) | Yama veya koruma nasıl eklenir |
| [Katkıda bulunma](../../CONTRIBUTING.md) | Nasıl yardım edilir, derlenir ve test edilir |
| [Güvenlik politikası](../../SECURITY.md) | Hisn'deki bir güvenlik açığı gizli olarak nasıl bildirilir |
| [Değişiklik günlüğü](../../CHANGELOG.md) | Her sürümde nelerin değiştiği |
| [Lisans](../../LICENSE) | MIT |

## Emeği geçenler

CVE verileri Apple güvenlik duyurularından, WebKit commit'lerinden, CISA KEV listesinden ve Google Threat Intelligence ile Kaspersky raporlarından gelir. Birkaç yama herkese açık araştırmalara dayanır: [Calif](https://calif.io/research/airdrop) (AirDrop ve yazı tipi işleme), BoringSSLCertFix ve cve-2026-114015-fix geliştiricileri (TLS sertifikaları), Quarkslab (CVE-2025-24200) ve jaybird1291 (CVE-2025-43200). Kapanma günlüğü denetimi, Kaspersky'nin iShutdown yöntemini izler. `fixes/brotli` içindeki Brotli çözücüsü Google'a aittir. Hisn ve çözücü [MIT lisansıyla](../../LICENSE) yayımlanır.

<p align="center">Geliştirici: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Suudi Arabistan'da ❤️ ile Yapıldı</sub></p>
