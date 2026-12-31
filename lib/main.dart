import "package:material_ui/material_ui.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:intl/date_symbol_data_local.dart";

import "data/store_factory.dart";
import "providers/app_providers.dart";
import "screens/shell.dart";
import "services/reminder_service.dart";
import "theme/app_theme.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting("vi_VN");
  final store = await openWarrantyStore();
  final reminders = ReminderService();
  await reminders.init();

  runApp(
    ProviderScope(
      overrides: [
        storeProvider.overrideWithValue(store),
        reminderProvider.overrideWithValue(reminders),
      ],
      child: const WarrantyBoxApp(),
    ),
  );
}

class WarrantyBoxApp extends StatelessWidget {
  const WarrantyBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "WarrantyBox",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AppShell(),
    );
  }
}
