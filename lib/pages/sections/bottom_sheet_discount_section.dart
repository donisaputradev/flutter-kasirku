part of '../checkout.dart';

class _BottomSheetDiscountSection extends StatefulWidget {
  const new();

  @override
  State<_BottomSheetDiscountSection> createState() =>
      _BottomSheetDiscountSectionState();
}

class _BottomSheetDiscountSectionState
    extends State<_BottomSheetDiscountSection> {
  final discountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final current = context.read<CartProvider>().discountPercent;
    if (current > 0) {
      discountController.text = current == current.roundToDouble()
          ? current.toInt().toString()
          : current.toString();
    }
  }

  @override
  void dispose() {
    discountController.dispose();
    super.dispose();
  }

  void _applyDiscount() {
    final value = double.tryParse(discountController.text.trim()) ?? 0;
    context.read<CartProvider>().setDiscountPercent(value);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
              const SubtitleText(text: 'Tentukan Nilai Diskon (%)'),
              RegularFormInput(
                controller: discountController,
                hintText: 'Contoh: 15 (0 untuk hapus)',
                icon: const Icon(LucideIcons.badgePercent),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              ElevatedButton(
                onPressed: _applyDiscount,
                child: const Text('Terapkan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
