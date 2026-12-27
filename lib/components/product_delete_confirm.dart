import 'package:kasirku/components/regular_text.dart';
import 'package:kasirku/providers/product_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProductDeleteConfirm extends StatefulWidget {
  const new({super.key, required this.id});

  final String id;

  @override
  State<ProductDeleteConfirm> createState() => _ProductDeleteConfirmState();
}

class _ProductDeleteConfirmState extends State<ProductDeleteConfirm> {
  Future<void> _confirmDelete() async {
    final provider = context.read<ProductProvider>();
    final success = await provider.deleteProduct(widget.id);

    if (!mounted) return;
    if (success) {
      Navigator.pop(context, true);
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = context.watch<ProductProvider>().isSubmitting;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 24,
        children: [
          RegularText(
            text: 'Apakah kamu yakin ingin hapus produk ini?',
            textAlign: TextAlign.center,
          ),
          Row(
            spacing: 24,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isSubmitting
                      ? null
                      : () {
                          Navigator.pop(context);
                        },
                  child: const Text('Batal'),
                ),
              ),
              Expanded(
                child: ElevatedButton(
                  onPressed: isSubmitting ? null : _confirmDelete,
                  child: isSubmitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Yakin'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
