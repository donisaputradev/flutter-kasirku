import 'package:flutter/services.dart';
import 'package:kasirku/colors.dart';
import 'package:kasirku/components/components.dart';
import 'package:kasirku/extentions/currency_extension.dart';
import 'package:kasirku/models/transaction_model.dart';
import 'package:kasirku/pages/main.dart';
import 'package:kasirku/providers/cart_provider.dart';
import 'package:kasirku/providers/product_provider.dart';
import 'package:kasirku/providers/transaction_provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

part 'sections/item_checkout_section.dart';
part 'sections/bottom_sheet_discount_section.dart';
part 'sections/bottom_sheet_payment_section.dart';

class CheckoutPage extends StatelessWidget {
  const new({super.key});

  Future<void> _saveDraft(BuildContext context) async {
    final cart = context.read<CartProvider>();
    if (cart.items.isEmpty) return;

    final trxProvider = context.read<TransactionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final transaction = cart.buildTransaction(
      payAmount: 0,
      status: TransactionStatus.menunggu,
    );

    final id = await trxProvider.createTransaction(transaction);
    if (id != null) {
      cart.clearCart();
      messenger.showSnackBar(
        const SnackBar(content: Text('Pesanan disimpan sebagai draft.')),
      );
      navigator.pop();
    } else if (trxProvider.errorMessage != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(trxProvider.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isSubmitting = context.watch<TransactionProvider>().isSubmitting;
    final hasItems = cart.items.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Pesanan')),
      body: hasItems
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      const SubtitleText(text: 'Pesanan'),
                      InkWell(
                        child: SubtitleText(
                          text: cart.discountPercent > 0
                              ? 'Diskon ${cart.discountPercent.toStringAsFixed(0)}%'
                              : '+ Diskon',
                          color: AppColors.primary,
                        ),
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) {
                              return const _BottomSheetDiscountSection();
                            },
                          );
                        },
                      ),
                    ],
                  ),
                  const Divider(),
                  const _ItemCheckoutSection(),
                  const Divider(),
                  const SubtitleText(text: 'Detail Transaksi'),
                  const Divider(),
                  Column(
                    spacing: 8,
                    children: [
                      _buildTile(
                        title: 'Jumlah pesanan',
                        value: _formatQty(cart.totalQty),
                      ),
                      _buildTile(
                        title: 'Subtotal',
                        value: cart.subtotalPrice.currency,
                      ),
                      _buildTile(
                        title: 'Pajak (${cart.tax}%)',
                        value: cart.pajak.currency,
                      ),
                      _buildTile(
                        title: 'Diskon',
                        value: cart.discountAmount > 0
                            ? '- ${cart.discountAmount.currency}'
                            : 'Rp 0',
                      ),
                    ],
                  ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      RegularText.semiBold('Estimasi Tagihan'),
                      RegularText.semiBold(cart.totalPrice.currency),
                    ],
                  ),
                ],
              ),
            )
          : const Center(
              child: RegularText(
                text: 'Keranjang masih kosong.',
                textAlign: TextAlign.center,
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: hasItems && !isSubmitting
                          ? () {
                              context.read<CartProvider>().clearCart();
                              Navigator.pop(context);
                            }
                          : null,
                      child: const Text('Batalkan'),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: hasItems && !isSubmitting
                          ? () => _saveDraft(context)
                          : null,
                      child: const Text('Draft'),
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: hasItems && !isSubmitting
                    ? () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (context) {
                            return const _BottomSheetPaymentSection();
                          },
                        );
                      }
                    : null,
                child: const Text('Lanjutkan'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatQty(double qty) {
    if (qty == qty.roundToDouble()) {
      return qty.toInt().toString();
    }
    return qty.toString();
  }

  Widget _buildTile({required String title, required String value}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: 12,
      children: [
        RegularText(text: title),
        RegularText.semiBold(value),
      ],
    );
  }
}
