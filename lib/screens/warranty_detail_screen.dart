import "package:material_ui/material_ui.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";

import "../models/models.dart";
import "../providers/app_providers.dart";
import "../theme/app_theme.dart";
import "../utils/formatters.dart";
import "../widgets/empty_state.dart";
import "../widgets/status_chip.dart";
import "../widgets/stored_image.dart";
import "claim_screen.dart";

class WarrantyDetailScreen extends ConsumerWidget {
  const WarrantyDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(warrantyProvider);
    return async.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: ErrorState(
          title: "Không mở được hồ sơ",
          message: error.toString(),
        ),
      ),
      data: (snapshot) {
        final product = snapshot.productById(productId);
        if (product == null) {
          return const Scaffold(
            body: EmptyState(
              icon: Icons.search_off,
              title: "Không tìm thấy thiết bị",
              message: "Hồ sơ này có thể đã bị xóa.",
            ),
          );
        }
        final docs = snapshot.docsFor(product.id);
        final status = product.statusOn(DateTime.now());
        return Scaffold(
          appBar: AppBar(title: const Text("Chi tiết bảo hành")),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              StoredImage(
                path: product.imagePath,
                borderRadius: BorderRadius.circular(24),
              ).hero(),
              const SizedBox(height: 16),
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  StatusChip(status: status),
                  const SizedBox(width: 8),
                  Text(
                    product.category,
                    style: const TextStyle(color: WbColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _InfoCard(
                children: [
                  _row("Ngày mua", formatDate(product.purchaseDate)),
                  _row("Thời hạn", "${product.warrantyMonths} tháng"),
                  _row("Ngày hết hạn", formatDate(product.warrantyEndDate)),
                  _row(
                    "Còn lại",
                    status == WarrantyStatus.expired
                        ? "Đã hết hạn"
                        : "${product.daysLeft(DateTime.now())} ngày",
                  ),
                  _row(
                    "Serial",
                    product.serialNumber.isEmpty
                        ? "Chưa có"
                        : product.serialNumber,
                  ),
                  _row(
                    "Cửa hàng",
                    product.seller.isEmpty ? "Chưa có" : product.seller,
                  ),
                  _row(
                    "Nguồn thời hạn",
                    product.warrantySource == "document"
                        ? "Chứng từ gốc"
                        : "Người dùng xác nhận",
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                "Chứng từ gốc",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (docs.isEmpty)
                const Text(
                  "Chưa có ảnh chứng từ.",
                  style: TextStyle(color: WbColors.muted),
                )
              else
                SizedBox(
                  height: 168,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: docs.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => _DocumentViewer(path: doc.filePath),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StoredImage(
                              path: doc.filePath,
                              borderRadius: BorderRadius.circular(16),
                            ).boxed(140, 130),
                            const SizedBox(height: 6),
                            Text(_docLabel(doc.type)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              const Text(
                "Ghi chú",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              _InfoCard(
                children: [
                  Text(
                    product.notes.isEmpty
                        ? "Chưa có ghi chú."
                        : product.notes,
                    style: const TextStyle(height: 1.4),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ClaimScreen(productId: product.id),
                    ),
                  );
                },
                icon: const Icon(Icons.assignment_outlined),
                label: const Text("Tạo yêu cầu bảo hành"),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: WbColors.muted, fontSize: 13)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
        ],
      ),
    );
  }

  String _docLabel(String type) {
    switch (type) {
      case "warranty":
        return "Phiếu bảo hành";
      case "serial":
        return "Tem serial";
      default:
        return "Hóa đơn";
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WbColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: WbColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _DocumentViewer extends StatelessWidget {
  const _DocumentViewer({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đối chiếu chứng từ")),
      backgroundColor: Colors.black,
      body: Center(
        child: InteractiveViewer(
          child: StoredImage(path: path, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

extension on Widget {
  Widget hero() => SizedBox(width: double.infinity, height: 180, child: this);
  Widget boxed(double w, double h) => SizedBox(width: w, height: h, child: this);
}
