import 'package:flutter/material.dart';
import '../domain/importing.dart' show normalized;
import '../domain/models.dart';
import 'app.dart' show StatusChip;

/// One section of the in-app user guide.
class HelpTopic {
  const HelpTopic(this.title, this.icon, this.steps, {this.notes = const []});
  final String title;
  final IconData icon;

  /// Numbered steps, in the order the user does them.
  final List<String> steps;

  /// Rules and tips shown under the steps.
  final List<String> notes;

  String get _text =>
      normalized('$title ${steps.join(' ')} ${notes.join(' ')}');

  /// Every word of [query] appears, ignoring case and Vietnamese accents.
  bool matches(String query) => query
      .split(RegExp(r'\s+'))
      .map(normalized)
      .where((w) => w.isNotEmpty)
      .every(_text.contains);
}

const helpStatuses = <DeadlineStatus, String>{
  DeadlineStatus.overdue:
      'Đã qua hạn, hoặc ghi là đã hết (bảo hiểm Hết, Hết ĐK) mà chưa rõ ngày.',
  DeadlineStatus.upcoming:
      'Còn ít ngày hơn số ngày báo trước (mặc định 30 ngày; niên hạn 180 ngày).',
  DeadlineStatus.needsUpdate:
      'Chưa có hạn hoặc chưa có thông tin, hoặc đang chờ đối chiếu giấy tờ.',
  DeadlineStatus.valid: 'Còn hạn lâu hơn số ngày báo trước.',
  DeadlineStatus.done: 'Hạng mục làm một lần đã hoàn thành.',
  DeadlineStatus.excluded:
      'Bảo hiểm ACV mua tập trung hoặc Không áp dụng, hoặc thiết bị không còn đang sử dụng.',
};

