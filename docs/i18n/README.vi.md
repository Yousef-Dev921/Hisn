<p align="center"><img src="../images/icon.png" width="104" alt=""></p>
<h1 align="center">Hisn · حصن</h1>
<p align="center"><b>Tweak bảo mật cho jailbreak rootless:<br>bản vá và biện pháp giảm thiểu cho các lỗ hổng iOS đã biết.</b><br>iPhone và iPad · iOS 15.0 đến 18.7.1 và 26.0 đến 26.0.1</p>
<p align="center"><a href="#cài-đặt"><b>Cài đặt</b></a> · <a href="#tính-năng">Tính năng</a> · <a href="#mức-bảo-vệ">Mức bảo vệ</a> · <a href="#hạn-chế">Hạn chế</a> · <a href="../COVERAGE.md">Danh sách CVE</a> · <a href="#tài-liệu">Tài liệu</a></p>
<p align="center"><sub><a href="../../README.md">English</a> · <a href="README.ar.md">العربية</a> · <a href="README.zh-Hans.md">简体中文</a> · <a href="README.zh-Hant.md">繁體中文</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.pt-BR.md">Português (Brasil)</a> · <a href="README.ru.md">Русский</a> · <a href="README.tr.md">Türkçe</a> · <a href="README.hi.md">हिन्दी</a> · <a href="README.id.md">Bahasa Indonesia</a> · <b>Tiếng Việt</b> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a></sub></p>

Thiết bị đã jailbreak thường ở lại phiên bản iOS cũ, nên các lỗ hổng mà Apple đã sửa sau đó vẫn còn mở. Hisn bảo vệ các phần của iOS xử lý dữ liệu không đáng tin cậy: WebKit, giải mã hình ảnh, iMessage, TLS, AirDrop và bản sao lưu.

Số CVE mà Hisn xử lý, tính trên mọi phiên bản iOS được hỗ trợ và mọi mức bảo vệ:

<div align="center">

| CVE được xử lý | Được chặn hoặc vá | Được xử lý và đã bị khai thác |
|:---:|:---:|:---:|
| **<!--covered-->188<!---->** | **<!--stopped-->149<!---->** | **<!--xcovered-->28<!---->** |

</div>

Các CVE được xử lý mà không được chặn hoặc vá thì được giảm thiểu.

Khi Hisn chỉ tắt một tính năng hoặc trình biên dịch và không có gì cho thấy việc này ảnh hưởng đến một CVE, đó là gia cố chung: CVE đó không được tính là đã xử lý.

> [!IMPORTANT]
> Hisn không thay thế bản cập nhật iOS. Các lỗ hổng kernel và hầu hết lỗi trong dịch vụ hệ thống không thể sửa được bằng một tweak.

## Tính năng

Bốn mức bảo vệ, từ không có thay đổi rõ rệt khi dùng bình thường đến Chế độ phong tỏa của Apple cho trang web. Mỗi lớp bảo vệ cũng có công tắc riêng.

| Lĩnh vực | Hisn làm gì |
|---|---|
| **Gia cố WebKit** | Tắt các trình biên dịch JIT tối ưu hóa ở mọi mức, tắt hoàn toàn JIT từ mức 3, và tắt WebGL, Web Audio, WebRTC, XSLT cùng các tính năng khác tùy theo mức |
| **Bản vá** | Bản vá trong bộ nhớ cho các lỗ hổng trong thư viện của Apple, ví dụ chứng chỉ TLS (CVE-2026-114015), Brotli (CVE-2026-111497), hiển thị phông chữ (CVE-2026-86950) và iMessage (CVE-2025-43200). Trong số này, chỉ bản vá TLS được tính là đã vá; các bản còn lại được tính là đã giảm thiểu, và bản cho iMessage dựa trên một phân tích của bên ngoài về bản sửa lỗi của Apple. |
| **Hình ảnh** | Trong trang web, Mail, Tin nhắn, WhatsApp, Telegram và Signal, tệp WebP, TIFF và DNG được kiểm tra trước khi iOS giải mã. Đến iOS 17.1, ở những nơi đó chỉ mở được các định dạng ảnh phổ biến |
| **Báo cáo lỗ hổng** | Báo cáo trạng thái của từng CVE mà phiên bản iOS của bạn chưa sửa, từ cơ sở dữ liệu <!--total-->2205<!----> CVE trong các thông báo bảo mật của Apple, chủ yếu từ 2021 trở đi |
| **Quét bảo mật** | Quét các dấu vết đã công bố của bộ công cụ khai thác Coruna và chuỗi khai thác DarkSword, mật khẩu mặc định, cài đặt SSH và quyền tệp |

