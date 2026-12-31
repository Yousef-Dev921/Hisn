<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Tweak keamanan untuk jailbreak rootless:<br>patch dan mitigasi untuk kerentanan iOS yang diketahui.</b><br>iPhone dan iPad · iOS 15.0 hingga 18.7.1 dan 26.0 hingga 26.0.1</p>
<p align="center"><a href="#instalasi"><b>Instal</b></a> · <a href="#fitur">Fitur</a> · <a href="#tingkat-perlindungan">Tingkat perlindungan</a> · <a href="#batasan">Batasan</a> · <a href="../COVERAGE.md">Daftar CVE</a> · <a href="#dokumentasi">Dokumentasi</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <b>Bahasa Indonesia</b> · <a href="README.vi.md">Tiếng Việt</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

Perangkat yang di-jailbreak biasanya tetap memakai versi iOS lama, sehingga kerentanan yang kemudian diperbaiki Apple masih terbuka di sana. Hisn melindungi bagian iOS yang menangani data tidak tepercaya: WebKit, dekode gambar, iMessage, TLS, AirDrop, dan cadangan.

Jumlah CVE yang dicakup Hisn di seluruh versi iOS yang didukung dan semua tingkat perlindungan:

<div align="center">

| CVE yang dicakup | Diblokir atau di-patch | Dicakup dan pernah dieksploitasi |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

CVE yang dicakup tetapi tidak diblokir atau di-patch akan dimitigasi.

Jika Hisn hanya mematikan sebuah fitur atau kompiler dan tidak ada yang menunjukkan bahwa ini berpengaruh pada suatu CVE, itu adalah hardening umum: CVE tersebut tidak dihitung sebagai dicakup.

> [!IMPORTANT]
> Hisn tidak menggantikan pembaruan iOS. Kerentanan kernel dan sebagian besar bug di layanan sistem tidak dapat diperbaiki lewat tweak.

## Fitur

Empat tingkat perlindungan, dari tanpa perubahan yang terasa dalam penggunaan biasa hingga Mode Kuncitara Apple untuk halaman web. Setiap perlindungan juga memiliki tombolnya sendiri.

| Bidang | Yang dilakukan Hisn |
|---|---|
| **Hardening WebKit** | Kompiler JIT pengoptimal mati di setiap tingkat, JIT mati sepenuhnya mulai tingkat 3, sedangkan WebGL, Web Audio, WebRTC, XSLT, dan fitur lain mati bergantung pada tingkatnya |
| **Patch** | Patch di memori untuk kerentanan di library Apple, seperti sertifikat TLS (CVE-2026-114015), Brotli (CVE-2026-111497), rendering font (CVE-2026-86950), dan iMessage (CVE-2025-43200). Dari semua ini, hanya yang TLS yang dihitung sebagai di-patch; yang lain dihitung sebagai dimitigasi, dan yang iMessage bertumpu pada analisis pihak luar atas perbaikan Apple. |
| **Gambar** | Di halaman web, Mail, Pesan, WhatsApp, Telegram, dan Signal, file WebP, TIFF, dan DNG diperiksa sebelum didekode iOS. Hingga iOS 17.1, hanya format gambar umum yang bisa dibuka di sana |
| **Laporan Kerentanan** | Laporan berisi status setiap CVE yang belum diperbaiki versi iOS Anda, dari database berisi <!--total-->2205<!----> CVE dalam buletin keamanan Apple, sebagian besar dari 2021 ke atas |
| **Pemindaian Keamanan** | Pemindaian untuk mencari jejak exploit kit Coruna dan exploit chain DarkSword yang telah dipublikasikan, kata sandi bawaan, pengaturan SSH, dan izin file |

- Tanpa daemon yang selalu berjalan, dan tidak ada file sistem iOS yang diubah.
- Pemilik dan izin file jailbreak hanya berubah jika Anda menjalankan `sudo hisnctl harden --fix` (`--undo` memulihkannya).
- Sebagian perlindungan mengubah pengaturan bawaan Apple di iOS, dan menghapus Hisn mengembalikannya.
- Skor Speedometer 3.0 di tingkat 1 sama dengan perangkat tanpa Hisn.
- Pengaturan dalam 16 bahasa, dan `hisnctl` untuk baris perintah.

## Versi yang didukung

| iOS | Prosesor |
|---|---|
| 15.0 hingga 17.3.1 | semua |
| 17.4 hingga 18.7.1 | sampai A13 |
| 26.0 hingga 26.0.1 | A12 dan A13 |

