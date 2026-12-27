import 'package:flutter/material.dart';
import 'package:jim_bro/local_storage/storage_service.dart';
import 'package:jim_bro/models/product.dart';
import 'package:jim_bro/services/barcode_scanner.dart';
import 'package:jim_bro/services/products.dart';
import 'package:jim_bro/theme/theme.dart';
import 'package:jim_bro/widgets/glass.dart';

/// A barcode and what is known about it. Without a product, the user wants to add it by hand.
typedef ScannedFood = ({String barcode, Product? product});

/// Lets the user scan the barcode of packaged food, or type it. Returns null if they cancel.
Future<ScannedFood?> showProductDialog(BuildContext context) =>
    showGlassDialog<ScannedFood>(context: context, builder: (_) => const _ProductDialog());

class _ProductDialog extends StatefulWidget {
  const _ProductDialog();

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

enum _Step { scan, ask, search, unknown, failed }

class _ProductDialogState extends State<_ProductDialog> {
  final _number = TextEditingController();
  _Step _step = _Step.scan;
  String _barcode = '', _problem = '';
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _scan(String text) {
    final barcode = Product.parseBarcode(text);
    // the camera sometimes misreads a digit, and tries again right away
    if (barcode != null && _step == _Step.scan) _find(barcode);
  }

  void _submit() {
    final barcode = Product.parseBarcode(_number.text);
    setState(() => _error = barcode == null ? 'Check the number' : null);
    if (barcode != null) _find(barcode);
  }

  Future<void> _find(String barcode) async {
    _barcode = barcode;
    setState(() => _step = _Step.search);
    final known = await StorageService.getProduct(barcode);
    if (known != null) return _finish(known);
    if (await StorageService.mayLookUpProducts()) return _lookUp();
    if (mounted) setState(() => _step = _Step.ask);
  }

  Future<void> _allow() async {
    setState(() => _step = _Step.search);
    await StorageService.allowProductLookups();
    await _lookUp();
  }

  Future<void> _lookUp() async {
    if (!mounted) return;
    setState(() => _step = _Step.search);
    try {
      final product = await Products.instance.lookUp(_barcode);
      if (product != null) return _finish(product);
      if (mounted) setState(() => _step = _Step.unknown);
    } on ProductException catch (error) {
      if (!mounted) return;
      setState(() {
        _step = _Step.failed;
        _problem = error.message;
      });
    }
  }

  void _finish(Product? product) {
    if (mounted) Navigator.of(context).pop((barcode: _barcode, product: product));
  }

  @override
  Widget build(BuildContext context) {
    final cancel = TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel'));
    final byHand = OutlinedButton(onPressed: () => _finish(null), child: const Text('By hand'));
    return GlassDialog(
      title: Text(switch (_step) {
        _Step.ask => 'Look up online?',
        _Step.unknown => 'Unknown product',
        _Step.failed => 'No answer',
        _ => 'Barcode',
      }),
      content: SizedBox(
        width: 400,
        child: switch (_step) {
          _Step.scan => _buildScan(),
          _Step.search => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(semanticsLabel: 'Looking for the product'),
              ),
            ),
          _Step.ask => const Text(
              'JimBro can find packaged food in Open Food Facts, a free database made by volunteers. Only the barcode is sent.',
            ),
          _Step.unknown => Text(
              '$_barcode is not in Open Food Facts. Add it by hand once, and JimBro knows it the next time.',
            ),
          _Step.failed => Text(_problem),
        },
      ),
      actions: switch (_step) {
        _Step.scan => [cancel, ElevatedButton(onPressed: _submit, child: const Text('Search'))],
        _Step.search => [cancel],
        _Step.ask => [cancel, byHand, ElevatedButton(onPressed: _allow, child: const Text('Look up'))],
        _Step.unknown => [cancel, ElevatedButton(onPressed: () => _finish(null), child: const Text('Add by hand'))],
        _Step.failed => [cancel, byHand, ElevatedButton(onPressed: _lookUp, child: const Text('Try again'))],
      },
    );
  }

  Widget _buildScan() {
    final p = context.palette, scanner = BarcodeScanner.instance;
    final isLow = MediaQuery.sizeOf(context).height < 500;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scanner.isAvailable) ...[
          Semantics(
            label: 'Camera',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: p.soft,
                child: SizedBox(
                  height: isLow ? 110 : 200,
                  child: scanner.build(
                    onScan: _scan,
                    onError: (isForbidden) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          isForbidden ? 'JimBro may not use the camera. You can allow it in the settings of your phone.' : "The camera doesn't work.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: p.ink2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: _number,
          autofocus: !scanner.isAvailable,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(labelText: 'Number below the barcode', errorText: _error),
          onSubmitted: (_) => _submit(),
        ),
      ],
    );
  }
}
