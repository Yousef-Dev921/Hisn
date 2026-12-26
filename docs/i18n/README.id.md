<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Melindungi iPhone dan iPad yang di-jailbreak dari banyak celah iOS yang sudah diketahui.</b><br>Sumber terbuka, untuk jailbreak rootless. File iOS dan file jailbreak tidak diubah.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <b>Indonesia</b> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn di Pengaturan"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Penyiapan Pribadi"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Tingkat Perlindungan"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Laporan Kerentanan"></picture>
</p>

Ponsel yang di-jailbreak biasanya tetap memakai versi iOS lama, sehingga celah yang sejak itu diperbaiki Apple tetap terbuka. Hisn menutup puluhan di antaranya dan membuat lebih banyak lagi lebih sulit dimanfaatkan: di halaman web, pesan, gambar, dan koneksi. Tidak ada yang terus berjalan di latar belakang.

> **Hisn tidak menggantikan pembaruan iOS.** Sebagian besar celah yang diketahui, terutama di kernel, tidak dapat diperbaiki dari jailbreak. Untuk setiap CVE, Hisn menyatakan secara terbuka apakah ia membantu.

## Versi yang dicakup

| iOS | Prosesor |
|---|---|
| **15.0 hingga 17.3.1** | semua |
| **17.4 hingga 18.7.1** | sampai A13 |
| **26.0 hingga 26.0.1** | A12 dan A13 |

Ini adalah versi yang didukung Dopamine 3. Diuji pada iPhone 14 dengan iOS 16.5; untuk versi lain, kami membandingkan kode sumber yang diterbitkan Apple. [Apa yang berfungsi di versi Anda](../VERSIONS.md)

| Celah yang tercatat pada | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Semua |
|---|---|---|---|---|---|---|---|
| CVE dalam database | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Kami butuh bantuan Anda

