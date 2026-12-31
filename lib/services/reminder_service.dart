import "package:flutter/foundation.dart";
import "package:flutter_local_notifications/flutter_local_notifications.dart";
import "package:timezone/data/latest.dart" as tzdata;
import "package:timezone/timezone.dart" as tz;

import "../models/models.dart";
import "../utils/formatters.dart";

class ReminderService {
  ReminderService();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool ready = false;
  String lastMessage = "";

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation("Asia/Ho_Chi_Minh"));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings("@mipmap/ic_launcher"),
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
      web: WebInitializationSettings(),
    );

    try {
      await _plugin
          .initialize(settings: settings)
          .timeout(const Duration(seconds: 3));
      ready = true;
    } catch (error) {
      ready = false;
      lastMessage = "Không khởi tạo được thông báo: $error";
    }
  }

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      "warranty_reminders",
      "Nhắc hạn bảo hành",
      channelDescription: "Nhắc khi thiết bị sắp hết bảo hành",
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
    web: WebNotificationDetails(),
  );

  Future<void> sync(List<Product> products) async {
    if (!ready) return;
    try {
      await _plugin.cancelAll().timeout(const Duration(seconds: 2));
    } catch (_) {}

    final now = DateTime.now();
    var id = 100;
    for (final product in products) {
      final status = product.statusOn(now);
      if (status == WarrantyStatus.expired) continue;
      final remindAt = product.warrantyEndDate.subtract(const Duration(days: 7));
      if (remindAt.isAfter(now)) {
        await _schedule(
          id++,
          product,
          tz.TZDateTime.from(remindAt, tz.local),
        );
      }
    }
  }

  Future<void> _schedule(int id, Product product, tz.TZDateTime when) async {
    try {
      await _plugin
          .zonedSchedule(
            id: id,
            title: "Sắp hết bảo hành",
            body:
                "${product.name} hết hạn ${formatDate(product.warrantyEndDate)}.",
            scheduledDate: when,
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          )
          .timeout(const Duration(seconds: 2));
    } catch (error) {
      lastMessage = "Không đặt được lịch nhắc: $error";
    }
  }

  Future<String> sendPreview(List<Product> products) async {
    final now = DateTime.now();
    final soon = products
        .where((p) => p.statusOn(now) == WarrantyStatus.expiring)
        .toList();
    final body = soon.isEmpty
        ? "Không có thiết bị nào sắp hết hạn trong 30 ngày."
        : soon
              .map(
                (p) =>
                    "${p.name} còn ${p.daysLeft(now)} ngày (đến ${formatDate(p.warrantyEndDate)})",
              )
              .join("\n");

    lastMessage = body;
    if (!ready) {
      return body;
    }
    try {
      await _plugin
          .show(
            id: 7,
            title: "Nhắc hạn bảo hành",
            body: soon.isEmpty
                ? body
                : "${soon.length} thiết bị sắp hết hạn. Mở WarrantyBox để xem.",
            notificationDetails: _details,
          )
          .timeout(const Duration(seconds: 3));
    } catch (error) {
      lastMessage = "$body\n(Thông báo hệ thống: $error)";
      if (kDebugMode) {
        debugPrint(lastMessage);
      }
    }
    return lastMessage;
  }
}
