import 'package:kasirku/hepers/database_helper.dart';
import 'package:kasirku/models/product_model.dart';
import 'package:kasirku/providers/product_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kasirku/components/components.dart';
import 'package:kasirku/pages/manage.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

class ProductPage extends StatefulWidget {
  const new({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, value, child) {
        return Scaffold(
          appBar: AppBar(
            title: Text('Produk'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ManagePage()),
                    );

                    setState(() {});
                  },
                  icon: Icon(LucideIcons.plus),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: RegularFormInput(
                  controller: searchController,
                  hintText: 'Search by product name or SKU',
                  icon: Icon(LucideIcons.search, size: 22),
                ),
              ),
              Expanded(
                child: FutureBuilder(
                  future: DatabaseHelper.instance.readProducts(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    final products = snapshot.data ?? [];
                    if (products.isEmpty) {
                      return Center(
                        child: RegularText(
                          text: 'Data tidak ditemukan.',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
                      itemCount: products.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 3 / 4,
                      ),
                      itemBuilder: (context, index) {
                        final data = products[index];
                        return CardProduct(
                          isProductPage: true,
                          onRefresh: () {
                            setState(() {});
                          },
                          data: data,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
