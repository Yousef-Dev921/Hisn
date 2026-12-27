<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Bản vá và biện pháp giảm thiểu cho các lỗ hổng iOS đã biết trên jailbreak rootless.</b><br>iPhone và iPad · iOS 15.0 đến 18.7.1 và 26.0 đến 26.0.1</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <b>Tiếng Việt</b> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn trong Cài đặt"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Thiết lập nhanh"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Mức bảo vệ"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Báo cáo lỗ hổng"></picture>
</p>

Thiết bị đã jailbreak thường ở lại phiên bản iOS cũ, nên các lỗ hổng mà Apple đã sửa sau đó vẫn còn mở. Hisn xử lý <!--covered-->354<!----> CVE trong số này trên các phiên bản được hỗ trợ: <!--stopped-->159<!----> CVE được chặn hoặc vá, số còn lại được giảm thiểu. <!--xcovered-->34<!----> trong <!--covered-->354<!----> CVE đã bị khai thác trong thực tế. Hisn bảo vệ các phần của iOS xử lý dữ liệu không đáng tin cậy: WebKit, giải mã hình ảnh, iMessage, TLS, AirDrop và bản sao lưu.

> Hisn không thay thế bản cập nhật iOS. Các lỗ hổng kernel và hầu hết lỗi trong dịch vụ hệ thống không thể sửa được từ jailbreak.

## Tính năng

- Bốn mức bảo vệ, từ không có thay đổi rõ rệt đến Chế độ phong tỏa của Apple cho trang web. Mỗi lớp bảo vệ cũng có công tắc riêng.
- Gia cố WebKit: tắt các trình biên dịch JIT tối ưu ở mọi mức, tắt hoàn toàn JIT từ mức 3, và tắt WebGL, Web Audio, WebRTC, XSLT cùng các tính năng khác tùy theo mức.
- Bản vá trong bộ nhớ cho các lỗ hổng trong thư viện của Apple, ví dụ chứng chỉ TLS (CVE-2026-114015), Brotli (CVE-2026-111497), hiển thị phông chữ (CVE-2026-86950) và iMessage (CVE-2025-43200).
- Safari, Mail và ứng dụng nhắn tin chỉ mở các định dạng ảnh phổ biến; tệp WebP, TIFF và DNG được kiểm tra trước khi iOS giải mã.
- Báo cáo trạng thái của mọi CVE đã biết đối với phiên bản iOS của bạn, từ cơ sở dữ liệu <!--total-->2205<!----> CVE (chủ yếu từ 2021 đến 2026).
- Quét các dấu vết đã công bố của bộ công cụ khai thác Coruna và DarkSword, mật khẩu mặc định, cài đặt SSH và quyền tệp.
- Không có daemon chạy nền, không thay đổi tệp hệ thống hay tệp của jailbreak. Mức 1 có điểm Speedometer 3.0 bằng với thiết bị không có Hisn.
- Phần cài đặt có 16 ngôn ngữ, và `hisnctl` dành cho dòng lệnh.

## Phiên bản được hỗ trợ

| iOS | Bộ xử lý |
|---|---|
| 15.0 đến 17.3.1 | tất cả |
| 17.4 đến 18.7.1 | đến A13 |
| 26.0 đến 26.0.1 | A12 và A13 |

Đây là các phiên bản mà Dopamine 3 hỗ trợ. Hisn đã được thử nghiệm trên iPhone 14 chạy iOS 16.5. Việc hỗ trợ các phiên bản khác dựa trên mã nguồn WebKit và các SDK mà Apple công bố; [VERSIONS.md](../VERSIONS.md) liệt kê những gì hoạt động trên từng phiên bản.

## Cài đặt

