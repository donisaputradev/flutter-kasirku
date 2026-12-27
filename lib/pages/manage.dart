import 'package:flutter/services.dart';
import 'package:kasirku/components/regular_form_input.dart';
import 'package:kasirku/models/product_model.dart';
import 'package:kasirku/providers/product_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ManagePage extends StatefulWidget {
  const new({super.key, this.produk});

  final ProductModel? produk;

  @override
  State<ManagePage> createState() => _ManagePageState();
}

class _ManagePageState extends State<ManagePage> {
  final nameController = TextEditingController();
  final descController = TextEditingController();
  final priceController = TextEditingController();
  final unitController = TextEditingController();
  final discountController = TextEditingController();
  final skuController = TextEditingController();
  final stockController = TextEditingController();

  @override
  void initState() {
    super.initState();

    final produk = widget.produk;
    if (produk != null) {
      nameController.text = produk.name;
      descController.text = produk.desc;
      priceController.text = _formatNumber(produk.price);
      unitController.text = produk.unit;
      discountController.text = produk.discount > 0
          ? _formatNumber(produk.discount)
          : '';
      skuController.text = produk.sku;
      stockController.text = _formatNumber(produk.stock);
    }
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toString();
  }

  @override
  void dispose() {
    nameController.dispose();
    descController.dispose();
    priceController.dispose();
    unitController.dispose();
    discountController.dispose();
    skuController.dispose();
    stockController.dispose();
    super.dispose();
  }

  bool get isValid {
    return nameController.text.trim().isNotEmpty &&
        priceController.text.trim().isNotEmpty &&
        unitController.text.trim().isNotEmpty;
  }

  Future<void> _submit() async {
    final provider = context.read<ProductProvider>();
    final price = double.tryParse(priceController.text.trim()) ?? 0;
    final discount = double.tryParse(discountController.text.trim()) ?? 0;
    final stock = double.tryParse(stockController.text.trim()) ?? 0;

    bool success;
    if (widget.produk != null) {
      final updated = widget.produk!.copyWith(
        name: nameController.text.trim(),
        desc: descController.text.trim(),
        price: price,
        discount: discount,
        sku: skuController.text.trim().isNotEmpty
            ? skuController.text.trim()
            : widget.produk!.sku,
        unit: unitController.text.trim(),
        stock: stock,
      );
      success = await provider.updateProduct(updated);
    } else {
      success = await provider.createProduct(
        name: nameController.text.trim(),
        desc: descController.text.trim(),
        price: price,
        discount: discount,
        sku: skuController.text.trim(),
        unit: unitController.text.trim(),
        stock: stock,
      );
    }

    if (!mounted) return;
    if (success) {
      Navigator.pop(context, true);
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.produk != null;
    final cart = context.watch<ProductProvider>();
    final isSubmitting = cart.isSubmitting;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          spacing: 12,
          children: [
            RegularFormInput(
              label: 'Nama Produk',
              controller: nameController,
              hintText: 'Masukkan Nama Produk',
              onChanged: (_) => setState(() {}),
            ),
            RegularFormInput(
              label: 'Deskripsi',
              controller: descController,
              hintText: 'Masukkan Deskripsi Produk',
              minLines: 2,
              maxLines: 4,
              maxLength: 200,
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: RegularFormInput(
                    label: 'Harga Regular',
                    controller: priceController,
                    hintText: 'Rp 0',
                    keyboardType: TextInputType.number,
                    inputFormaters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                Expanded(
                  child: RegularFormInput(
                    label: 'Unit',
                    controller: unitController,
                    hintText: 'Pcs',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            RegularFormInput(
              label: 'Harga Diskon',
              controller: discountController,
              hintText: 'Rp 0',
              keyboardType: TextInputType.number,
              inputFormaters: [FilteringTextInputFormatter.digitsOnly],
            ),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: RegularFormInput(
                    label: 'SKU',
                    controller: skuController,
                    hintText: 'Otomatis jika kosong',
                  ),
                ),
                Expanded(
                  child: RegularFormInput(
                    label: 'Total Stock',
                    controller: stockController,
                    hintText: '0',
                    keyboardType: TextInputType.number,
                    inputFormaters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ElevatedButton(
            onPressed: isValid && !isSubmitting ? _submit : null,
            child: isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Simpan'),
          ),
        ),
      ),
    );
  }
}
