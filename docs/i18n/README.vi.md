<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Bảo vệ iPhone và iPad đã jailbreak trước nhiều lỗ hổng iOS đã biết.</b><br>Mã nguồn mở, dành cho jailbreak rootless. Không tệp nào của iOS hay của jailbreak bị thay đổi.</p>
<p align="center"><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Indonesia</a> · <b>Tiếng Việt</b> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></p>

<p align="center">
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/home-dark.png"><img src="../images/home.png" width="200" alt="Hisn trong Cài đặt"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/setup-dark.png"><img src="../images/setup.png" width="200" alt="Thiết lập cá nhân"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/levels-dark.png"><img src="../images/levels.png" width="200" alt="Mức bảo vệ"></picture>
<picture><source media="(prefers-color-scheme: dark)" srcset="../images/report-dark.png"><img src="../images/report.png" width="200" alt="Báo cáo lỗ hổng"></picture>
</p>

Điện thoại đã jailbreak thường ở lại phiên bản iOS cũ, nên các lỗ hổng mà Apple đã sửa sau đó vẫn còn mở. Hisn đóng hàng chục lỗ hổng trong số đó và làm cho nhiều lỗ hổng khác khó bị lợi dụng hơn: trong trang web, tin nhắn, hình ảnh và kết nối. Không có gì chạy liên tục trong nền.

> **Hisn không thay thế bản cập nhật iOS.** Phần lớn các lỗ hổng đã biết, nhất là trong nhân, không thể sửa được từ jailbreak. Với mỗi CVE, Hisn nói rõ mình có giúp được hay không.

## Phạm vi hỗ trợ

| iOS | Bộ xử lý |
|---|---|
| **15.0 đến 17.3.1** | tất cả |
| **17.4 đến 18.7.1** | đến A13 |
| **26.0 đến 26.0.1** | A12 và A13 |

Đây là các phiên bản mà Dopamine 3 hỗ trợ. Đã thử nghiệm trên iPhone 14 chạy iOS 16.5; với các phiên bản khác, chúng tôi đối chiếu mã nguồn Apple công bố. [Điều gì hoạt động trên phiên bản của bạn](../VERSIONS.md)

| Năm ghi nhận lỗ hổng | ≤ 2021 | 2022 | 2023 | 2024 | 2025 | 2026 | Tất cả |
|---|---|---|---|---|---|---|---|
| CVE trong cơ sở dữ liệu | <!--year:2021-->83<!----> | <!--year:2022-->287<!----> | <!--year:2023-->327<!----> | <!--year:2024-->300<!----> | <!--year:2025-->343<!----> | <!--year:2026-->865<!----> | <!--total-->2205<!----> |

## Chúng tôi cần bạn giúp