Sejauh ini Hisn baru berjalan di satu perangkat. Yang paling dibutuhkan adalah laporan dari iPad, prosesor A8 hingga A11, serta iOS 15.0 hingga 15.3, 17, 18, dan 26. [Laporan yang paling dicari](../VERSIONS.md#most-wanted-reports)

1. Buka sebuah situs web di Safari dan buka Pesan. Lalu buka **Pengaturan → Hisn → Bantu Tingkatkan Hisn**. Dalam beberapa detik terlihat apa yang berfungsi di versi Anda.
2. Baca teksnya. Hisn tidak mengirim apa pun dengan sendirinya. Teks ini menyebutkan model perangkat, versi iOS, dan pengaturan Hisn, tetapi tidak menyebutkan app, akun, atau file.
3. Ketuk **Lanjutkan di GitHub**. Jika tidak punya akun GitHub, ketuk **Salin atau Bagikan** dan kirim teksnya ke [@yousef_dev921](https://x.com/yousef_dev921) di X.

Dua laporan tanpa masalah dari dua orang berbeda memastikan sebuah versi untuk satu jenis prosesor.

[Koreksi atau tambahkan CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Laporkan masalah](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Tambahkan perbaikan](../ADDING_A_FIX.md)

## Empat tingkat

| | 1 Seimbang | 2 Ditingkatkan | 3 Kuat | 4 Maksimum |
|---|---|---|---|---|
| **Yang Anda rasakan** | Tidak ada di situs biasa | Fitur web yang jarang dipakai berhenti, kecepatan tetap sama | App web sekitar sepertiga lebih lambat | Situs web tampak lebih sederhana |
| **Ditutup** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Diperbaiki** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Dipersulit** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Dipakai dalam serangan nyata: ditutup + diperbaiki + dipersulit | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Fitur web yang berfungsi, dari 24 yang diuji | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (tanpa Hisn: 15.4)¹ | 15.4 | seperti tingkat 1² | 10.5 | 8.8 |

Angka ini untuk iOS 16.5, yang tidak memiliki perbaikan untuk <!--16.5:open-->1639<!----> CVE yang diketahui, <!--16.5:xopen-->37<!----> di antaranya pernah dipakai dalam serangan nyata. **Ditutup:** serangan tidak dapat mencapai celah. **Diperbaiki:** Hisn memperbaiki celah itu sendiri di app, halaman web, dan layanan sistem yang dapat dijangkaunya; di layanan lain celah itu tetap ada. **Dipersulit:** serangan kehilangan sesuatu yang dibutuhkannya, tetapi mungkin menemukan jalan lain. **[Setiap CVE di setiap tingkat, dan dasar pernyataannya](../COVERAGE.md)**

Celah-celah ini pernah dipakai dalam serangan nyata. Hisn menutup atau memperbaikinya di sebagian besar versi iOS yang memilikinya; **Laporan Kerentanan** di Pengaturan menunjukkan mana yang menyangkut versi Anda.

| Dipakai dalam serangan nyata | CVE |
|---|---|
| **Ditutup** mulai tingkat 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Ditutup** mulai tingkat 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Ditutup** di tingkat 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Diperbaiki** di setiap tingkat | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Yang dilakukan setiap tingkat</summary>

| Tingkat | Yang ditambahkan | Yang Anda korbankan |
|---|---|---|
| **1 Seimbang** | Perbaikan untuk celah di iOS sendiri: sertifikat server, data web terkompresi, penggambaran huruf, animasi web, cadangan, iMessage yang dikirim ulang, USB pada ponsel yang terkunci. Hanya format gambar umum di Safari, Mail, dan app perpesanan (hingga iOS 17.1). Gambar WebP, TIFF, dan DNG diperiksa sebelum dibuka iOS. Halaman web kehilangan akses langsung ke perangkat keras dan kompiler pengoptimal JavaScript | Perhitungan berat di halaman web 2 hingga 10 kali lebih lambat. File PDF sebagai gambar di halaman web, pratinjau otomatis tiket Wallet di iMessage, dan XSLT |
| **2 Ditingkatkan** | Tanpa WebGL atau WebGPU, tanpa Web Audio, tanpa fitur web yang jarang dipakai, tanpa pratinjau model 3D, tanpa pemulihan cadangan dari komputer, AirDrop bertanya sebelum setiap file | Sebagian game dan peta 3D, alat audio, dan unggahan folder di situs web, serta enkripsi ujung ke ujung pada sebagian panggilan di browser. Pemulihan dari komputer sampai Anda mengizinkannya; pencadangan tetap berfungsi. Satu ketukan untuk file AirDrop dari perangkat Anda sendiri |
| **3 Kuat** | Tanpa kompiler JavaScript sama sekali, tanpa WebAssembly | Perhitungan berat 4 hingga 50 kali lebih lambat, dan beberapa app web berhenti berfungsi |
| **4 Maksimum** | Mode Kuncitara Apple untuk halaman web (iOS 16 atau lebih baru), tanpa WebRTC. Siri, Tampilan Hari Ini, dan Pencarian mati selama ponsel terkunci | Panggilan di browser, font web, penyimpanan offline, dan unggahan yang membaca file Anda. Sebagian situs modern tidak tampil lengkap. Sebagian perhitungan hingga 100 kali lebih lambat |

</details>

¹ Tanpa bagian yang dibuat dengan komponen web, yang tidak berjalan dalam Mode Kuncitara Apple. ² Tidak dijalankan di tingkat 2, yang memakai kompiler yang sama dengan tingkat 1.

**Penyiapan Pribadi** mengajukan paling banyak sepuluh pertanyaan sederhana, misalnya apakah Anda melakukan panggilan di browser, lalu memilih pengaturan dari jawaban Anda. Setiap perlindungan juga memiliki tombolnya sendiri di **Lanjutan**.

## Instalasi

1. Unduh `.deb` dari halaman [Releases](https://github.com/Yousef-Dev921/Hisn/releases) lalu buka di Sileo atau Zebra, atau jalankan `dpkg -i` sebagai root.
2. Di app jailbreak Anda, ketuk **Reboot Userspace** satu kali agar layanan sistem juga mendapat perbaikannya.
3. Buka **Pengaturan → Hisn** dan jawab pertanyaannya, atau lewati.

Halamannya mengikuti bahasa ponsel Anda (16 bahasa). Setelah ada perubahan, Hisn menawarkan untuk menutup app yang dijeda di latar belakang, agar app itu dimulai dengan pengaturan baru saat Anda membukanya. App yang sedang dipakai tidak pernah disentuh. Namun, teks yang belum Anda simpan atau kirim di app yang dijeda dapat hilang.

Jika sebuah situs atau app bermasalah, pilih dulu tingkat yang lebih rendah. `hisnctl disable` mematikan Hisn untuk setiap app yang Anda buka setelah itu. Jika Hisn sendiri crash tiga kali saat dimulai, Hisn nonaktif dengan sendirinya dan Pengaturan memberi tahu Anda.

## Yang tidak dapat dilakukannya

- Memperbaiki celah di kernel, driver, atau sebagian besar layanan sistem. Ini termasuk celah yang [dipakai sendiri oleh Dopamine dan TrollStore](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves).
- Menghentikan penyerang yang sudah mengendalikan ponsel.
- Melindungi halaman web di dalam segelintir app lama yang masih memakai UIWebView dari Apple, dekoder gambar yang dibawa sendiri oleh app, atau apa pun saat ponsel dalam mode aman, atau setelah dimulai ulang sampai Anda mengaktifkan jailbreak lagi.
- Bekerja di dalam BlastDoor, proses terisolasi tempat iOS membaca pesan iMessage.
- Membuktikan bahwa ponsel bersih. Pemeriksaan keamanan hanya mencari jejak spyware dikenal yang telah dipublikasikan.

Satu contoh batasannya: di iOS 16.2 hingga 16.5.1, alat mata-mata Coruna masuk lewat CVE-2023-43000. Hisn mempersulitnya mulai tingkat 3, tetapi tidak menutupnya.

Tidak ada eksploit sungguhan yang dipakai untuk pengujian: "ditutup" berarti fitur dengan kode yang bermasalah sudah tidak ada atau data berbahaya ditolak, dan "diperbaiki" berarti kode yang sudah dikoreksi terpasang. "Tidak memiliki perbaikan" tidak berarti terbukti rentan, karena Apple tidak menyebutkan sejak kapan suatu celah ada. [Apa yang diuji, dan caranya](../TESTING.md)

<details><summary><b>Baris perintah</b></summary>

```
hisnctl status            pengaturan dan bagian yang terinstal
hisnctl level 1|2|3|4     pilih tingkat
hisnctl verify            apakah Hisn benar-benar aktif di app terbuka?
hisnctl restart           tutup app terjeda yang masih memakai pengaturan lama
hisnctl report            apa yang berfungsi di versi iOS ini, sebagai teks untuk dikirim
hisnctl audit             CVE diketahui yang tidak diperbaiki versi iOS Anda
hisnctl scan              cari jejak serangan yang dikenal (tidak mengubah apa pun)
hisnctl check FILE        periksa gambar WebP, TIFF, atau DNG atau font sebelum dibuka
hisnctl harden --check    izin file berisiko dan pengaturan SSH
hisnctl disable | enable  matikan atau aktifkan semuanya
```

`status`, `audit`, dan `check` berjalan tanpa root; perintah lain memerlukannya (`sudo`). Dengan `--json`, sebagian besar memberikan keluaran yang dapat dibaca mesin.

</details>

## Membangun dan berpartisipasi

Anda memerlukan Mac dengan Xcode, [Theos](https://theos.dev) di `~/theos`, `brew install ldid xz`, dan `iPhoneOS16.5.sdk` dari [theos/sdks](https://github.com/theos/sdks) di `~/theos/sdks`. Lalu jalankan `make package FINALPACKAGE=1`. `make test` hanya memerlukan Xcode dan menjalankan semua pengujian yang dapat dilakukan di Mac.

[Berkontribusi](../../CONTRIBUTING.md) · [Menambahkan perbaikan](../ADDING_A_FIX.md) · [Melaporkan masalah keamanan](../../SECURITY.md) · [Cara kerja Hisn dan alasannya](../DESIGN.md) · [Database CVE](../../db/README.md) · [Perubahan](../../CHANGELOG.md)

Lisensi MIT, juga untuk dekoder brotli dari Google di `fixes/brotli`. Data: buletin keamanan Apple, commit WebKit, daftar celah yang dieksploitasi dari CISA, dan laporan Google tentang Coruna dan DarkSword.

<p align="center">Pengembang: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Dibuat dengan ❤️ di Arab Saudi</sub></p>