1. Tải tệp `.deb` từ [trang Releases](https://github.com/Yousef-Dev921/Hisn/releases) rồi cài bằng Sileo hoặc Zebra, hoặc chạy `dpkg -i` với quyền root.
2. Chạm **Khởi động lại Userspace** trong ứng dụng jailbreak để các dịch vụ hệ thống đang chạy cũng được vá.
3. Mở **Cài đặt → Hisn** và chọn một mức, hoặc để **Thiết lập nhanh** chọn cài đặt qua tối đa 10 câu hỏi.

Sau khi thay đổi, bạn phải mở lại các ứng dụng đang mở. Hisn có thể đóng giúp bạn những ứng dụng đang tạm dừng trong nền.

Nếu một trang web hoặc ứng dụng ngừng hoạt động, hãy chọn mức thấp hơn hoặc tắt riêng một lớp bảo vệ trong **Nâng cao**. `hisnctl disable` tắt Hisn; trong các ứng dụng đang mở, Hisn vẫn hoạt động cho đến khi chúng được mở lại. Nếu ứng dụng bị crash ba lần khi đang nạp Hisn, Hisn sẽ tự tắt.

## Mức bảo vệ

| | 1 Cân bằng | 2 Tăng cường | 3 Mạnh | 4 Tối đa |
|---|---|---|---|---|
| Thay đổi rõ rệt | Không có trên các trang thông thường | Tắt tính năng web ít dùng, không bị chậm | Ứng dụng web chậm hơn khoảng 30% | Trang web trông đơn giản hơn |
| CVE đã chặn | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->67<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| CVE đã vá | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| CVE đã giảm thiểu | <!--16.5:1:reduced-->9<!----> | <!--16.5:2:reduced-->62<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Đã bị khai thác trong thực tế: đã chặn + đã vá + đã giảm thiểu | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Tính năng web hoạt động, trong 24 tính năng đã thử nghiệm | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (15.4 khi không có Hisn)¹ | 15.4 | cùng JIT như mức 1 | 10.5 | 8.8 |

Số liệu áp dụng cho iOS 16.5, phiên bản chưa có bản sửa lỗi của Apple cho <!--16.5:open-->1639<!----> CVE đã biết, trong đó <!--16.5:xopen-->37<!----> CVE đã bị khai thác trong thực tế.

- Đã chặn: không thể tiếp cận mã có lỗ hổng, hoặc dữ liệu sai định dạng bị từ chối trước khi đến được đó.
- Đã vá: Hisn sửa lỗi trong bộ nhớ, ở ứng dụng, trang web và hầu hết dịch vụ hệ thống. Các dịch vụ không nạp tweak vẫn có lỗ hổng. CVE-2024-23214 được vá ở mức 1 và bị chặn từ mức 2.
- Đã giảm thiểu: lỗi khó bị khai thác hơn, nhưng vẫn có thể bị khai thác. Ở mức 3 và 4, <!--16.5:3:general-->37<!----> CVE trong số này chỉ được xử lý bằng biện pháp gia cố chung (không có JIT, không có bộ nhớ RWX).

Việc tắt các thành phần cũng bảo vệ trước những lỗi trong đó chưa được công khai. [COVERAGE.md](../COVERAGE.md) liệt kê từng CVE với trạng thái ở mỗi mức và căn cứ của trạng thái đó.

Các CVE đã bị khai thác trong thực tế mà Hisn chặn hoặc vá trên các phiên bản được hỗ trợ (**Báo cáo lỗ hổng** trong Cài đặt cho biết CVE nào ảnh hưởng đến phiên bản của bạn):

| Trạng thái | CVE |
|---|---|
| Đã chặn từ mức 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Đã chặn từ mức 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| Đã chặn ở mức 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Đã vá ở mọi mức | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Từng mức thay đổi những gì</summary>

| Mức | Bảo vệ | Đánh đổi |
|---|---|---|
| 1 Cân bằng | Mọi bản vá. Tắt các trình biên dịch JIT tối ưu. Chỉ các định dạng ảnh phổ biến (đến iOS 17.1), có kiểm tra WebP, TIFF và DNG. Trang web không truy cập được IOKit. Không có XSLT | Các phép tính nặng trong trang web chậm hơn 2 đến 10 lần. Tệp PDF dùng làm hình ảnh trong trang web không hiển thị, iMessage không tự động hiển thị bản xem trước của thẻ Ví |
| 2 Tăng cường | Tắt WebGL, WebGPU, Web Audio và các tính năng web ít dùng. Không xem trước mô hình 3D. Không khôi phục bản sao lưu từ máy tính. AirDrop hỏi trước mỗi tệp | Một số trò chơi 3D, bản đồ, công cụ âm thanh và việc tải thư mục lên trên trang web không hoạt động, và một số cuộc gọi trong trình duyệt không có mã hóa đầu cuối. Muốn khôi phục thì phải cho phép trước; việc sao lưu vẫn hoạt động |
| 3 Mạnh | Tắt JIT và WebAssembly | Các phép tính nặng chậm hơn 4 đến 50 lần, và một vài ứng dụng web không hoạt động |
| 4 Tối đa | Chế độ phong tỏa của Apple cho trang web (iOS 16 trở lên). Tắt WebRTC. Không có Siri, Chế độ xem hôm nay và Tìm kiếm khi thiết bị đang khóa | Không có cuộc gọi trong trình duyệt, phông chữ web và lưu trữ ngoại tuyến; một số tính năng tải tệp lên không hoạt động. Một số trang web hiện đại trông không đầy đủ. Một số phép tính chậm hơn đến 100 lần |

</details>

¹ Không tính các bài kiểm tra con dùng web component, vốn không chạy trong Chế độ phong tỏa.

## Hạn chế

- Các lỗ hổng trong kernel, trong trình điều khiển và trong hầu hết dịch vụ hệ thống không được sửa. Trong đó có cả những lỗ hổng [được Dopamine và TrollStore sử dụng](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Kẻ tấn công đã có quyền root hoặc quyền truy cập kernel có thể tắt Hisn.
- Không có bảo vệ trong chế độ an toàn, hoặc sau khi khởi động lại cho đến khi bạn jailbreak lại.
- BlastDoor, tiến trình trong sandbox phân tích tin nhắn iMessage, không nạp tweak nên Hisn không chạy ở đó.
- Việc kiểm tra hình ảnh không chạy trong tiện ích mở rộng của ứng dụng, chẳng hạn tiện ích thông báo và chia sẻ của WhatsApp, Telegram và Signal.
- Các ứng dụng vẫn dùng UIWebView hoặc mang theo bộ giải mã hình ảnh riêng không được bảo vệ ở những phần đó.
- CVE-2023-43000, được Coruna dùng trên iOS 16.2 đến 16.5.1, chỉ được giảm thiểu, từ mức 3.
- Tính năng quét chỉ tìm các dấu vết đã công bố. Kết quả sạch không chứng minh rằng thiết bị chưa từng bị xâm nhập.

Hisn được thử nghiệm với các tệp thông thường và tệp sai định dạng, không phải với mã khai thác thật. Một CVE được tính là chưa sửa nếu phiên bản iOS của bạn chưa có bản sửa lỗi của Apple; Apple không công bố lỗi xuất hiện từ khi nào. Xem [TESTING.md](../TESTING.md).

## Báo cáo tương thích

Hisn dùng các hàm riêng tư của iOS, vốn thay đổi giữa các phiên bản, nên rất cần báo cáo từ các thiết bị khác, đặc biệt là từ iPad, thiết bị A8 đến A11, và iOS 15.0 đến 15.3, 17, 18 và 26 ([những báo cáo cần nhất](../VERSIONS.md#most-wanted-reports)).

1. Mở một trang web trong Safari và mở ứng dụng Tin nhắn, rồi vào **Cài đặt → Hisn → Giúp cải thiện Hisn**.
2. Kiểm tra nội dung. Nội dung chứa kiểu máy, phiên bản iOS và cài đặt của Hisn, nhưng không chứa ứng dụng, tài khoản hay tệp nào. Không có gì được gửi tự động.
3. Chạm **Tiếp tục trên GitHub**. Nếu không có tài khoản GitHub, hãy chạm **Sao chép hoặc chia sẻ** rồi gửi nội dung cho [@yousef_dev921](https://x.com/yousef_dev921) trên X.

[Sửa hoặc thêm CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Báo cáo sự cố](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Dòng lệnh

```
hisnctl status            cài đặt và các thành phần đã cài
hisnctl level 1|2|3|4     đặt mức bảo vệ
hisnctl verify            kiểm tra Hisn có hoạt động trong các ứng dụng đang chạy
hisnctl restart           đóng các ứng dụng tạm dừng vẫn dùng cài đặt cũ
hisnctl report            báo cáo tương thích cho thiết bị này
hisnctl audit             CVE đã biết mà phiên bản iOS này chưa sửa
hisnctl scan              tìm dấu vết bộ công cụ khai thác đã biết (chỉ đọc)
hisnctl check FILE        kiểm tra ảnh WebP, TIFF hoặc DNG, hoặc phông chữ
hisnctl harden --check    tìm quyền tệp và cài đặt SSH không an toàn
hisnctl disable | enable  tắt hoặc bật Hisn
```

`status`, `audit` và `check` chạy không cần root; các lệnh khác cần `sudo`. Hầu hết các lệnh hỗ trợ `--json`.

## Biên dịch

Bạn cần máy Mac có Xcode, [Theos](https://theos.dev) trong `~/theos`, `iPhoneOS16.5.sdk` từ [theos/sdks](https://github.com/theos/sdks) trong `~/theos/sdks`, và `brew install ldid xz`.

```
make package FINALPACKAGE=1
make test
```

[Đóng góp](../../CONTRIBUTING.md) · [Thêm một bản vá](../ADDING_A_FIX.md) · [Thiết kế](../DESIGN.md) · [Cơ sở dữ liệu CVE](../../db/README.md) · [Chính sách bảo mật](../../SECURITY.md) · [Nhật ký thay đổi](../../CHANGELOG.md)

## Ghi công

Dữ liệu CVE lấy từ thông báo bảo mật của Apple, các commit của WebKit, danh sách CISA KEV và báo cáo của Google Threat Intelligence. Bộ giải mã Brotli trong `fixes/brotli` là của Google. Hisn và bộ giải mã này được phát hành theo giấy phép MIT.

<p align="center">Nhà phát triển: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Được tạo ra với ❤️ tại Ả Rập Xê-út</sub></p>
