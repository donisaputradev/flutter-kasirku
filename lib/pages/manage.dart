import 'package:flutter/services.dart';
import 'package:kasirku/hepers/database_helper.dart';
import 'package:kasirku/models/product_model.dart';
import 'package:kasirku/providers/product_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasirku/components/regular_form_input.dart';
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

    if (widget.produk != null) {
      setState(() {
        nameController.text = widget.produk?.name ?? '';
        priceController.text = '${widget.produk?.price ?? 0}';
        unitController.text = widget.produk?.unit ?? '';
      });
    }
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
    return nameController.text.isNotEmpty &&
        priceController.text.isNotEmpty &&
        unitController.text.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.produk != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Produk' : 'Tambah Produk')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          spacing: 12,
          children: [
            RegularFormInput(
              label: 'Nama Produk',
              controller: nameController,
              hintText: 'Masukkan Nama Produk',
              onChanged: (p0) {
                setState(() {});
              },
            ),
            // RegularFormInput(
            //   label: 'Deskripsi',
            //   controller: descController,
            //   hintText: 'Masukkan Deskripsi Produk',
            //   minLines: 2,
            //   maxLines: 4,
            //   maxLength: 200,
            // ),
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
                    onChanged: (p0) {
                      setState(() {});
                    },
                  ),
                ),
                Expanded(
                  child: RegularFormInput(
                    label: 'Unit',
                    controller: unitController,
                    hintText: 'Pcs',
                    onChanged: (p0) {
                      setState(() {});
                    },
                  ),
                ),
              ],
            ),
            // RegularFormInput(
            //   label: 'Harga Diskon',
            //   controller: discountController,
            //   hintText: 'Rp 0',
            //   keyboardType: TextInputType.number,
            // ),
            // RegularFormInput(
            //   label: 'SKU (Stock Keeping Unit)',
            //   controller: skuController,
            //   hintText: 'SKU (Stock Keeping Unit)',
            // ),
            // RegularFormInput(
            //   label: 'Total Stock',
            //   controller: stockController,
            //   hintText: '0',
            //   keyboardType: TextInputType.number,
            // ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ElevatedButton(
            onPressed: isValid
                ? () async {
                    if (widget.produk != null) {
                      await DatabaseHelper.instance.updateProduct(
                        ProductModel(
                          id: widget.produk!.id,
                          productId: widget.produk!.productId,
                          image: widget.produk!.image,
                          name: nameController.text,
                          price: double.tryParse(priceController.text) ?? 0,
                          unit: unitController.text,
                        ),
                      );

                      back();
                    } else {
                      context.read<ProductProvider>().createProduct(
                        name: nameController.text,
                        price: double.tryParse(priceController.text) ?? 0,
                        unit: unitController.text,
                      );

                      back();
                    }
                  }
                : null,
            child: Text('Simpan'),
          ),
        ),
      ),
    );
  }

  void back() {
    Navigator.pop(context);
  }
}
