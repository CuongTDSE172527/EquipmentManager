# Luồng hoạt động của EquipmentManager theo tệp mã nguồn

Tài liệu cho người bảo trì mã. Mỗi luồng ghi theo dạng `tệp → hàm`, đường dẫn tính từ thư mục gốc repo. Cập nhật đến bản 0.4.4.

Nguyên tắc chung: giao diện (`lib/ui`) không ghi database trực tiếp. Mọi thao tác ghi đi qua `AppController` (kiểm tra quyền), rồi `EquipmentRepository` (transaction, nhật ký thao tác, hàng đợi đồng bộ). Quy tắc nghiệp vụ nằm trong `lib/domain` và không đụng tới giao diện hay tệp.

```
Giao diện (lib/ui) ──► AppController (lib/ui/controller.dart) ──► EquipmentRepository (lib/data/database.dart) ──► SQLite
                              │
                              ├──► Nghiệp vụ (lib/domain)
                              └──► Dịch vụ hệ điều hành (lib/services)
```

## 0. Bản đồ tệp

| Tệp | Vai trò |
|---|---|
| [lib/main.dart](../lib/main.dart) | Điểm vào: mở DB, nạp dữ liệu, chạy app hoặc chế độ `--notify-only` |
| [lib/ui/app.dart](../lib/ui/app.dart) | Khung app, 5 trang, Theo dõi hạn, chi tiết thiết bị, tự khóa |
| [lib/ui/auth_screens.dart](../lib/ui/auth_screens.dart) | Đăng nhập, đăng ký, quên mật khẩu (`AuthGate`) |
| [lib/ui/controller.dart](../lib/ui/controller.dart) | `AppController`: dữ liệu trong RAM, kiểm tra quyền, gọi repository |
| [lib/ui/forms.dart](../lib/ui/forms.dart) | Form thiết bị (kèm hạng mục), form hạng mục, Gia hạn / Hoàn thành |
| [lib/ui/attachments_section.dart](../lib/ui/attachments_section.dart) | Hồ sơ thiết bị (tệp, thư mục) |
| [lib/ui/service_history_page.dart](../lib/ui/service_history_page.dart) | Sổ bảo trì / sửa chữa |
| [lib/ui/data_page.dart](../lib/ui/data_page.dart) | Nhập Excel, xuất báo cáo, sao lưu / khôi phục |
| [lib/ui/settings_page.dart](../lib/ui/settings_page.dart) | Cài đặt, nhắc hạn, công cụ Quản trị |
| [lib/ui/accounts_page.dart](../lib/ui/accounts_page.dart) | Quản lý tài khoản |
| [lib/ui/update_card.dart](../lib/ui/update_card.dart) | Kiểm tra, tải, cài cập nhật |
| [lib/domain/models.dart](../lib/domain/models.dart) | `Equipment`, `DeadlineItem`, `HistoryLog`, `ServiceRecord`, `Attachment`, `AppSettings` |
| [lib/domain/deadlines.dart](../lib/domain/deadlines.dart) | `statusOf`, `effectiveDue`, `completeItem`, `trackedDeadlines` |
| [lib/domain/importing.dart](../lib/domain/importing.dart) | Phân tích sheet Excel/CSV, ghép thiết bị |
| [lib/domain/planning.dart](../lib/domain/planning.dart) | Kế hoạch đến hạn theo tháng/quý |
| [lib/domain/accounts.dart](../lib/domain/accounts.dart), [security.dart](../lib/domain/security.dart) | Vai trò, quyền, băm mật khẩu |
| [lib/domain/updates.dart](../lib/domain/updates.dart) | Phiên bản, chọn bản cập nhật phù hợp |
| [lib/data/database.dart](../lib/data/database.dart) | SQLite (Drift, schema 4): bảng, transaction, nhật ký, hàng đợi đồng bộ |
| [lib/data/backup_archive.dart](../lib/data/backup_archive.dart) | Đóng/mở ZIP sao lưu |
| [lib/data/backup_crypto.dart](../lib/data/backup_crypto.dart) | Mã hóa sao lưu AES-256-GCM |
| [lib/services/storage.dart](../lib/services/storage.dart) | Vị trí file database |
| [lib/services/auth.dart](../lib/services/auth.dart) | Đăng ký, đăng nhập, đổi mật khẩu |
| [lib/services/spreadsheets.dart](../lib/services/spreadsheets.dart) | Đọc Excel/CSV, tạo báo cáo và mẫu nhập |
| [lib/services/notifications.dart](../lib/services/notifications.dart) | Nhắc hạn (AlarmManager / Scheduled Task) |
| [lib/services/auto_backup.dart](../lib/services/auto_backup.dart) | Sao lưu tự động |
| [lib/services/attachment_files.dart](../lib/services/attachment_files.dart) | Mở tệp hồ sơ bằng ứng dụng mặc định |
| [lib/services/updates.dart](../lib/services/updates.dart) | Đọc GitHub Releases, tải bộ cài |
| [lib/services/update_installer.dart](../lib/services/update_installer.dart) | Cài APK, chạy helper Windows |
| [lib/sync/sync_engine.dart](../lib/sync/sync_engine.dart) | Khung đồng bộ nhiều máy (chưa nối máy chủ, xem [SYNC.md](SYNC.md)) |
| [assets/updates/windows-update.ps1](../assets/updates/windows-update.ps1) | Script thay tệp app khi cập nhật Windows |
| [android/app/src/main/kotlin/vn/cah/equipment_manager/MainActivity.kt](../android/app/src/main/kotlin/vn/cah/equipment_manager/MainActivity.kt) | Kênh native Android: mở tệp, kiểm tra và cài APK |
| [.github/workflows/ci.yml](../.github/workflows/ci.yml), [release.yml](../.github/workflows/release.yml) | Kiểm thử và phát hành |

