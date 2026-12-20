import 'package:kasirku/components/regular_text.dart';
import 'package:kasirku/hepers/database_helper.dart';
import 'package:material_ui/material_ui.dart';

class ProductDeleteConfirm extends StatefulWidget {
  const new({super.key, required this.id});

  final int id;

  @override
  State<ProductDeleteConfirm> createState() => _ProductDeleteConfirmState();
}

class _ProductDeleteConfirmState extends State<ProductDeleteConfirm> {
  @override
  Widget build(BuildContext context) {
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
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Batal'),
                ),
              ),
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    await DatabaseHelper.instance.deleteProduct(widget.id);
                    back();
                  },
                  child: Text('Yakin'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void back() {
    Navigator.pop(context);
  }
}