const helpTopics = <HelpTopic>[
  HelpTopic(
    'Bắt đầu: tài khoản và phân quyền',
    Icons.manage_accounts_outlined,
    [
      'Lần mở đầu tiên: bấm Tạo tài khoản Quản trị, chép Mã khôi phục ra giấy rồi bấm "Tôi đã lưu mã khôi phục".',
      'Người khác bấm Đăng ký tài khoản ở màn hình đăng nhập rồi chờ duyệt.',
      'Quản trị duyệt ở Cài đặt → Quản trị → Quản lý tài khoản, chọn vai trò khi duyệt.',
      'Quên mật khẩu: bấm Quên mật khẩu ở màn hình đăng nhập và dùng mã khôi phục, hoặc nhờ Quản trị đặt lại.',
    ],
    notes: [
      'Vai trò: Quản trị làm được mọi việc; Cán bộ kỹ thuật thêm/sửa dữ liệu, xuất báo cáo và sao lưu; Chỉ xem chỉ xem và xuất báo cáo.',
      'Nên có ít nhất 2 tài khoản Quản trị để không bị khóa ngoài khi một người quên mật khẩu.',
      'Tự khóa khi không dùng: menu tài khoản → Hồ sơ của tôi.',
    ],
  ),
  HelpTopic(
    'Thêm thiết bị và hạng mục theo dõi',
    Icons.add_box_outlined,
    [
      'Bấm + Thêm thiết bị (trang Tổng quan hoặc Thiết bị) → Nhập thủ công.',
      'Điền tên thiết bị (bắt buộc), biển kiểm soát dạng CAH-xx-xxx, nhóm, loại, hãng/model, số khung, số động cơ và trạng thái quản lý.',
      'Ở phần Hạng mục theo dõi, bấm một nút loại (Bảo hiểm, Đăng kiểm/Kiểm định, Bảo dưỡng…) để thêm một dòng. Mỗi hạng mục một tên riêng; ghi hạn và Chu kỳ (tháng).',
      'Bấm Lưu thiết bị.',
      'Thêm hạng mục cho thiết bị đã có: trang Theo dõi hạn → Thêm hạng mục.',
    ],
    notes: [
      'Chỉ thêm những hạng mục áp dụng cho thiết bị. Một thiết bị có thể có nhiều hạng mục cùng loại với tên khác nhau, ví dụ Kiểm định cẩu, Kiểm định bình áp lực.',
      'Chu kỳ (tháng) dùng để tính hạn tiếp theo khi Gia hạn / Hoàn thành; 0 là làm một lần.',
      'Ngày ghi dd/MM/yyyy hoặc MM/yyyy. Hạn chỉ có tháng tính đến ngày cuối tháng đó.',
      'Để trống hạn: hạng mục ở trạng thái Cần cập nhật.',
      'Bảo hiểm có chế độ riêng: Có ngày hết hạn, ACV mua tập trung, Không áp dụng, Đã hết, Chưa có thông tin.',
    ],
  ),
  HelpTopic(
    'Nhập dữ liệu từ Excel',
    Icons.upload_file_outlined,
    [
      'Dữ liệu & báo cáo → Tải mẫu nhập Excel.',
      'Điền sheet Theo dõi, Phụ lục, Hạng mục theo dõi hoặc kết hợp; giữ nguyên tên cột. Sheet Hạng mục theo dõi: mỗi dòng một hạng mục, ghi Biển số (hoặc Tên phương tiện) để ghép đúng thiết bị.',
      'Dữ liệu & báo cáo → Nhập Excel / CSV (hoặc + Thêm thiết bị → Nhập dữ liệu từ file) rồi chọn file.',
      'Ở bảng Đối chiếu trước khi nhập, chọn cho mỗi dòng: Tạo thiết bị mới hoặc thiết bị cần ghép. Sửa các dòng LỖI trong file rồi nhập lại.',
    ],
    notes: [
      'Mọi ghép thiết bị đều phải chọn và xác nhận; app không tự đoán. STT không phải mã duy nhất.',
      'Biển số giữ nguyên như nguồn; app không tự chuyển CAH-10101 thành CAH-01-001.',
      'Ô "Không áp dụng" hoặc dấu - không tạo hạng mục; ô trống tạo hạng mục Cần cập nhật.',
      'Nhập tên, biển số, số khung, số động cơ dưới dạng văn bản để không mất số 0 đầu. File nhập tối đa 20 MB.',
    ],
  ),
  HelpTopic(
    'Theo dõi hạn',
    Icons.event_note_outlined,
    [
      'Trang Theo dõi hạn hiện mỗi thiết bị một dòng với trạng thái xấu nhất; bấm vào để xem từng hạng mục.',
      'Tìm theo tên thiết bị, biển số hoặc hạng mục.',
      'Bộ lọc: Nhóm, Loại hạng mục, Trạng thái, Đơn vị thực hiện, Trạng thái quản lý. Bật Gom theo đơn vị để chia nhóm.',
      'Sắp xếp: Hạn gần nhất, Tên thiết bị hoặc Biển số.',
    ],
    notes: [
      'Chỉ thiết bị Đang sử dụng được cảnh báo và tính vào thống kê.',
      'Thiết bị bàn giao, chuyển tăng cường hoặc hết niên hạn: đổi Trạng thái quản lý thay vì xóa để giữ lịch sử.',
    ],
  ),
  HelpTopic(
    'Gia hạn / Hoàn thành hạng mục',
    Icons.task_alt,
    [
      'Ở Theo dõi hạn, bấm Gia hạn / Hoàn thành trên hạng mục.',
      'Nhập Ngày thực hiện (ngày cụ thể), chi phí, đơn vị thực hiện và ghi chú.',
      'Bấm Xác nhận và ghi lịch sử.',
    ],
    notes: [
      'Hạn mới = chu kỳ tính từ hạn cũ (Bảo hiểm, Đăng kiểm/Kiểm định) hoặc từ ngày thực hiện (các loại khác).',
      'Hạng mục chu kỳ 0 chuyển sang Đã xong; các lần hoàn thành được ghi trong lịch sử.',
    ],
  ),
  HelpTopic(
    'Xác nhận dữ liệu cần đối chiếu',
    Icons.fact_check_outlined,
    [
      'Tổng quan → thẻ "… mốc cần xác nhận" → Xác nhận. Danh sách chỉ hiện các mốc cần xác nhận.',
      'Đối chiếu với giấy tờ, bấm biểu tượng Xác nhận dữ liệu trên hạng mục.',
      'Chọn Xác nhận đúng (giữ nguyên hạn) hoặc Sửa hạn.',
    ],
    notes: [
      'Khi nhập Excel, có thể đánh dấu các mốc đã quá hạn là "Cần xác nhận" để kiểm tra lại từng cái.',
    ],
  ),
  HelpTopic(
    'Hồ sơ thiết bị và lịch sử bảo trì',
    Icons.folder_open_outlined,
    [
      'Trang Thiết bị → bấm vào một thiết bị để xem thông tin, hạng mục và Hồ sơ thiết bị.',
      'Hồ sơ thiết bị: Thêm tệp (chọn được nhiều tệp) hoặc Thêm thư mục. Bấm tệp để mở.',
      'Menu ⋮ của thư mục: Thêm tệp vào đây, Thêm thư mục con, Đổi tên / chuyển, Xóa thư mục.',
      'Nút Lịch sử bảo trì / sửa chữa → Ghi công việc: nội dung, ngày thực hiện, chi phí, đơn vị và kết quả.',
    ],
    notes: [
      'Nhận mọi loại tệp trừ tệp chương trình, tối đa 100 MB mỗi tệp.',
      'Ghi sổ bảo trì không đổi hạn theo dõi; muốn gia hạn, dùng Gia hạn / Hoàn thành.',
    ],
  ),
  HelpTopic(
    'Báo cáo và kế hoạch đến hạn',
    Icons.summarize_outlined,
    [
      'Dữ liệu & báo cáo → Xuất báo cáo Excel: Bảng theo dõi kiểm định, bảo hiểm, bảo dưỡng; Phụ lục cấp biển kiểm soát; Danh sách hạng mục và lịch sử thực hiện.',
      'Kế hoạch đến hạn theo kỳ: chọn Kỳ kế hoạch (Tháng này, Tháng sau, Quý này, Quý sau) → Xuất kế hoạch đến hạn. Đánh dấu Kèm hạng mục đã quá hạn chưa xử lý nếu cần.',
    ],
    notes: [
      'Kế hoạch gom theo đơn vị thực hiện.',
      'Tên cơ quan và tên tổ/đội ở đầu báo cáo đặt trong Cài đặt.',
    ],
  ),
  HelpTopic(
    'Nhắc hạn bằng thông báo',
    Icons.notifications_active_outlined,
    [
      'Cài đặt → Theo dõi và nhắc hạn: đặt Báo trước (ngày) và Báo trước niên hạn (ngày).',
      'Bật mục "Bật thông báo khi ứng dụng đã đóng", chọn Giờ nhắc hằng ngày, bấm Lưu cài đặt.',
      'Cấp quyền khi máy hỏi rồi bấm Gửi thông báo thử.',
    ],
    notes: [
      'Android: cho phép thông báo và báo thức/lời nhắc, cho app chạy nền khi bị hạn chế pin; không dùng Buộc dừng ứng dụng.',
    ],
  ),
  HelpTopic(
    'Sao lưu, khôi phục và chuyển máy',
    Icons.backup_outlined,
    [
      'Dữ liệu & báo cáo → Sao lưu toàn bộ dữ liệu, đặt mật khẩu sao lưu (ít nhất 10 ký tự) và lưu file ra USB hoặc Drive. Nên làm hằng tháng.',
      'App tự sao lưu khi mở (Cài đặt → Sao lưu tự động), giữ 10 bản gần nhất trên máy.',
      'Khôi phục: Dữ liệu & báo cáo → Khôi phục từ bản sao lưu (file) hoặc Khôi phục từ bản sao lưu tự động.',
      'Chuyển máy: sao lưu ở máy cũ, cài app ở máy mới rồi khôi phục file đó.',
    ],
    notes: [
      'Khôi phục thay toàn bộ dữ liệu hiện tại.',
      'Mất mật khẩu sao lưu là không mở được file.',
    ],
  ),
  HelpTopic(
    'Cập nhật ứng dụng',
    Icons.system_update_outlined,
    [
      'Cài đặt → Cập nhật ứng dụng → Kiểm tra cập nhật.',
      'Tải về rồi cài. App tự sao lưu trước khi cài.',
      'Windows: app đóng cửa sổ, cập nhật rồi mở lại; hãy đóng các cửa sổ app khác. Android có thể hỏi quyền cài từ EquipmentManager.',
    ],
    notes: [
      'Bật Tự kiểm tra khi mở ứng dụng để được báo khi có bản mới.',
      'Windows: nếu SmartScreen cảnh báo, kiểm tra file tải đúng từ repo rồi chọn More info → Run anyway.',
    ],
  ),
];