## 1. Khởi động

```
lib/main.dart → main()
 ├─ lib/services/storage.dart → openAppDatabase()          mở/tạo SQLite, nâng schema nếu cần
 ├─ lib/data/database.dart → EquipmentRepository(db)
 ├─ lib/ui/controller.dart → AppController.load()          nạp thiết bị, hạng mục, lịch sử, hồ sơ, cài đặt
 ├─ có --notify-only? ──► lib/services/notifications.dart → showSummary(), rồi exit(0)   (luồng 6)
 └─ runApp(lib/ui/app.dart → EquipmentManagerApp)
      └─ _AppState.initState() → _initialize()
          ├─ lib/services/notifications.dart → initialize() / refresh()
          ├─ lib/services/auto_backup.dart → runIfDue()     (luồng 7)
          └─ lib/domain/updates.dart → updateCheckDue() → _checkUpdate()   (luồng 8)
```

## 2. Đăng nhập và phân quyền

```
lib/ui/app.dart (c.user == null) → lib/ui/auth_screens.dart → AuthGate._submit()
 └─ lib/services/auth.dart → AuthService.login() / register() / changePassword()
     ├─ lib/domain/security.dart → verifySecret(), băm mật khẩu
     └─ lib/data/database.dart → accounts(), logAudit()
 → lib/ui/controller.dart → signIn()                       gắn người dùng vào nhật ký thao tác
 → lib/ui/app.dart → _activity() / _idle Timer → c.lock()  tự khóa khi không thao tác

Mỗi lần ghi: lib/ui/controller.dart → require(Permission.x)
             ← lib/domain/accounts.dart (Role: Quản trị / Cán bộ kỹ thuật / Chỉ xem)
```

## 3. Thêm thiết bị

```
lib/ui/app.dart → nút "+ Thêm thiết bị" → _new() → _newEquipment()
 ├─ "Nhập thủ công":
 │   lib/ui/forms.dart → equipmentForm()  (ItemDraftsEditor, ItemDraft.build())
 │   → lib/ui/controller.dart → saveEquipmentWithItems()
 │   → lib/data/database.dart → saveEquipment() + saveItem()   một transaction
 │
 └─ "Nhập dữ liệu từ file":
     lib/ui/data_page.dart → importFromFiles()                 (luồng 4)
```

## 4. Nhập Excel / CSV

```
lib/ui/data_page.dart → importFromFiles()
 ├─ FilePicker.pickFiles() → readPicked()                  tối đa 20 MB mỗi file
 ├─ lib/services/spreadsheets.dart → readWorkbook(link: false) → _parseSheet()
 │    ├─ lib/domain/importing.dart → itemHeaderRow() tìm thấy → parseItemRows()      sheet "Hạng mục theo dõi"
 │    └─ không thấy                                       → parseEquipmentRows() sheet Theo dõi / Phụ lục
 │         └─ parseImportedDeadline()                       "ACV mua", "Hết", "Không áp dụng", MM/yyyy…
 ├─ lib/domain/importing.dart → ImportPlan.add() → linkItems()   ghép hạng mục với thiết bị (biển số, rồi tên)
 ├─ lib/domain/importing.dart → suggestMatches(c.equipment)       đề xuất ghép với thiết bị có sẵn
 ├─ lib/ui/data_page.dart → _ImportPreview                         người dùng xác nhận từng dòng
 └─ lib/ui/controller.dart → importPlan()
     → lib/data/database.dart → bulk() { saveEquipment(); saveItem() }   một transaction
```

## 5. Theo dõi hạn và Gia hạn

```
lib/ui/controller.dart → get tracked
 → lib/domain/deadlines.dart → trackedDeadlines() → statusOf()
      MM/yyyy = cuối tháng (effectiveDue); ô trống = Cần cập nhật;
      ACV mua tập trung / Không áp dụng = Không cảnh báo;
      thiết bị không "Đang sử dụng" bị loại khỏi cảnh báo
lib/ui/app.dart → _deadlines()
 ├─ _filteredRows                                          bộ lọc, tìm kiếm
 ├─ _groupRows() → EquipmentDeadlines                      gom theo thiết bị, sắp xếp
 └─ _deadlineGroup() → _itemRow()                          thẻ mở rộng, mỗi hạng mục một dòng
     ├─ Gia hạn / Hoàn thành: lib/ui/forms.dart → completionForm()
     │    → lib/domain/deadlines.dart → completeItem()     tính hạn mới theo chu kỳ
     │    → lib/ui/controller.dart → recordCompletion() → lib/data/database.dart → recordCompletion()
     ├─ Xác nhận dữ liệu: lib/ui/app.dart → _confirmData() → controller.confirmItem()
     │    → lib/domain/deadlines.dart → confirmDeadline()
     └─ Sửa / Xóa: _itemAction() → lib/ui/forms.dart → itemForm() / controller.deleteItem()
```

