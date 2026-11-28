import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:equipment_manager/data/database.dart';
import 'package:equipment_manager/domain/models.dart';
import 'package:equipment_manager/ui/app.dart';
import 'package:equipment_manager/ui/controller.dart';
import 'package:equipment_manager/ui/help_page.dart';
import 'session_helper.dart';
import 'ui_test.dart' show SilentNotifications;

void main() {
  test('Hướng dẫn giải thích mọi trạng thái và tìm không dấu', () {
    expect(helpStatuses.keys.toSet(), DeadlineStatus.values.toSet());
    final renewal = helpTopics.where((t) => t.matches('gia han hoan thanh'));
    expect(
      renewal.map((t) => t.title),
      contains('Gia hạn / Hoàn thành hạng mục'),
    );
    expect(helpTopics.where((t) => t.matches('xyzw')), isEmpty);
    expect(helpTopics.every((t) => t.matches('')), isTrue);
  });

  for (final size in [const Size(1440, 1000), const Size(360, 640)]) {
    testWidgets('Mở hướng dẫn sử dụng từ tiêu đề ở $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      final db = AppDatabase.memory();
      final c = AppController(EquipmentRepository(db));
      PackageInfo.setMockInitialValues(
        appName: 'EquipmentManager',
        packageName: 'vn.cah.equipment_manager',
        version: '0.4.5',
        buildNumber: '1',
        buildSignature: '',
      );
      await signInForTest(c);
      await tester.pumpWidget(
        EquipmentManagerApp(
          controller: c,
          notifications: SilentNotifications(),
        ),
      );
      await tester.pumpAndSettle();
      if (size.width >= 960) {
        expect(find.text('QUẢN LÝ TRANG THIẾT BỊ'), findsOneWidget);
      }
      await tester.tap(find.byTooltip('Hướng dẫn sử dụng'));
      await tester.pumpAndSettle();
      final guide = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      expect(find.text('Ý nghĩa trạng thái'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Thêm thiết bị và hạng mục theo dõi'),
        200,
        scrollable: guide,
      );
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField), 'chu ky thang');
      await tester.pumpAndSettle();
      expect(find.text('Ý nghĩa trạng thái'), findsNothing);
      // Matching topics open on their own; the note may be further down.
      await tester.scrollUntilVisible(
        find.textContaining('dùng để tính hạn tiếp theo'),
        200,
        scrollable: guide,
      );
      expect(find.textContaining('dùng để tính hạn tiếp theo'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.enterText(find.byType(TextField), 'xyzw');
      await tester.pumpAndSettle();
      expect(find.text('Không có mục nào khớp. Thử từ khóa khác.'), findsOne);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Hướng dẫn sử dụng'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      c.dispose();
      await db.close();
      await tester.binding.setSurfaceSize(null);
    });
  }
}