- Không có daemon luôn chạy, và không tệp hệ thống nào của iOS bị thay đổi.
- Chủ sở hữu và quyền của các tệp jailbreak chỉ thay đổi khi bạn chạy `sudo hisnctl harden --fix` (`--undo` khôi phục lại).
- Một số lớp bảo vệ thay đổi cài đặt sẵn có của Apple trong iOS, và khi gỡ Hisn các cài đặt đó được trả lại như cũ.
- Mức 1 có điểm Speedometer 3.0 bằng với thiết bị không có Hisn.
- Phần cài đặt có 16 ngôn ngữ, và `hisnctl` dành cho dòng lệnh.

## Phiên bản được hỗ trợ

| iOS | Bộ xử lý |
|---|---|
| 15.0 đến 17.3.1 | tất cả |
| 17.4 đến 18.7.1 | đến A13 |
| 26.0 đến 26.0.1 | A12 và A13 |

Đây là các phiên bản mà Dopamine 3 hỗ trợ. Hisn đã được thử nghiệm trên iPhone 14 chạy iOS 16.5 với Dopamine 3.0.13; các jailbreak khác, như palera1n (rootless) và RootHide, chưa được thử nghiệm. Việc hỗ trợ các phiên bản khác dựa trên mã nguồn WebKit và các SDK mà Apple công bố; xem [những gì dự kiến hoạt động trên từng phiên bản](../VERSIONS.md).

## Cài đặt

Hisn cần một jailbreak rootless có ElleKit và PreferenceLoader.

