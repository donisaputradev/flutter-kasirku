import 'package:intl/intl.dart';
import 'package:kasirku/components/components.dart';
import 'package:kasirku/extentions/currency_extension.dart';
import 'package:kasirku/extentions/string_extention.dart';
import 'package:kasirku/models/transaction_model.dart';
import 'package:kasirku/providers/transaction_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class TransactionDetailSheet extends StatelessWidget {
  const new({super.key, required this.transaction, required this.statusColor});

  final TransactionModel transaction;
  final Color statusColor;

  String _formatQty(double qty) {
    if (qty == qty.roundToDouble()) {
      return qty.toInt().toString();
    }
    return qty.toString();
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<TransactionProvider>().isSubmitting;
    final dateText = DateFormat('dd MMM yyyy, HH:mm')
        .format(transaction.createdAt);
    final canUpdateStatus =
        transaction.status == TransactionStatus.menunggu ||
        transaction.status == TransactionStatus.diproses;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      RegularText.semiBold('#${transaction.trxId}', size: 16),
                      SubtitleText(text: dateText),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 10,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: RegularText.semiBold(
                      transaction.status.capitalize,
                      size: 12,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
              const Divider(),
              if (transaction.items.isNotEmpty) ...[
                const SubtitleText(text: 'Item Pesanan'),
                ...transaction.items.map(
                  (item) => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RegularText.semiBold(item.name),
                            SubtitleText(
                              text:
                                  '${_formatQty(item.qty)} ${item.unit} × ${item.price.currency}',
                            ),
                          ],
                        ),
                      ),
                      RegularText.semiBold(item.subtotal.currency),
                    ],
                  ),
                ),
                const Divider(),
              ],
              _row('Metode Pembayaran', transaction.paymentMethod),
              _row('Subtotal', transaction.subtotalAmount.currency),
              _row('Pajak', transaction.taxAmount.currency),
              if (transaction.discountAmount > 0)
                _row('Diskon', '- ${transaction.discountAmount.currency}'),
              const Divider(),
              _row('Total', transaction.totalAmount.currency, bold: true),
              _row('Bayar', transaction.payAmount.currency),
              _row('Kembalian', transaction.changeAmount.currency),
              if (canUpdateStatus) ...[
                const SizedBox(height: 8),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final navigator = Navigator.of(context);
                                final ok = await context
                                    .read<TransactionProvider>()
                                    .updateStatus(
                                      transaction.id,
                                      TransactionStatus.dibatalkan,
                                    );
                                if (ok) navigator.pop();
                              },
                        child: const Text('Batalkan'),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final navigator = Navigator.of(context);
                                final ok = await context
                                    .read<TransactionProvider>()
                                    .updateStatus(
                                      transaction.id,
                                      TransactionStatus.selesai,
                                      payAmount: transaction.totalAmount,
                                      changeAmount: 0,
                                    );
                                if (ok) navigator.pop();
                              },
                        child: const Text('Selesaikan'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        bold ? RegularText.semiBold(label) : RegularText(text: label),
        RegularText.semiBold(value),
      ],
    );
  }
}
