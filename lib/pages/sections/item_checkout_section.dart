part of '../checkout.dart';

class _ItemCheckoutSection extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final product = cart.items[index];
            return Row(
              spacing: 12,
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.secondary.withValues(alpha: .3),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(product.image, fit: BoxFit.cover),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      RegularText.semiBold(product.name),
                      RegularText(
                        text: '${product.price.currency} / ${product.unit}',
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    cart.removeFromCart(product.id);
                  },
                  child: Icon(LucideIcons.squareMinus, color: AppColors.danger),
                ),
                RegularText.semiBold('${product.qty}'),
                InkWell(
                  onTap: () {
                    cart.incrementProduct(product.id);
                  },
                  child: Icon(LucideIcons.squarePlus, color: AppColors.primary),
                ),
              ],
            );
          },
          separatorBuilder: (context, index) {
            return SizedBox(height: 12);
          },
          itemCount: cart.items.length,
        );
      },
    );
  }
}