Ini adalah versi yang didukung Dopamine 3. Hisn diuji pada iPhone 14 dengan iOS 16.5 dan Dopamine 3.0.13; jailbreak lain, seperti palera1n (rootless) dan RootHide, belum diuji. Dukungan untuk versi lain didasarkan pada kode sumber WebKit dan SDK yang diterbitkan Apple; lihat [apa yang diperkirakan berfungsi di tiap versi](../VERSIONS.md).

## Instalasi

Hisn memerlukan jailbreak rootless dengan ElleKit dan PreferenceLoader.

1. Unduh `.deb` dari [rilis terbaru](https://github.com/Yousef-Dev921/Hisn/releases/latest) dan instal dengan Sileo atau Zebra, atau jalankan `dpkg -i` sebagai root.
2. Ketuk **Reboot Userspace** di app jailbreak Anda, agar layanan sistem yang sedang berjalan juga di-patch.
3. Buka **Pengaturan → Hisn** dan pilih tingkat, atau biarkan **Penyiapan Cepat** memilih pengaturannya dengan paling banyak 10 pertanyaan.

Setelah ada perubahan, app yang terbuka harus dibuka ulang. Hisn dapat menutup app yang ditangguhkan di latar belakang untuk Anda.

### Pemecahan masalah

- Jika sebuah situs atau app berhenti berfungsi, pilih tingkat yang lebih rendah atau matikan satu perlindungan di **Lanjutan**.
- `sudo hisnctl disable` mematikan Hisn; di app yang sudah terbuka, Hisn tetap aktif sampai app itu dibuka ulang.
- Hisn menonaktifkan diri jika pemuatannya menyebabkan tiga crash dalam 24 jam.
- Crash pada app dari App Store dan app sideload selain WhatsApp, Telegram, dan Signal tidak dihitung, agar sebuah app tidak bisa mematikan perlindungan; jika salah satu app itu tidak bisa dibuka lagi, matikan **Perlindungan** di **Pengaturan → Hisn** atau jalankan `sudo hisnctl disable`.

### Menghapus instalasi

Hapus Hisn di Sileo atau Zebra, lalu lakukan reboot userspace. Menghapusnya juga mengembalikan pengaturan iOS yang diubah Hisn. Jika Anda pernah menjalankan `hisnctl harden --fix` dan ingin izin file lama kembali, jalankan `sudo hisnctl harden --undo` sebelum menghapus Hisn.

> [!WARNING]
> Hapus Hisn sebelum Anda menghapus jailbreak. Jika tidak, tingkat 4 membiarkan Mode Kuncitara untuk halaman web tetap aktif serta Siri, Tampilan Hari Ini, dan Pencarian tetap mati di Layar Terkunci, dan mulai tingkat 2 AirDrop terus meminta persetujuan untuk setiap file.

## Tingkat perlindungan

| | 1 Seimbang | 2 Ditingkatkan | 3 Kuat | 4 Maksimum |
|---|---|---|---|---|
| Perubahan yang terasa | Tidak ada di situs biasa | Grafis 3D dan alat audio di situs web mati, AirDrop selalu bertanya, tanpa pemulihan dari komputer | App web sekitar 30% lebih lambat | Situs web tampak lebih sederhana |
| CVE diblokir | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| CVE di-patch | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| CVE dimitigasi | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Dieksploitasi dalam serangan nyata: diblokir + di-patch + dimitigasi | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| CVE yang hanya mendapat hardening umum (tidak dihitung) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Fitur web yang berfungsi, dari 24 yang diuji | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (15.4 tanpa Hisn)¹ | 15.4 | JIT sama dengan tingkat 1 | 10.5 | 8.8 |

Jumlah ini untuk iOS 16.5, yang tidak memiliki perbaikan Apple untuk <!--16.5:open-->1642<!----> CVE yang diketahui, <!--16.5:xopen-->38<!----> di antaranya pernah dieksploitasi dalam serangan nyata.

¹ Tanpa subtes yang memakai komponen web, yang tidak berjalan dalam Mode Kuncitara.

<details><summary><b>Yang diubah setiap tingkat</b></summary>

| Tingkat | Perlindungan | Konsekuensi |
|---|---|---|
| 1 Seimbang | Semua patch. Kompiler JIT pengoptimal mati. Hanya format gambar umum (hingga iOS 17.1), dengan pemeriksaan untuk WebP, TIFF, dan DNG. Tanpa akses IOKit untuk halaman web (iOS 16 dan lebih baru). Tanpa XSLT | Perhitungan berat di halaman web 2 hingga 10 kali lebih lambat. Tanpa file PDF sebagai gambar di halaman web (iOS 16 dan lebih baru), tanpa pratinjau otomatis pass Dompet, wajah jam, dan pesanan di iMessage. Beberapa halaman XML lama kehilangan gaya tampilannya (XSLT) |
| 2 Ditingkatkan | WebGL, WebGPU, Web Audio, dan fitur web yang jarang dipakai mati. Tanpa pratinjau file 3D USDZ dan Reality. Tanpa pemulihan cadangan dari komputer. AirDrop meminta persetujuan untuk setiap file | Beberapa game 3D, peta, alat audio, dan unggahan folder di situs web tidak berfungsi, dan sebagian panggilan browser tidak memiliki enkripsi ujung ke ujung. Pemulihan harus diizinkan lebih dulu; pencadangan tetap berfungsi |
| 3 Kuat | JIT dan WebAssembly mati | Perhitungan berat 4 hingga 50 kali lebih lambat, dan beberapa app web tidak berfungsi |
| 4 Maksimum | Mode Kuncitara Apple untuk halaman web (iOS 16 atau lebih baru). WebRTC mati. Tanpa Siri, Tampilan Hari Ini, atau Pencarian saat perangkat terkunci | Tanpa panggilan di browser, sebagian besar font web tidak dimuat, tanpa penyimpanan offline, sebagian unggahan file tidak berfungsi. Rumus matematika tampil sebagai teks biasa, dan format video serta gambar yang kurang umum tidak dimuat. Sebagian situs modern terlihat tidak lengkap. Sebagian perhitungan hingga 100 kali lebih lambat |

</details>

### Arti status

| Status | Arti |
|---|---|
| Diblokir | Kode yang rentan tidak dapat dijangkau lewat jalur serangan yang dicakup Hisn, atau data yang cacat ditolak sebelum sampai ke sana |
| Di-patch | Hisn memperbaiki bug di memori, di app, halaman web, dan sebagian besar layanan sistem. Layanan yang tidak memuat tweak tetap rentan |
| Dimitigasi | Lebih sulit diserang, bukan diperbaiki. Hisn menutup salah satu jalan menuju bug, atau menghilangkan sesuatu yang diperlukan serangan terhadapnya, dan ada hal yang diketahui tentang CVE ini yang menunjukkan bahwa itu berpengaruh. Serangan mungkin masih berhasil |
| Hardening umum | Hisn telah mematikan sebuah fitur atau kompiler, tetapi tidak ada yang menunjukkan bahwa ini membuat perbedaan apa pun untuk bug ini. Ini tidak dihitung sebagai dimitigasi atau dicakup: anggap CVE ini masih terbuka |

Mematikan komponen juga dapat melindungi dari bug di dalamnya yang belum diketahui publik. [Daftar CVE](../COVERAGE.md) mencantumkan setiap CVE yang dicakup atau bisa dideteksi Hisn, beserta statusnya di setiap tingkat dan buktinya, serta CVE yang pernah dieksploitasi dalam serangan nyata tetapi tidak dicakupnya di iOS 16.5. `hisnctl audit --all` mencantumkan setiap CVE yang belum diperbaiki versi iOS Anda. [NOT_COVERED.md](../NOT_COVERED.md) mencantumkan CVE yang tidak dicakup Hisn di versi iOS mana pun; CVE yang hanya dicakup di sebagian versi tidak ada di dalamnya.

<details><summary><b>Bagian iOS dengan CVE yang dicakup terbanyak, di semua versi yang didukung</b></summary>

*Apple umumnya hanya menyebut "WebKit"; fitur yang disebut di sini disimpulkan Hisn dari perbaikannya, bukan pernyataan Apple.*

<!--parts-->

| Komponen | Perlindungan (Tingkat) | CVE |
|---|---|---|
| **Kompiler JIT Pengoptimal**<br>Mengubah kode situs web yang sering dipakai menjadi kode mesin yang sangat cepat. | JIT JavaScript: Hanya Baseline (1) | Diblokir: 57, Dimitigasi: 2 |
| **WebAssembly**<br>Menjalankan kode terkompilasi di situs web dengan kecepatan tinggi, misalnya dalam game. | JIT JavaScript: Mati (3) | Diblokir: 32 |
| **WebGL**<br>Menggambar grafis 3D di situs web, misalnya dalam game dan peta. | Dimatikan: Grafis 3D (2)<br>Ruang Warna WebGL (1)<br>Mode Kuncitara untuk Halaman Web (4) | Diblokir: 11, Dimitigasi: 3 |
| **Siri**<br>Mendengarkan permintaan suara, menjawab pertanyaan, dan mengontrol app. | Tanpa Siri dan Tampilan Hari Ini Saat Terkunci (4) | Dimitigasi: 13 |
| **Web Audio**<br>Membuat dan mengubah suara di situs web, misalnya dalam game dan alat pembuat musik. | Dimatikan: Pemrosesan Audio (2) | Diblokir: 9 |
| **XSLT**<br>Mengatur gaya halaman XML, misalnya di situs web lama dan di sebagian umpan RSS. | Dimatikan: Halaman XML Bergaya (1) | Diblokir: 7, Dimitigasi: 1 |
| **WebGPU**<br>Memungkinkan situs web memakai chip grafis untuk grafis 3D dan perhitungan. | Dimatikan: Grafis 3D (2) | Diblokir: 7 |
| **WebRTC**<br>Memungkinkan panggilan suara dan video di browser. | Dimatikan: Panggilan di Browser (4)<br>Dimatikan: Fitur Web yang Jarang Dipakai (2) | Diblokir: 5, Dimitigasi: 1 |

<!--/parts-->

</details>

<details><summary><b>CVE yang pernah dieksploitasi dalam serangan nyata yang diblokir atau di-patch Hisn</b></summary>

Di versi yang didukung. **Laporan Kerentanan** di Pengaturan menampilkan CVE yang memengaruhi versi Anda.

| Status | CVE |
|---|---|
| Diblokir mulai tingkat 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Diblokir mulai tingkat 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| Diblokir di tingkat 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Di-patch di setiap tingkat | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Batasan

- Kerentanan di kernel, driver, dan sebagian besar layanan sistem tidak diperbaiki. Ini termasuk kerentanan yang [dipakai oleh Dopamine dan TrollStore](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Penyerang yang sudah menjalankan kode di luar sandbox app, atau sudah memiliki akses root atau kernel, dapat mematikan Hisn.
- Tidak ada perlindungan dalam mode aman, atau setelah perangkat dimulai ulang sampai Anda melakukan jailbreak lagi.
- BlastDoor, proses dalam sandbox yang mengurai pesan iMessage, tidak memuat tweak, sehingga Hisn tidak berjalan di sana.
- Proses GPU milik WebKit, yang kemungkinan menggambar teks halaman web, tidak memuat tweak. Patch font (CVE-2026-86950) tidak menjangkaunya.
- Mulai iOS 17, font di dalam gambar SVG masih bisa dimuat di tingkat 4.
- Pemeriksaan gambar tidak berjalan di ekstensi app, misalnya ekstensi notifikasi dan berbagi milik WhatsApp, Telegram, dan Signal.
- App yang masih memakai UIWebView atau membawa dekoder gambarnya sendiri tidak dicakup di bagian itu.
- AirDrop: Hisn mem-patch bug sertifikat (CVE-2026-114015), tetapi tidak menambal metode kedua yang bisa dipakai pengirim tak dikenal, yang pada Desember 2026 belum ada perbaikannya dari Apple, dan Hisn tidak bisa membantu jika kunci AirDrop Anda sudah dicuri. Atur AirDrop ke Penerimaan Mati saat tidak Anda gunakan ([detail](../DESIGN.md#airdrop)).
- CVE-2023-43000, yang dipakai Coruna di iOS 16.2 hingga 16.5.1, tidak dicakup: mulai tingkat 3 hanya ada hardening umum, yang tidak dihitung.
- Pemindaian hanya mencari jejak yang telah dipublikasikan. Hasil bersih tidak membuktikan bahwa perangkat tidak pernah disusupi.

Hisn diuji dengan file biasa dan file cacat, bukan dengan eksploit sungguhan. Sebuah CVE dihitung sebagai belum diperbaiki jika versi iOS Anda tidak memiliki perbaikan Apple; Apple tidak memublikasikan sejak kapan suatu bug ada. Lihat [cara Hisn diuji](../TESTING.md).

## Laporan kompatibilitas

Hisn memakai fungsi privat iOS yang berubah antarversi, sehingga laporan dari perangkat lain sangat diharapkan, terutama dari iPad, perangkat A8 hingga A11, serta iOS 15.0 hingga 15.3, 17, 18, dan 26 ([paling dicari](../VERSIONS.md#most-wanted-reports)).

1. Buka sebuah situs web di Safari dan buka Pesan, lalu buka **Pengaturan → Hisn → Bantu Tingkatkan Hisn**.
2. Periksa teksnya. Isinya model dan prosesor perangkat Anda, versi iOS dan jailbreak, pengaturan Hisn, apa yang berfungsi di perangkat Anda, serta berapa banyak gambar dan data lain yang ditolak Hisn, tetapi tidak ada nama app, akun, atau file. Tidak ada yang dikirim secara otomatis.
3. Ketuk **Lanjutkan di GitHub**. Jika tidak punya akun GitHub, ketuk **Salin atau Bagikan** dan kirim teksnya ke [@yousef_dev921](https://x.com/yousef_dev921) di X.

Formulir: [Laporan kompatibilitas](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [Koreksi atau tambahkan CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Laporkan masalah](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Baris perintah

| Perintah | Fungsinya |
|---|---|
| `hisnctl status` | Pengaturan dan bagian yang terinstal |
| `hisnctl level 1\|2\|3\|4` | Atur tingkat perlindungan |
| `hisnctl verify` | Periksa apakah Hisn aktif di app yang berjalan |
| `hisnctl restart` | Tutup app yang ditangguhkan dan masih memakai pengaturan lama |
| `hisnctl report` | Laporan kompatibilitas untuk perangkat ini |
| `hisnctl audit` | CVE diketahui yang tidak diperbaiki versi iOS ini |
| `hisnctl scan` | Cari jejak exploit chain yang dikenal (hanya baca) |
| `hisnctl check FILE` | Periksa gambar WebP, TIFF, atau DNG atau font |
| `hisnctl harden --check` | Temukan izin file tidak aman, kata sandi bawaan, pengaturan SSH berisiko, dan server debug |
| `hisnctl harden --fix` | Mengubah pemilik dan izin file jailbreak |
| `hisnctl harden --undo` | Memulihkan pemilik dan izin lama |
| `hisnctl disable \| enable` | Matikan atau aktifkan Hisn |

`status`, `audit`, dan `check` berjalan tanpa root; perintah lain memerlukan `sudo`. Sebagian besar perintah mendukung `--json`.

## Build

Anda memerlukan Mac dengan Xcode, [Theos](https://theos.dev) di `~/theos`, `iPhoneOS16.5.sdk` dari [theos/sdks](https://github.com/theos/sdks) di `~/theos/sdks`, dan `brew install ldid xz`.

```sh
make package FINALPACKAGE=1
make test
```

## Dokumentasi

| Halaman | Isinya |
|---|---|
| [Daftar CVE](../COVERAGE.md) | Setiap CVE yang dicakup atau bisa dideteksi Hisn, beserta statusnya di setiap tingkat dan buktinya |
| [Versi yang didukung](../VERSIONS.md) | Apa yang diperkirakan berfungsi di tiap versi iOS, dan laporan yang dicari |
| [Desain](../DESIGN.md) | Cara kerja Hisn |
| [Pengujian](../TESTING.md) | Apa yang diuji, bagaimana, dan apa yang belum |
| [Database CVE](../../db/README.md) | Asal data dan aturan tiap status |
| [Menambahkan patch](../ADDING_A_FIX.md) | Cara menambahkan patch atau perlindungan |
| [Berkontribusi](../../CONTRIBUTING.md) | Cara membantu, mem-build, dan menguji |
| [Kebijakan keamanan](../../SECURITY.md) | Cara melaporkan kerentanan di Hisn secara pribadi |
| [Log perubahan](../../CHANGELOG.md) | Apa yang berubah di setiap versi |
| [Lisensi](../../LICENSE) | MIT |

## Kredit

Data CVE berasal dari buletin keamanan Apple, commit WebKit, daftar CISA KEV, serta laporan dari Google Threat Intelligence dan Kaspersky. Beberapa patch bersandar pada riset publik dari [Calif](https://calif.io/research/airdrop) (AirDrop dan rendering font), pembuat BoringSSLCertFix dan cve-2026-114015-fix (sertifikat TLS), Quarkslab (CVE-2025-24200), dan jaybird1291 (CVE-2025-43200); pemeriksaan log pematian mengikuti metode iShutdown dari Kaspersky. Dekoder Brotli di `fixes/brotli` dibuat oleh Google. Hisn dan dekoder itu dirilis dengan [lisensi MIT](../../LICENSE).

<p align="center">Pengembang: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Dibuat dengan ❤️ di Arab Saudi</sub></p>