1. Tải tệp `.deb` từ [bản phát hành mới nhất](https://github.com/Yousef-Dev921/Hisn/releases/latest) rồi cài bằng Sileo hoặc Zebra, hoặc chạy `dpkg -i` với quyền root.
2. Chạm **Khởi động lại Userspace** trong ứng dụng jailbreak để các dịch vụ hệ thống đang chạy cũng được vá.
3. Mở **Cài đặt → Hisn** và chọn một mức, hoặc để **Thiết lập nhanh** chọn cài đặt qua tối đa 10 câu hỏi.

Sau khi thay đổi, bạn phải mở lại các ứng dụng đang mở. Hisn có thể đóng giúp bạn những ứng dụng đang tạm dừng trong nền.

### Khắc phục sự cố

- Nếu một trang web hoặc ứng dụng ngừng hoạt động, hãy chọn mức thấp hơn hoặc tắt riêng một lớp bảo vệ trong **Nâng cao**.
- `sudo hisnctl disable` tắt Hisn; trong các ứng dụng đang mở, Hisn vẫn hoạt động cho đến khi chúng được mở lại.
- Hisn sẽ tự tắt nếu việc khởi động của nó gây ra ba lần crash trong vòng 24 giờ.
- Crash của các ứng dụng từ App Store và ứng dụng sideload, trừ WhatsApp, Telegram và Signal, không được tính, để một ứng dụng không thể làm tắt lớp bảo vệ; nếu một ứng dụng như vậy không mở được nữa, hãy tắt **Bảo vệ** trong **Cài đặt → Hisn** hoặc chạy `sudo hisnctl disable`.

### Gỡ cài đặt

Gỡ Hisn trong Sileo hoặc Zebra, rồi khởi động lại userspace. Khi gỡ, các cài đặt iOS mà Hisn đã thay đổi cũng được trả lại. Nếu bạn đã chạy `hisnctl harden --fix` và muốn lấy lại quyền tệp cũ, hãy chạy `sudo hisnctl harden --undo` trước khi gỡ Hisn.

> [!WARNING]
> Hãy gỡ Hisn trước khi gỡ jailbreak. Nếu không, mức 4 sẽ để Chế độ phong tỏa cho trang web vẫn bật, Siri, chế độ xem Hôm nay và Tìm kiếm vẫn tắt trên Màn hình khóa, và từ mức 2, AirDrop vẫn tiếp tục hỏi trước mỗi tệp.

## Mức bảo vệ

| | 1 Cân bằng | 2 Tăng cường | 3 Mạnh | 4 Tối đa |
|---|---|---|---|---|
| Thay đổi rõ rệt | Không có trên các trang thông thường | Tắt đồ họa 3D và công cụ âm thanh trên trang web, AirDrop luôn hỏi, không khôi phục từ máy tính | Ứng dụng web chậm hơn khoảng 30% | Trang web trông đơn giản hơn |
| CVE đã chặn | <!--16.5:1:blocked-->42<!----> | <!--16.5:2:blocked-->64<!----> | <!--16.5:3:blocked-->76<!----> | <!--16.5:4:blocked-->80<!----> |
| CVE đã vá | <!--16.5:1:repaired-->1<!----> | <!--16.5:2:repaired-->1<!----> | <!--16.5:3:repaired-->1<!----> | <!--16.5:4:repaired-->1<!----> |
| CVE đã giảm thiểu | <!--16.5:1:reduced-->14<!----> | <!--16.5:2:reduced-->20<!----> | <!--16.5:3:reduced-->21<!----> | <!--16.5:4:reduced-->34<!----> |
| Đã bị khai thác trong thực tế: đã chặn + đã vá + đã giảm thiểu | <!--16.5:1:xblocked-->8<!----> + <!--16.5:1:xrepaired-->0<!----> + <!--16.5:1:xreduced-->8<!----> | <!--16.5:2:xblocked-->8<!----> + <!--16.5:2:xrepaired-->0<!----> + <!--16.5:2:xreduced-->9<!----> | <!--16.5:3:xblocked-->8<!----> + <!--16.5:3:xrepaired-->0<!----> + <!--16.5:3:xreduced-->10<!----> | <!--16.5:4:xblocked-->9<!----> + <!--16.5:4:xrepaired-->0<!----> + <!--16.5:4:xreduced-->11<!----> |
| CVE chỉ có gia cố chung (không được tính) | <!--16.5:1:general-->0<!----> | <!--16.5:2:general-->37<!----> | <!--16.5:3:general-->73<!----> | <!--16.5:4:general-->90<!----> |
| Tính năng web hoạt động, trong 24 tính năng đã thử nghiệm | 24 | 22 | 21 | 16 |
| Speedometer 3.0 (15.4 khi không có Hisn)¹ | 15.4 | cùng JIT như mức 1 | 10.5 | 8.8 |

Số liệu áp dụng cho iOS 16.5, phiên bản chưa có bản sửa lỗi của Apple cho <!--16.5:open-->1642<!----> CVE đã biết, trong đó <!--16.5:xopen-->38<!----> CVE đã bị khai thác trong thực tế.

¹ Không tính các bài kiểm tra con dùng web component, vốn không chạy trong Chế độ phong tỏa.

<details><summary><b>Từng mức thay đổi những gì</b></summary>

| Mức | Bảo vệ | Đánh đổi |
|---|---|---|
| 1 Cân bằng | Mọi bản vá. Tắt các trình biên dịch JIT tối ưu hóa. Chỉ các định dạng ảnh phổ biến (đến iOS 17.1), có kiểm tra WebP, TIFF và DNG. Trang web không truy cập được IOKit (iOS 16 trở lên). Không có XSLT | Các phép tính nặng trong trang web chậm hơn 2 đến 10 lần. Tệp PDF dùng làm hình ảnh trong trang web không hiển thị (iOS 16 trở lên), iMessage không tự động hiển thị bản xem trước của thẻ Ví, mặt đồng hồ và đơn hàng. Một số trang XML cũ bị mất định dạng (XSLT) |
| 2 Tăng cường | Tắt WebGL, WebGPU, Web Audio và các tính năng web ít dùng. Không xem trước tệp 3D USDZ và Reality. Không khôi phục bản sao lưu từ máy tính. AirDrop hỏi trước mỗi tệp | Một số trò chơi 3D, bản đồ, công cụ âm thanh và việc tải thư mục lên trên trang web không hoạt động, và một số cuộc gọi trong trình duyệt không có mã hóa đầu cuối. Muốn khôi phục thì phải cho phép trước; việc sao lưu vẫn hoạt động |
| 3 Mạnh | Tắt JIT và WebAssembly | Các phép tính nặng chậm hơn 4 đến 50 lần, và một vài ứng dụng web không hoạt động |
| 4 Tối đa | Chế độ phong tỏa của Apple cho trang web (iOS 16 trở lên). Tắt WebRTC. Không có Siri, chế độ xem Hôm nay và Tìm kiếm khi thiết bị đang khóa | Không có cuộc gọi trong trình duyệt, phần lớn phông chữ web không tải được, không có lưu trữ ngoại tuyến, một số tính năng tải tệp lên không hoạt động. Công thức toán hiện dưới dạng văn bản thuần, các định dạng video và hình ảnh ít phổ biến không tải được. Một số trang web hiện đại trông không đầy đủ. Một số phép tính chậm hơn đến 100 lần |

</details>

### Ý nghĩa của các trạng thái

| Trạng thái | Ý nghĩa |
|---|---|
| Đã chặn | Không thể tiếp cận mã có lỗ hổng qua đường tấn công mà Hisn xử lý, hoặc dữ liệu sai định dạng bị từ chối trước khi đến được đó |
| Đã vá | Hisn sửa lỗi trong bộ nhớ, ở ứng dụng, trang web và hầu hết dịch vụ hệ thống. Các dịch vụ không nạp tweak vẫn có lỗ hổng |
| Đã giảm thiểu | Khó tấn công hơn, chứ chưa được sửa. Hisn đóng một đường dẫn đến lỗi, hoặc loại bỏ thứ mà một cuộc tấn công vào lỗi đó cần đến, và có thông tin đã biết về CVE này cho thấy điều đó có tác dụng. Cuộc tấn công vẫn có thể thành công |
| Gia cố chung | Hisn đã tắt một tính năng hoặc trình biên dịch, nhưng không có gì cho thấy việc này tạo ra khác biệt nào đối với lỗi này. Nó không được tính là đã giảm thiểu hay đã xử lý: hãy coi CVE này vẫn còn mở |

Việc tắt các thành phần cũng có thể bảo vệ trước những lỗi trong đó chưa được công khai. [Danh sách CVE](../COVERAGE.md) liệt kê mọi CVE mà Hisn xử lý hoặc phát hiện được, kèm trạng thái ở mỗi mức và căn cứ, cùng những CVE đã bị khai thác trong thực tế mà Hisn không xử lý trên iOS 16.5. `hisnctl audit --all` liệt kê mọi CVE mà phiên bản iOS của bạn chưa sửa. [NOT_COVERED.md](../NOT_COVERED.md) liệt kê những CVE mà Hisn không bao quát trên bất kỳ phiên bản iOS nào; những CVE chỉ được bao quát trên một số phiên bản không có trong đó.

<details><summary><b>Các phần của iOS có nhiều CVE được xử lý nhất, tính trên mọi phiên bản được hỗ trợ</b></summary>

*Apple thường chỉ ghi "WebKit"; các tính năng nêu ở đây là do Hisn suy ra từ bản sửa lỗi, không phải công bố của Apple.*

<!--parts-->

| Thành phần | Bảo vệ (Mức) | CVE |
|---|---|---|
| **Trình biên dịch JIT tối ưu**<br>Chuyển mã trang web được dùng thường xuyên thành mã máy chạy rất nhanh. | JavaScript JIT: Chỉ Baseline (1) | Đã chặn: 57, Đã giảm thiểu: 2 |
| **WebAssembly**<br>Chạy mã đã biên dịch trên trang web với tốc độ cao, ví dụ trong trò chơi. | JavaScript JIT: Tắt (3) | Đã chặn: 32 |
| **WebGL**<br>Vẽ đồ họa 3D trên trang web, ví dụ trong trò chơi và bản đồ. | Đã tắt: Đồ họa 3D (2)<br>Không gian màu WebGL (1)<br>Chế độ phong tỏa cho trang web (4) | Đã chặn: 11, Đã giảm thiểu: 3 |
| **Siri**<br>Lắng nghe yêu cầu bằng giọng nói, trả lời câu hỏi và điều khiển ứng dụng. | Tắt Siri và chế độ xem Hôm nay khi khóa (4) | Đã giảm thiểu: 13 |
| **Web Audio**<br>Tạo và biến đổi âm thanh trên trang web, ví dụ trong trò chơi và công cụ âm nhạc. | Đã tắt: Xử lý âm thanh (2) | Đã chặn: 9 |
| **XSLT**<br>Định dạng các trang XML, ví dụ trên trang web cũ và trong một số nguồn tin RSS. | Đã tắt: Trang XML có định dạng (1) | Đã chặn: 7, Đã giảm thiểu: 1 |
| **WebGPU**<br>Cho phép trang web dùng chip đồ họa cho đồ họa 3D và tính toán. | Đã tắt: Đồ họa 3D (2) | Đã chặn: 7 |
| **WebRTC**<br>Giúp thực hiện cuộc gọi thoại và video ngay trong trình duyệt. | Đã tắt: Cuộc gọi trong trình duyệt (4)<br>Đã tắt: Tính năng web ít dùng (2) | Đã chặn: 5, Đã giảm thiểu: 1 |

<!--/parts-->

</details>

<details><summary><b>CVE đã bị khai thác trong thực tế mà Hisn chặn hoặc vá</b></summary>

Trên các phiên bản được hỗ trợ. **Báo cáo lỗ hổng** trong Cài đặt cho biết CVE nào ảnh hưởng đến phiên bản của bạn.

| Trạng thái | CVE |
|---|---|
| Đã chặn từ mức 1 | <!--used:1:blocked-->CVE-2022-42856, CVE-2023-23529, CVE-2023-32439, CVE-2023-37450, CVE-2023-41993, CVE-2023-42917, CVE-2024-23222, CVE-2024-44308, CVE-2025-43529, CVE-2026-125350<!----> |
| Đã chặn từ mức 3 | <!--used:3:blocked-->CVE-2022-48503, CVE-2023-32435<!----> |
| Đã chặn ở mức 4 | <!--used:4:blocked-->CVE-2022-2294, CVE-2023-5217<!----> |
| Đã vá ở mọi mức | <!--used:1:repaired-->CVE-2022-22620, CVE-2023-32373<!----> |

</details>

## Hạn chế

- Các lỗ hổng trong kernel, trong trình điều khiển và trong hầu hết dịch vụ hệ thống không được sửa. Trong đó có cả những lỗ hổng [được Dopamine và TrollStore sử dụng](../DESIGN.md#vulnerabilities-used-by-dopamine-and-trollstore).
- Kẻ tấn công đã chạy được mã bên ngoài sandbox của ứng dụng, hoặc đã có quyền root hay quyền truy cập kernel, có thể tắt Hisn.
- Không có bảo vệ trong chế độ an toàn, hoặc sau khi khởi động lại cho đến khi bạn jailbreak lại.
- BlastDoor, tiến trình trong sandbox phân tích tin nhắn iMessage, không nạp tweak nên Hisn không chạy ở đó.
- Tiến trình GPU của WebKit, nhiều khả năng là nơi vẽ chữ của trang web, không nạp tweak. Bản vá phông chữ (CVE-2026-86950) không đến được đó.
- Từ iOS 17, phông chữ nằm trong ảnh SVG vẫn có thể tải được ở mức 4.
- Việc kiểm tra hình ảnh không chạy trong tiện ích mở rộng của ứng dụng, chẳng hạn tiện ích thông báo và chia sẻ của WhatsApp, Telegram và Signal.
- Các ứng dụng vẫn dùng UIWebView hoặc mang theo bộ giải mã hình ảnh riêng không được bảo vệ ở những phần đó.
- AirDrop: Hisn vá lỗi chứng chỉ (CVE-2026-114015), nhưng không vá cách thứ hai mà người gửi lạ có thể dùng, cách này đến tháng 12 năm 2026 vẫn chưa được Apple sửa, và Hisn không giúp được nếu khóa AirDrop của bạn đã bị đánh cắp. Hãy đặt AirDrop thành Không nhận khi bạn không dùng ([chi tiết](../DESIGN.md#airdrop)).
- CVE-2023-43000, được Coruna sử dụng trên iOS 16.2 đến 16.5.1, không được xử lý: từ mức 3 chỉ có gia cố chung, vốn không được tính.
- Tính năng quét chỉ tìm các dấu vết đã công bố. Kết quả sạch không chứng minh rằng thiết bị chưa từng bị xâm nhập.

Hisn được thử nghiệm với các tệp thông thường và tệp sai định dạng, không phải với mã khai thác thật. Một CVE được tính là chưa sửa nếu phiên bản iOS của bạn chưa có bản sửa lỗi của Apple; Apple không công bố lỗi xuất hiện từ khi nào. Xem [Hisn được thử nghiệm thế nào](../TESTING.md).

## Báo cáo tương thích

Hisn dùng các hàm riêng tư của iOS, vốn thay đổi giữa các phiên bản, nên rất cần báo cáo từ các thiết bị khác, đặc biệt là từ iPad, thiết bị A8 đến A11, và iOS 15.0 đến 15.3, 17, 18 và 26 ([những báo cáo cần nhất](../VERSIONS.md#most-wanted-reports)).

1. Mở một trang web trong Safari và mở ứng dụng Tin nhắn, rồi vào **Cài đặt → Hisn → Giúp cải thiện Hisn**.
2. Kiểm tra nội dung. Nội dung chứa kiểu máy và bộ xử lý, phiên bản iOS và jailbreak, cài đặt của Hisn, những gì hoạt động trên thiết bị của bạn và số ảnh cùng dữ liệu khác mà Hisn đã từ chối, nhưng không chứa tên ứng dụng, tài khoản hay tệp nào. Không có gì được gửi tự động.
3. Chạm **Tiếp tục trên GitHub**. Nếu không có tài khoản GitHub, hãy chạm **Sao chép hoặc chia sẻ** rồi gửi nội dung cho [@yousef_dev921](https://x.com/yousef_dev921) trên X.

Biểu mẫu: [Báo cáo tương thích](https://github.com/Yousef-Dev921/Hisn/issues/new?template=version.yml) · [Đính chính hoặc thêm CVE](https://github.com/Yousef-Dev921/Hisn/issues/new?template=claim.yml) · [Báo cáo sự cố](https://github.com/Yousef-Dev921/Hisn/issues/new?template=problem.yml)

## Dòng lệnh

| Lệnh | Tác dụng |
|---|---|
| `hisnctl status` | Cài đặt và các thành phần đã cài |
| `hisnctl level 1\|2\|3\|4` | Đặt mức bảo vệ |
| `hisnctl verify` | Kiểm tra Hisn có hoạt động trong các ứng dụng đang chạy |
| `hisnctl restart` | Đóng các ứng dụng tạm dừng vẫn dùng cài đặt cũ |
| `hisnctl report` | Báo cáo tương thích cho thiết bị này |
| `hisnctl audit` | CVE đã biết mà phiên bản iOS này chưa sửa |
| `hisnctl scan` | Tìm dấu vết chuỗi khai thác đã biết (chỉ đọc) |
| `hisnctl check FILE` | Kiểm tra ảnh WebP, TIFF hoặc DNG, hoặc phông chữ |
| `hisnctl harden --check` | Tìm quyền tệp không an toàn, mật khẩu mặc định, cài đặt SSH rủi ro và máy chủ gỡ lỗi |
| `hisnctl harden --fix` | Đổi chủ sở hữu và quyền của các tệp jailbreak |
| `hisnctl harden --undo` | Khôi phục chủ sở hữu và quyền cũ |
| `hisnctl disable \| enable` | Tắt hoặc bật Hisn |

`status`, `audit` và `check` chạy không cần root; các lệnh khác cần `sudo`. Hầu hết các lệnh hỗ trợ `--json`.

## Biên dịch

Bạn cần máy Mac có Xcode, [Theos](https://theos.dev) trong `~/theos`, `iPhoneOS16.5.sdk` từ [theos/sdks](https://github.com/theos/sdks) trong `~/theos/sdks`, và `brew install ldid xz`.

```sh
make package FINALPACKAGE=1
make test
```

## Tài liệu

| Trang | Nội dung |
|---|---|
| [Danh sách CVE](../COVERAGE.md) | Mọi CVE mà Hisn xử lý hoặc phát hiện được, kèm trạng thái ở mỗi mức và căn cứ |
| [Phiên bản được hỗ trợ](../VERSIONS.md) | Những gì dự kiến hoạt động trên từng phiên bản iOS và các báo cáo đang cần |
| [Thiết kế](../DESIGN.md) | Hisn hoạt động thế nào |
| [Thử nghiệm](../TESTING.md) | Đã thử nghiệm những gì, bằng cách nào, và những gì chưa |
| [Cơ sở dữ liệu CVE](../../db/README.md) | Nguồn dữ liệu và quy tắc của từng trạng thái |
| [Thêm một bản vá](../ADDING_A_FIX.md) | Cách thêm bản vá hoặc lớp bảo vệ |
| [Đóng góp](../../CONTRIBUTING.md) | Cách giúp đỡ, biên dịch và thử nghiệm |
| [Chính sách bảo mật](../../SECURITY.md) | Cách báo cáo riêng tư một lỗ hổng trong Hisn |
| [Nhật ký thay đổi](../../CHANGELOG.md) | Những thay đổi ở mỗi phiên bản |
| [Giấy phép](../../LICENSE) | MIT |

## Ghi công

Dữ liệu CVE lấy từ thông báo bảo mật của Apple, các commit của WebKit, danh sách CISA KEV, cùng báo cáo của Google Threat Intelligence và Kaspersky. Một số bản vá dựa trên nghiên cứu công khai của [Calif](https://calif.io/research/airdrop) (AirDrop và hiển thị phông chữ), các tác giả của BoringSSLCertFix và cve-2026-114015-fix (chứng chỉ TLS), Quarkslab (CVE-2025-24200) và jaybird1291 (CVE-2025-43200); việc kiểm tra nhật ký tắt máy làm theo phương pháp iShutdown của Kaspersky. Bộ giải mã Brotli trong `fixes/brotli` là của Google. Hisn và bộ giải mã này được phát hành theo [giấy phép MIT](../../LICENSE).

<p align="center">Nhà phát triển: <a href="https://x.com/yousef_dev921">@yousef_dev921</a></p>
<p align="center"><sub>Được tạo ra với ❤️ tại Ả Rập Xê-út</sub></p>
