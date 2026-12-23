import 'package:kasirku/colors.dart';
import 'package:kasirku/components/components.dart';
import 'package:kasirku/components/product_delete_confirm.dart';
import 'package:kasirku/extentions/currency_extension.dart';
import 'package:kasirku/models/product_model.dart';
import 'package:kasirku/pages/manage.dart';
import 'package:kasirku/providers/cart_provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class CardProduct extends StatelessWidget {
  const new({
    super.key,
    this.isProductPage = false,
    required this.data,
    this.qty = 1,
    this.onRefresh,
  });

  final bool isProductPage;
  final ProductModel data;
  final double qty;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.secondary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppColors.secondary.withValues(alpha: .3),
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  data.displayImage,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          RegularText(
            text: data.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 2),
          SubtitleText(text: '${data.finalPrice.currency} / ${data.unit}'),
          const SizedBox(height: 8),
          isProductPage
              ? SizedBox(
                  height: 32,
                  child: Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (context) {
                                return ProductDeleteConfirm(id: data.id);
                              },
                            );

                            onRefresh?.call();
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(8),
                            ),
                            backgroundColor: AppColors.danger,
                          ),
                          child: const Text(
                            'Hapus',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return ManagePage(produk: data);
                                },
                              ),
                            );

                            onRefresh?.call();
                          },
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadiusGeometry.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Edit',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : qty > 0
              ? Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: .3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(32, 36),
                          padding: const EdgeInsets.all(6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          context.read<CartProvider>().removeFromCart(data.id);
                        },
                        child: const Icon(LucideIcons.minus),
                      ),
                      Expanded(
                        child: Text('$qty', textAlign: TextAlign.center),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(32, 36),
                          padding: const EdgeInsets.all(6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          context.read<CartProvider>().incrementProduct(
                            data.id,
                          );
                        },
                        child: const Icon(LucideIcons.plus),
                      ),
                    ],
                  ),
                )
              : SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<CartProvider>().addToCart(data.toCart());
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Tambah', style: TextStyle(fontSize: 12)),
                  ),
                ),
        ],
      ),
    );
  }
}
