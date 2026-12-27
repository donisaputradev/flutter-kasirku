part of '../checkout.dart';

class _BottomSheetPaymentSection extends StatefulWidget {
  const new();

  @override
  State<_BottomSheetPaymentSection> createState() =>
      _BottomSheetPaymentSectionState();
}

class _BottomSheetPaymentSectionState
    extends State<_BottomSheetPaymentSection> {
  final amountController = TextEditingController();

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Future<void> _submitPayment() async {
    final cart = context.read<CartProvider>();
    final trxProvider = context.read<TransactionProvider>();
    final productProvider = context.read<ProductProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final raw = amountController.text.trim();
    if (raw.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Uang bayar belum diisi!')),
      );
      return;
    }

    final amount = double.tryParse(raw) ?? 0;
    if (amount < cart.totalPrice) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Uang bayar kurang dari total belanja!')),
      );
      return;
    }

    final transaction = cart.buildTransaction(
      payAmount: amount,
      status: TransactionStatus.selesai,
    );

    final id = await trxProvider.createTransaction(transaction);
    if (!mounted) return;

    if (id != null) {
      cart.clearCart();
      productProvider.loadProducts(refresh: true);
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainPage()),
        (_) => false,
      );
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
    final enteredAmount = double.tryParse(amountController.text.trim()) ?? 0;
    final changeAmount = enteredAmount >= cart.totalPrice
        ? enteredAmount - cart.totalPrice
        : 0.0;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SubtitleText(text: 'Total Tagihan'),
                  RegularText.semiBold(cart.totalPrice.currency),
                ],
              ),
              RegularFormInput(
                label: 'Uang Bayar',
                controller: amountController,
                hintText: '100000',
                icon: const Icon(LucideIcons.wallet),
                keyboardType: TextInputType.number,
                inputFormaters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) => setState(() {}),
              ),
              if (enteredAmount >= cart.totalPrice)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const RegularText(text: 'Kembalian'),
                    RegularText.semiBold(
                      changeAmount.currency,
                      color: AppColors.success,
                    ),
                  ],
                ),
              ElevatedButton(
                onPressed: isSubmitting ? null : _submitPayment,
                child: isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Bayar & Selesaikan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