Đến nay Hisn mới chạy trên một thiết bị duy nhất. Cần nhất là báo cáo từ iPad, từ bộ xử lý A8 đến A11 và từ iOS 15.0 đến 15.3, 17, 18 và 26. [Những báo cáo cần nhất](../VERSIONS.md#most-wanted-reports)

1. Mở một trang web trong Safari và mở ứng dụng Tin nhắn. Sau đó mở **Cài đặt → Hisn → Giúp cải thiện Hisn**. Chỉ vài giây là bạn thấy những gì hoạt động trên phiên bản của mình.
2. Đọc nội dung. Hisn không tự gửi bất cứ thứ gì. Văn bản nêu kiểu máy, phiên bản iOS và cài đặt của Hisn, nhưng không nêu ứng dụng, tài khoản hay tệp nào.
3. Chạm **Tiếp tục trên GitHub**. Nếu không có tài khoản GitHub, hãy chạm **Sao chép hoặc chia sẻ** rồi gửi nội dung cho [@yousef_dev921](https://x.com/yousef_dev921) trên X.

Hai báo cáo không có vấn đề từ hai người khác nhau sẽ xác nhận một phiên bản cho một loại bộ xử lý.

[Sửa hoặc bổ sung một CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Báo cáo sự cố](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml) · [Thêm một bản sửa](../ADDING_A_FIX.md)

## Bốn mức

| | 1 Cân bằng | 2 Tăng cường | 3 Mạnh | 4 Tối đa |
|---|---|---|---|---|
| **Bạn nhận thấy gì** | Không có gì trên các trang thông thường | Tính năng web ít dùng bị tắt, không bị chậm | Ứng dụng web chậm hơn khoảng một phần ba | Trang web trông đơn giản hơn |
| **Đã đóng** | <!--16.5:1:blocked-->41<!----> | <!--16.5:2:blocked-->66<!----> | <!--16.5:3:blocked-->79<!----> | <!--16.5:4:blocked-->83<!----> |
| **Đã sửa** | <!--16.5:1:repaired-->6<!----> | <!--16.5:2:repaired-->5<!----> | <!--16.5:3:repaired-->5<!----> | <!--16.5:4:repaired-->5<!----> |
| **Đã làm khó hơn** | <!--16.5:1:reduced-->10<!----> | <!--16.5:2:reduced-->63<!----> | <!--16.5:3:reduced-->100<!----> | <!--16.5:4:reduced-->144<!----> |
| Đã dùng trong tấn công thực tế: đã đóng + đã sửa + đã làm khó hơn | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->4<!----> + <!--16.5:1:xreduced-->4<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->4<!----> + <!--16.5:2:xreduced-->6<!----> | <!--16.5:3:xblocked-->9<!----> + <!--16.5:3:xrepaired-->4<!----> + <!--16.5:3:xreduced-->8<!----> | <!--16.5:4:xblocked-->10<!----> + <!--16.5:4:xrepaired-->4<!----> + <!--16.5:4:xreduced-->8<!----> |
| Tính năng web hoạt động, trong 24 tính năng đã thử | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (không có Hisn: 15.4)¹ | 15.4 | như mức 1² | 10.5 | 8.8 |

Số liệu áp dụng cho iOS 16.5, phiên bản chưa có bản sửa cho <!--16.5:open-->1639<!----> CVE đã biết, trong đó <!--16.5:xopen-->37<!----> đã bị dùng trong tấn công thực tế. **Đã đóng:** cuộc tấn công không thể chạm tới lỗ hổng. **Đã sửa:** Hisn sửa chính lỗi đó trong ứng dụng, trang web và những dịch vụ hệ thống mà nó tiếp cận được; ở các dịch vụ khác, lỗi vẫn còn. **Đã làm khó hơn:** cuộc tấn công mất đi thứ nó cần, nhưng vẫn có thể tìm được cách khác. **[Từng CVE ở từng mức, và căn cứ của nhận định](../COVERAGE.md)**

Những lỗ hổng này đã bị dùng trong tấn công thực tế. Hisn đóng hoặc sửa chúng trên phần lớn các phiên bản iOS có lỗ hổng đó; **Báo cáo lỗ hổng** trong Cài đặt cho biết lỗ hổng nào liên quan đến phiên bản của bạn.

| Đã dùng trong tấn công thực tế | CVE |
|---|---|
| **Đã đóng** từ mức 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| **Đã đóng** từ mức 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435, CVE-2023-43010<!----> |
| **Đã đóng** ở mức 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| **Đã sửa** ở mọi mức | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373, CVE-2025-24200, CVE-2025-43200, CVE-2026-86950, CVE-2026-111497<!----> |

<details><summary>Từng mức làm gì</summary>

| Mức | Bổ sung | Bạn mất gì |
|---|---|---|
| **1 Cân bằng** | Bản sửa cho các lỗ hổng của chính iOS: chứng nhận máy chủ, dữ liệu web nén, vẽ chữ, hoạt ảnh trên trang web, bản sao lưu, tin nhắn iMessage gửi lại, USB khi điện thoại đang khóa. Chỉ các định dạng ảnh phổ biến trong Safari, Mail và ứng dụng nhắn tin (đến iOS 17.1). Ảnh WebP, TIFF và DNG được kiểm tra trước khi iOS mở. Trang web mất quyền truy cập trực tiếp vào phần cứng và các trình biên dịch JavaScript tối ưu | Các phép tính nặng trong trang web chậm hơn 2 đến 10 lần. Tệp PDF hiển thị dưới dạng hình ảnh trong trang web, tự động xem trước thẻ Ví trong iMessage, và XSLT |
| **2 Tăng cường** | Không có WebGL hay WebGPU, không có Web Audio, không có tính năng web ít dùng, không xem trước mô hình 3D, không khôi phục bản sao lưu từ máy tính, AirDrop hỏi trước mỗi tệp | Một số trò chơi và bản đồ 3D, công cụ âm thanh và việc tải thư mục lên trang web, cùng mã hóa đầu cuối trong một số cuộc gọi trên trình duyệt. Khôi phục từ máy tính, cho đến khi bạn cho phép; việc sao lưu vẫn hoạt động. Một lần chạm cho tệp AirDrop từ thiết bị của chính bạn |
| **3 Mạnh** | Không còn trình biên dịch JavaScript nào, không có WebAssembly | Các phép tính nặng chậm hơn 4 đến 50 lần, và một vài ứng dụng web ngừng hoạt động |
| **4 Tối đa** | Chế độ phong tỏa của Apple cho trang web (iOS 16 trở lên), không có WebRTC. Siri, Chế độ xem hôm nay và Tìm kiếm bị tắt khi điện thoại đang khóa | Cuộc gọi trong trình duyệt, phông chữ web, lưu trữ ngoại tuyến và việc tải lên cần đọc tệp của bạn. Một số trang web hiện đại hiển thị không đầy đủ. Một số phép tính chậm hơn đến 100 lần |

</details>

¹ Không tính các phần làm bằng web component, vốn không chạy trong Chế độ phong tỏa của Apple. ² Không đo ở mức 2, mức này dùng cùng trình biên dịch với mức 1.

**Thiết lập cá nhân** hỏi tối đa mười câu đơn giản, ví dụ bạn có gọi trong trình duyệt không, rồi chọn cài đặt theo câu trả lời của bạn. Mỗi lớp bảo vệ cũng có công tắc riêng trong **Nâng cao**.

## Cài đặt

1. Tải tệp `.deb` từ trang [Releases](https://github.com/Yousef-Dev921/Hisn/releases) rồi mở bằng Sileo hoặc Zebra, hoặc chạy `dpkg -i` với quyền root.
2. Trong ứng dụng jailbreak, chạm **Khởi động lại Userspace** một lần để các dịch vụ hệ thống cũng nhận được các bản sửa.
3. Mở **Cài đặt → Hisn** và trả lời các câu hỏi, hoặc bỏ qua.

Các trang hiển thị theo ngôn ngữ của điện thoại (16 ngôn ngữ). Sau khi thay đổi, Hisn đề nghị đóng các ứng dụng đang tạm dừng trong nền, để chúng chạy với cài đặt mới khi bạn mở lại. Ứng dụng đang dùng không bao giờ bị ảnh hưởng. Tuy nhiên, văn bản bạn chưa lưu hoặc chưa gửi trong một ứng dụng đang tạm dừng có thể bị mất.

Nếu một trang web hoặc ứng dụng hoạt động không đúng, trước hết hãy chọn mức thấp hơn. `hisnctl disable` tắt Hisn cho mọi ứng dụng bạn mở từ lúc đó. Nếu chính Hisn bị thoát đột ngột ba lần khi khởi động, Hisn sẽ tự tắt và Cài đặt sẽ báo cho bạn.

## Những điều Hisn không làm được

- Sửa lỗ hổng trong nhân, trong trình điều khiển hay trong hầu hết dịch vụ hệ thống. Trong đó có cả những lỗ hổng mà [chính Dopamine và TrollStore sử dụng](../DESIGN.md#flaws-that-the-jailbreak-and-trollstore-use-themselves).
- Ngăn kẻ tấn công đã kiểm soát được điện thoại.
- Bảo vệ trang web trong số ít ứng dụng cũ vẫn dùng UIWebView của Apple, các bộ giải mã ảnh mà ứng dụng mang theo, hoặc bất cứ thứ gì khi điện thoại đang ở chế độ an toàn, hoặc sau khi khởi động lại cho đến khi bạn bật lại jailbreak.
- Hoạt động bên trong BlastDoor, tiến trình cách ly nơi iOS đọc tin nhắn iMessage.
- Chứng minh điện thoại sạch. Kiểm tra an toàn chỉ tìm các dấu vết đã công bố của phần mềm gián điệp đã biết.

Một ví dụ về giới hạn: trên iOS 16.2 đến 16.5.1, bộ công cụ gián điệp Coruna xâm nhập qua CVE-2023-43000. Hisn làm việc đó khó hơn từ mức 3, nhưng không đóng được.

Không dùng mã khai thác thật nào để thử nghiệm: "đã đóng" nghĩa là tính năng chứa mã lỗi đã không còn hoặc dữ liệu độc hại đã bị từ chối, còn "đã sửa" nghĩa là mã đã sửa nằm đúng chỗ. "Chưa có bản sửa" không có nghĩa là đã chứng minh có lỗ hổng, vì Apple không cho biết lỗ hổng xuất hiện từ khi nào. [Đã thử những gì, và thử thế nào](../TESTING.md)

<details><summary><b>Dòng lệnh</b></summary>

```
hisnctl status            cài đặt và các phần đã cài
hisnctl level 1|2|3|4     chọn mức
hisnctl verify            Hisn có thực sự hoạt động trong các ứng dụng đang mở không?
hisnctl restart           đóng các ứng dụng tạm dừng vẫn dùng cài đặt cũ
hisnctl report            những gì hoạt động trên phiên bản iOS này, dạng văn bản để gửi
hisnctl audit             CVE đã biết mà phiên bản iOS của bạn chưa sửa
hisnctl scan              tìm dấu vết tấn công đã biết (không thay đổi gì)
hisnctl check FILE        kiểm tra ảnh WebP, TIFF, DNG hoặc phông chữ trước khi mở
hisnctl harden --check    quyền tệp rủi ro và cài đặt SSH
hisnctl disable | enable  tắt hoặc bật tất cả
```

`status`, `audit` và `check` chạy không cần root; các lệnh khác cần quyền root (`sudo`). Với `--json`, hầu hết các lệnh cho kết quả máy đọc được.

</details>

## Biên dịch và tham gia

Bạn cần máy Mac có Xcode, [Theos](https://theos.dev) trong `~/theos`, `brew install ldid xz` và `iPhoneOS16.5.sdk` từ [theos/sdks](https://github.com/theos/sdks) trong `~/theos/sdks`. Sau đó chạy `make package FINALPACKAGE=1`. `make test` chỉ cần Xcode và chạy mọi bài kiểm thử mà máy Mac thực hiện được.

[Đóng góp](../../CONTRIBUTING.md) · [Thêm một bản sửa](../ADDING_A_FIX.md) · [Báo cáo vấn đề bảo mật](../../SECURITY.md) · [Hisn hoạt động ra sao và vì sao](../DESIGN.md) · [Cơ sở dữ liệu CVE](../../db/README.md) · [Thay đổi](../../CHANGELOG.md)

Giấy phép MIT, áp dụng cả cho bộ giải mã brotli của Google trong `fixes/brotli`. Dữ liệu: thông báo bảo mật của Apple, commit của WebKit, danh sách lỗ hổng đã bị khai thác của CISA, và các báo cáo của Google về Coruna và DarkSword.

<p align="center">Nhà phát triển: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Được tạo ra với ❤️ tại Ả Rập Xê-út</sub></p>