/// The user guide, opened from the help button in the page header.
class HelpPage extends StatefulWidget {
  const HelpPage({super.key});
  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage> {
  final search = TextEditingController();
  final scroll = ScrollController();

  /// A new search shows its results from the top.
  void _searchChanged() {
    setState(() {});
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = search.text.trim();
    final topics = helpTopics.where((t) => t.matches(query)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Hướng dẫn sử dụng')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    controller: search,
                    onChanged: (_) => _searchChanged(),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      labelText: 'Tìm trong hướng dẫn',
                      hintText: 'Ví dụ: gia hạn, sao lưu, Excel',
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Xóa tìm kiếm',
                              onPressed: () {
                                search.clear();
                                _searchChanged();
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      if (query.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ý nghĩa trạng thái',
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 12),
                                for (final e in helpStatuses.entries)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 150,
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: StatusChip(e.key),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              top: 5,
                                            ),
                                            child: Text(e.value),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      if (topics.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Không có mục nào khớp. Thử từ khóa khác.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      for (final t in topics)
                        Card(
                          // A new search re-expands the matching topics.
                          key: ValueKey('${t.title}|${query.isNotEmpty}'),
                          clipBehavior: Clip.antiAlias,
                          child: ExpansionTile(
                            leading: Icon(t.icon),
                            title: Text(t.title),
                            initiallyExpanded: query.isNotEmpty,
                            childrenPadding: const EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              16,
                            ),
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              for (var n = 0; n < t.steps.length; n++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 11,
                                        child: Text(
                                          '${n + 1}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(t.steps[n])),
                                    ],
                                  ),
                                ),
                              for (final note in t.notes)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 18,
                                        color: theme.colorScheme.primary,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          note,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
