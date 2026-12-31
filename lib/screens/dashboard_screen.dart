import "package:material_ui/material_ui.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../models/models.dart";
import "../providers/app_providers.dart";
import "../theme/app_theme.dart";
import "../utils/formatters.dart";
import "../widgets/empty_state.dart";
import "../widgets/product_tile.dart";
import "../widgets/status_chip.dart";
import "../widgets/stored_image.dart";
import "scan_screen.dart";
import "warranty_detail_screen.dart";

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(warrantyProvider).requireValue;
    final now = DateTime.now();
    final products = snapshot.products;
    final active = products
        .where((p) => p.statusOn(now) == WarrantyStatus.active)
        .length;
    final expiring = products
        .where((p) => p.statusOn(now) == WarrantyStatus.expiring)
        .toList();
    final expired = products
        .where((p) => p.statusOn(now) == WarrantyStatus.expired)
        .length;

    return SafeArea(
      child: products.isEmpty
          ? EmptyState(
              icon: Icons.inventory_2_outlined,
              title: "Chưa có hồ sơ bảo hành",
              message:
                  "Quét hóa đơn hoặc phiếu bảo hành để tạo bản nháp đầu tiên.",
              actionLabel: "Mở camera",
              onAction: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ScanScreen()),
                );
              },
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "WarrantyBox",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Ví bảo hành điện tử, bắt đầu từ một lần quét.",
                            style: TextStyle(color: WbColors.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () async {
                        final message = await ref
                            .read(reminderProvider)
                            .sendPreview(products);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(message)),
                          );
                        }
                      },
                      icon: const Icon(Icons.notifications_active_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _StatCard(
                      label: "Đang BH",
                      value: "$active",
                      color: WbColors.active,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      label: "Sắp hết",
                      value: "${expiring.length}",
                      color: WbColors.expiring,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      label: "Hết hạn",
                      value: "$expired",
                      color: WbColors.expired,
                    ),
                  ],
                ),
                if (expiring.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1E6),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Nhắc hạn",
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "${expiring.length} thiết bị hết hạn trong 30 ngày. Bấm chuông để gửi nhắc thử.",
                          style: const TextStyle(color: WbColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Sắp hết hạn",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 196,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: expiring.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final product = expiring[index];
                        return _ExpiringCard(
                          product: product,
                          onTap: () => _openDetail(context, product.id),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                const Text(
                  "Gần đây",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                ...products.take(5).map(
                  (product) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ProductTile(
                      product: product,
                      onTap: () => _openDetail(context, product.id),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  void _openDetail(BuildContext context, String id) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WarrantyDetailScreen(productId: id)),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: WbColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: WbColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(label, style: const TextStyle(color: WbColors.muted)),
          ],
        ),
      ),
    );
  }
}

class _ExpiringCard extends StatelessWidget {
  const _ExpiringCard({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: WbColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: WbColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StoredImage(
              path: product.imagePath,
              borderRadius: BorderRadius.circular(14),
            ).expandHeight(72),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            StatusChip(status: product.statusOn(DateTime.now())),
            const SizedBox(height: 4),
            Text(
              "Còn ${product.daysLeft(DateTime.now())} ngày · ${formatDate(product.warrantyEndDate)}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: WbColors.expiring,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on Widget {
  Widget expandHeight(double height) =>
      SizedBox(width: double.infinity, height: height, child: this);
}