## 6. Nhắc hạn khi app đóng

```
lib/ui/settings_page.dart (bật nhắc hạn) → lib/services/notifications.dart → enable()
 ├─ Android: scheduleAndroid() → AndroidAlarmManager.oneShotAt(dailyReminder)
 │     dailyReminder() (@pragma entry-point) → showSummary() → hẹn lần sau
 └─ Windows: _windowsTask() → Scheduled Task chạy "EquipmentManager.exe --notify-only"
       → lib/main.dart → showSummary() → exit(0)
Bấm vào thông báo → lib/ui/app.dart → _openAlerts()       mở Theo dõi hạn, lọc cảnh báo
```

Thông báo chỉ ghi số lượng hạng mục, không ghi chi tiết.

## 7. Sao lưu và khôi phục

```
Sao lưu tay:  lib/ui/data_page.dart → _backup() → _backupPassword()
               → lib/data/backup_archive.dart → encodeBackup()   snapshot() + tệp hồ sơ, trong một transaction
               → lib/data/backup_crypto.dart → encryptBackup()   AES-256-GCM, PBKDF2-SHA256
               → saveBytes()
Tự động:      lib/services/auto_backup.dart → runIfDue() → create() → writeBackupFile() → prune()
Khôi phục:    lib/ui/data_page.dart → _restore() / _restoreAuto()
               → decryptBackup() → decodeBackup() → _confirmAndRestore()
               → lib/data/backup_archive.dart → restoreBundle() → lib/data/database.dart → restore()
                  (validateAttachment() cho từng tệp hồ sơ)
```

## 8. Cập nhật trong app (OTA)

```
lib/ui/update_card.dart → kiểm tra
 → lib/services/updates.dart → check() → GitHubUpdateTransport.releasesPage()
 → lib/domain/updates.dart → selectUpdate()               chọn bản mới và tệp đúng nền tảng
lib/ui/update_card.dart → _install()
 ├─ lib/services/updates.dart → download() → verified()   kiểm SHA-256
 ├─ lib/services/update_installer.dart → backup() → createUpdateBackup()
 └─ lib/services/update_installer.dart → launch()
     ├─ Android: kênh "updates" → MainActivity.kt → verifyUpdate() → cài APK
     └─ Windows: startWindowsHelper() → assets/updates/windows-update.ps1
          (chờ app thoát → cài setup/portable → mở lại app) → quit()
```

## 9. Hồ sơ thiết bị

```
lib/ui/app.dart → _details() → lib/ui/attachments_section.dart → AttachmentsSection
 ├─ RecordFolder.of()                                      dựng cây thư mục từ trường folder
 ├─ Thêm tệp: _addFiles() → fileProblem() → controller.addAttachments() / addAttachment()
 ├─ Thêm thư mục: _addFolder()
 │     Windows: getDirectoryPath() + đọc đệ quy, giữ thư mục con
 │     Android: đặt tên thư mục + chọn tệp
 ├─ Thư mục: _folderAction() → controller.renameAttachmentFolder() / deleteAttachmentFolder()
 ├─ Mở tệp: _open() → lib/services/attachment_files.dart → AttachmentOpener.open()
 │     Windows: explorer.exe; Android: MainActivity.kt kênh "files"
 └─ mọi lần ghi → lib/domain/models.dart → validateAttachment()   chặn .exe/.bat…, tối đa 100 MB
                → lib/data/database.dart → addAttachment() / updateAttachment()
```

## 10. Báo cáo Excel

```
lib/ui/data_page.dart (các nút xuất)
 → lib/services/spreadsheets.dart → trackingReport() / appendixReport() / itemsReport() / planReport()
      planReport dùng lib/domain/planning.dart → planRange(), plannedDeadlines()
 → _finish()                                               kiểu ô, lặp tiêu đề khi in
 → lib/ui/data_page.dart → saveBytes()
```

## 11. Phát hành

```
git push main    → .github/workflows/ci.yml       checks (analyze + test/) · android-smoke · windows-smoke
git push vX.Y.Z  → .github/workflows/release.yml  checks → android (ký APK) + windows (bộ cài,
                                                   test/windows_update_launch_test.dart) → publish Release
                 → app trên máy người dùng nhận bản mới qua luồng 8
```

versionCode = major × 1.000.000 + minor × 1.000 + patch (0.4.4 → 4004). Không build APK/EXE tay trên máy người dùng và không dời tag đã phát hành.
