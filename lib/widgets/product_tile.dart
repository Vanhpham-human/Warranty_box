import "package:material_ui/material_ui.dart";

import "../models/models.dart";
import "../theme/app_theme.dart";
import "../utils/formatters.dart";
import "status_chip.dart";
import "stored_image.dart";

class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.onTap,
  });

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = product.statusOn(DateTime.now());
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: WbColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: WbColors.line),
        ),
        child: Row(
          children: [
            StoredImage(
              path: product.imagePath,
              borderRadius: BorderRadius.circular(16),
              fit: BoxFit.cover,
            ).sized(72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${product.category} · ${product.seller}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: WbColors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StatusChip(status: status),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          formatDate(product.warrantyEndDate),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: WbColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: WbColors.muted),
          ],
        ),
      ),
    );
  }
}

extension on Widget {
  Widget sized(double size) => SizedBox(width: size, height: size, child: this);
}
