import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'product.dart';
import 'products_store.dart';
import 'widgets.dart';

Future<Product?> openProductForm(BuildContext context, [Product? product]) {
  return Navigator.of(context).push<Product>(
    MaterialPageRoute(builder: (_) => ProductFormPage(product: product)),
  );
}

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.product?.title);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late final _price = TextEditingController(
    text: widget.product?.price.toString(),
  );
  late final _stock = TextEditingController(
    text: widget.product?.stock.toString(),
  );
  late final _brand = TextEditingController(text: widget.product?.brand);
  late final _category = TextEditingController(text: widget.product?.category);
  bool _saving = false;

  bool get _isNew => widget.product == null;

  @override
  void dispose() {
    for (final c in [_title, _description, _price, _stock, _brand, _category]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? "To'ldirish shart" : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final store = context.read<ProductsStore>();
    final input = ProductInput(
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category.text.trim(),
      brand: _brand.text.trim(),
      price: double.parse(_price.text.trim()),
      stock: int.parse(_stock.text.trim()),
    );
    setState(() => _saving = true);
    try {
      final product = _isNew
          ? await store.add(input)
          : await store.update(widget.product!, input);
      if (!mounted) return;
      showMessage(
        context,
        _isNew
            ? 'POST: "${product.title}" yaratildi (id: ${product.id})'
            : 'PUT: "${product.title}" yangilandi',
      );
      Navigator.pop(context, product);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, 'Xatolik: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? "Yangi mahsulot (POST)" : 'Tahrirlash (PUT)'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Nomi',
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Tavsif',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _price,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Narxi (\$)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        double.tryParse((value ?? '').trim()) == null
                        ? "Narxni kiriting"
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stock,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Soni',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        int.tryParse((value ?? '').trim()) == null
                        ? 'Sonini kiriting'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _brand,
              decoration: const InputDecoration(
                labelText: 'Brend',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _category,
              decoration: const InputDecoration(
                labelText: 'Kategoriya',
                hintText: 'beauty, groceries, smartphones...',
                border: OutlineInputBorder(),
              ),
              validator: _required,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(_isNew ? 'POST /products/add' : 'PUT /products/{id}'),
            ),
          ],
        ),
      ),
    );
  }
}
