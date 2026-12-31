import "package:material_ui/material_ui.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../models/models.dart";
import "../providers/app_providers.dart";
import "../utils/formatters.dart";
import "../widgets/empty_state.dart";
import "../widgets/product_tile.dart";
import "scan_screen.dart";
import "warranty_detail_screen.dart";

class DeviceListScreen extends ConsumerWidget {
  const DeviceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(warrantyProvider).requireValue;
    final filter = ref.watch(deviceFilterProvider);
    final now = DateTime.now();
    final categories = {
      "Tất cả",
      ...snapshot.products.map((p) => p.category),
    }.toList();

    final filtered = snapshot.products.where((product) {
      final query = foldVi(filter.query);
      final matchesQuery = query.isEmpty ||
          foldVi(product.name).contains(query) ||
          foldVi(product.seller).contains(query) ||
          foldVi(product.serialNumber).contains(query);
      final matchesCategory =
          filter.category == "Tất cả" || product.category == filter.category;
      final status = product.statusOn(now);
      final matchesStatus = switch (filter.status) {
        "Đang bảo hành" => status == WarrantyStatus.active,
        "Sắp hết hạn" => status == WarrantyStatus.expiring,
        "Hết bảo hành" => status == WarrantyStatus.expired,
        _ => true,
      };
      return matchesQuery && matchesCategory && matchesStatus;
    }).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              "Thiết bị",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              onChanged: ref.read(deviceFilterProvider.notifier).setQuery,
              decoration: const InputDecoration(
                hintText: "Tìm theo tên, cửa hàng hoặc serial",
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: [
                for (final category in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: filter.category == category,
                      onSelected: (_) => ref
                          .read(deviceFilterProvider.notifier)
                          .setCategory(category),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: [
                for (final status in [
                  "Tất cả",
                  "Đang bảo hành",
                  "Sắp hết hạn",
                  "Hết bảo hành",
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status),
                      selected: filter.status == status,
                      onSelected: (_) => ref
                          .read(deviceFilterProvider.notifier)
                          .setStatus(status),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: snapshot.products.isEmpty
                        ? "Chưa có thiết bị"
                        : "Không khớp bộ lọc",
                    message: snapshot.products.isEmpty
                        ? "Quét chứng từ để thêm hồ sơ đầu tiên."
                        : "Thử tên khác hoặc bỏ bớt điều kiện lọc.",
                    actionLabel: snapshot.products.isEmpty ? "Quét ngay" : null,
                    onAction: snapshot.products.isEmpty
                        ? () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ScanScreen(),
                              ),
                            );
                          }
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final product = filtered[index];
                      return ProductTile(
                        product: product,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => WarrantyDetailScreen(
                                productId: product.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
