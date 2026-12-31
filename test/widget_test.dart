import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:warranty_box/data/warranty_store.dart";
import "package:warranty_box/main.dart";
import "package:warranty_box/providers/app_providers.dart";
import "package:warranty_box/services/reminder_service.dart";

void main() {
  testWidgets("dashboard shows WarrantyBox demo data", (tester) async {
    final store = MemoryWarrantyStore();
    await store.init();
    final reminders = ReminderService();

    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeProvider.overrideWithValue(store),
          reminderProvider.overrideWithValue(reminders),
        ],
        child: const WarrantyBoxApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("WarrantyBox"), findsWidgets);
    expect(find.text("MacBook Air M3 13 inch"), findsWidgets);
    expect(find.text("Sắp hết hạn"), findsWidgets);
  });
}
