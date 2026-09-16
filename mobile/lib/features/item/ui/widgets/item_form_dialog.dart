import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pos_app/features/transaction/models/transaction_models.dart';
import 'package:pos_app/features/item/providers/item_provider.dart';
import 'package:pos_app/core/theme/notification_helper.dart';
import 'package:pos_app/core/ui/item_image.dart';

class ItemFormSheet extends ConsumerStatefulWidget {
  final ItemModel? initialItem;
  const ItemFormSheet({super.key, this.initialItem});

  @override
  ConsumerState<ItemFormSheet> createState() => _ItemFormSheetState();
}

class _ItemFormSheetState extends ConsumerState<ItemFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _descriptionController;
  late TextEditingController _stockController;
  late TextEditingController _priceController;
  late TextEditingController _buyPriceController;
  late TextEditingController _imageUrlController;
  late bool _isStockManaged;
  bool _isLoading = false;
  bool _isUploading = false;
  List<Map<String, dynamic>> _stockChanges = [];
  bool _isLoadingStockChanges = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialItem?.name ?? '',
    );
    _skuController = TextEditingController(text: widget.initialItem?.sku ?? '');
    _descriptionController = TextEditingController(
      text: widget.initialItem?.description ?? '',
    );
    _stockController = TextEditingController(
      text: widget.initialItem?.stock.toString() ?? '0',
    );
    _priceController = TextEditingController(
      text: widget.initialItem?.price.toStringAsFixed(0) ?? '0',
    );
    _buyPriceController = TextEditingController(
      text: widget.initialItem?.buyPrice?.toStringAsFixed(0) ?? '0',
    );
    _imageUrlController = TextEditingController(
      text: widget.initialItem?.imageUrl ?? '',
    );
    _isStockManaged = widget.initialItem?.isStockManaged ?? true;

    _priceController.addListener(_onPriceChanged);
    _buyPriceController.addListener(_onPriceChanged);

    if (widget.initialItem != null) {
      _loadStockChanges(widget.initialItem!.id);
    }
  }

  void _onPriceChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadStockChanges(int itemId) async {
    setState(() => _isLoadingStockChanges = true);
    final repository = ref.read(itemRepositoryProvider);
    final changes = await repository.getStockHistory(itemId);
    if (mounted) {
      setState(() {
        _stockChanges = changes;
        _isLoadingStockChanges = false;
      });
    }
  }

  @override
  void dispose() {
    _priceController.removeListener(_onPriceChanged);
    _buyPriceController.removeListener(_onPriceChanged);
    _nameController.dispose();
    _skuController.dispose();
    _descriptionController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    _buyPriceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  String? get _previewUrl {
    final url = _imageUrlController.text.trim();
    if (url.isEmpty) return null;
    return url;
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final XFile? file = await picker.pickImage(
        source: source,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 50,
      );
      if (file == null) return;

      setState(() => _isUploading = true);

      final bytes = await file.readAsBytes();
      final fileName = file.name;

      final repository = ref.read(itemRepositoryProvider);
      final url = await repository.uploadImage(bytes, fileName);

      if (url != null) {
        setState(() {
          _imageUrlController.text = url;
          _isUploading = false;
        });
        if (mounted) {
          showTopSnackBar(
            context,
            'Gambar berhasil diunggah!',
            backgroundColor: const Color(0xFF00AA5B),
          );
        }
      } else {
        throw Exception('Gagal mendapatkan URL gambar');
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        showTopSnackBar(
          context,
          'Gagal mengunggah gambar: $e',
          backgroundColor: Colors.red[700],
        );
      }
    }
  }

  void _deleteItem() async {
    final item = widget.initialItem;
    if (item == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item?'),
        content: Text(
          'Delete "${item.name}"? This item will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      final itemCrud = ref.read(itemCrudProvider);
      final success = await itemCrud.deleteItem(item.id);

      if (context.mounted) {
        if (success) {
          showTopSnackBar(
            context,
            'Item deleted successfully!',
            backgroundColor: const Color(0xFF00AA5B),
          );
          ref.invalidate(paginatedItemsProvider);
          ref.invalidate(paginatedFilteredItemsProvider);
          Navigator.pop(context); // close the form sheet
        } else {
          showTopSnackBar(
            context,
            'Failed to delete item',
            backgroundColor: Colors.red,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialItem != null;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEditing ? 'Edit Item' : 'Tambah Item',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isEditing)
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: _deleteItem,
                      ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Form body
          Flexible(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                shrinkWrap: true,
                children: [
                  // Image Section
                  GestureDetector(
                    onTap: _showImageOptions,
                    child: Container(
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _previewUrl != null
                              ? const Color(0xFF00AA5B)
                              : Colors.grey[300]!,
                          style: _previewUrl != null
                              ? BorderStyle.solid
                              : BorderStyle.none,
                        ),
                      ),
                      child: _isUploading
                          ? const Center(child: CircularProgressIndicator())
                          : _previewUrl != null
                          ? Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: ItemImage(
                                    imageUrl: _imageUrlController.text.trim(),
                                    fit: BoxFit.cover,
                                    errorWidget: const Center(
                                      child: Icon(
                                        Icons.broken_image,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _imageUrlController.clear(),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 8,
                                  left: 0,
                                  right: 0,
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Tap untuk ganti foto',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_a_photo_outlined,
                                  size: 36,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tambah Foto Item',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  'Kamera, Galeri, atau URL • Maks 2MB',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Name
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Item',
                      prefixIcon: Icon(Icons.label_outline),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  // SKU
                  TextFormField(
                    controller: _skuController,
                    decoration: const InputDecoration(
                      labelText: 'SKU / Barcode',
                      prefixIcon: Icon(Icons.qr_code_2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Description
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      prefixIcon: Icon(Icons.info_outline),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  // Price Row
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _buyPriceController,
                          decoration: const InputDecoration(
                            labelText: 'Harga Beli',
                            prefixText: 'Rp ',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Wajib';
                            if (double.tryParse(v) == null) return 'Angka';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          decoration: const InputDecoration(
                            labelText: 'Harga Jual',
                            prefixText: 'Rp ',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Wajib';
                            if (double.tryParse(v) == null) return 'Angka';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  Builder(
                    builder: (context) {
                      final buyVal =
                          double.tryParse(_buyPriceController.text) ?? 0;
                      final sellVal =
                          double.tryParse(_priceController.text) ?? 0;
                      final isLoss =
                          buyVal > 0 && sellVal > 0 && sellVal < buyVal;
                      if (!isLoss) return const SizedBox.shrink();

                      final currencyFormat = NumberFormat.currency(
                        locale: 'id_ID',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      );
                      final loss = buyVal - sellVal;

                      return Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFED7AA)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                              color: Color(0xFFC2410C),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Perhatian: Harga jual lebih rendah dari harga beli (potensi rugi ${currencyFormat.format(loss)}/item)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFC2410C),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  // Stock
                  TextFormField(
                    controller: _stockController,
                    decoration: const InputDecoration(
                      labelText: 'Stok',
                      prefixIcon: Icon(Icons.inventory_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Wajib';
                      if (int.tryParse(v) == null) return 'Angka';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  // Stock Toggle
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kelola Stok?',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Switch(
                          value: _isStockManaged,
                          activeThumbColor: const Color(0xFF00AA5B),
                          onChanged: (val) =>
                              setState(() => _isStockManaged = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (isEditing) ...[
                    const Divider(height: 32),
                    const Row(
                      children: [
                        Icon(Icons.history, size: 18, color: Colors.grey),
                        SizedBox(width: 6),
                        Text(
                          'Riwayat Penyesuaian Stok',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _isLoadingStockChanges
                        ? const Center(child: CircularProgressIndicator())
                        : _stockChanges.isEmpty
                        ? const Text(
                            'Belum ada riwayat penyesuaian stok manual.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              fontStyle: FontStyle.italic,
                            ),
                          )
                        : Container(
                            constraints: const BoxConstraints(maxHeight: 180),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(0xFFE5E7EB),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: _stockChanges.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final log = _stockChanges[index];
                                final String source = log['source'] ?? 'manual';
                                final int difference =
                                    (log['difference'] as num?)?.toInt() ?? 0;
                                final String? note = log['note'];
                                final String createdAtStr =
                                    log['created_at'] ?? '';
                                final String formattedDate =
                                    createdAtStr.isNotEmpty
                                    ? DateFormat(
                                        'dd/MM/yy HH:mm',
                                      ).format(_parseDateTime(createdAtStr))
                                    : '-';

                                final isPos = difference > 0;
                                final Color diffColor = isPos
                                    ? Colors.green
                                    : Colors.red;
                                final String diffStr = isPos
                                    ? '+$difference'
                                    : '$difference';

                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 2,
                                  ),
                                  title: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Sumber: ${source.toUpperCase()}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        diffStr,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: diffColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  subtitle: Text(
                                    'Tanggal: $formattedDate\nKeterangan: ${note ?? "-"}',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                );
                              },
                            ),
                          ),
                    const SizedBox(height: 16),
                  ],
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading || _isUploading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isEditing ? 'Simpan Perubahan' : 'Tambah Item',
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil Foto via Kamera'),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Masukkan URL Gambar'),
              onTap: () {
                Navigator.pop(context);
                _showUrlInputDialog();
              },
            ),
            if (_imageUrlController.text.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: const Text(
                  'Hapus Gambar',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _imageUrlController.clear());
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showUrlInputDialog() async {
    final urlController = TextEditingController(text: _imageUrlController.text);
    final url = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('URL Gambar'),
        content: TextField(
          controller: urlController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'https://example.com/image.jpg',
            labelText: 'URL',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = urlController.text.trim();
              if (val.isEmpty) {
                Navigator.pop(context, '');
                return;
              }
              if (val.length > 255) {
                showTopSnackBar(
                  context,
                  '⚠️ URL gambar terlalu panjang (maksimal 255 karakter). Silakan gunakan gambar yang diunggah dari kamera/galeri.',
                  backgroundColor: Colors.amber[800],
                );
                return;
              }
              if (val.startsWith('data:image/') || val.contains(';base64,')) {
                showTopSnackBar(
                  context,
                  '⚠️ Input tidak boleh berupa kode Base64. Harap masukkan URL link gambar yang valid.',
                  backgroundColor: Colors.amber[800],
                );
                return;
              }
              Navigator.pop(context, val);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (url != null) {
      setState(() => _imageUrlController.text = url);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final buyPrice = double.tryParse(_buyPriceController.text) ?? 0;
    final sellPrice = double.tryParse(_priceController.text) ?? 0;

    if (buyPrice > 0 && sellPrice < buyPrice) {
      final currencyFormat = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      );
      final lossAmount = buyPrice - sellPrice;

      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 24),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Konfirmasi Jual Rugi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Harga jual (${currencyFormat.format(sellPrice)}) lebih rendah dari harga beli (${currencyFormat.format(buyPrice)}).',
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Text(
                  'Item ini akan mencatatkan potensi rugi ${currencyFormat.format(lossAmount)} per barang saat terjual.\n\nApakah Anda yakin ingin tetap menyimpan harga ini?',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFC2410C),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Periksa Kembali'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00AA5B),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ya, Lanjutkan'),
            ),
          ],
        ),
      );

      if (confirm != true) return;
    }

    setState(() => _isLoading = true);

    final item = ItemModel(
      id: widget.initialItem?.id ?? 0,
      name: _nameController.text.trim(),
      sku: _skuController.text.trim().isEmpty
          ? null
          : _skuController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      stock: int.parse(_stockController.text),
      buyPrice: double.parse(_buyPriceController.text),
      price: double.parse(_priceController.text),
      isStockManaged: _isStockManaged,
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
    );

    final isEditing = widget.initialItem != null;
    final itemCrud = ref.read(itemCrudProvider);

    try {
      final success = isEditing
          ? await itemCrud.updateItem(item)
          : await itemCrud.createItem(item);

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          showTopSnackBar(
            context,
            isEditing
                ? 'Item updated successfully!'
                : 'Item created successfully!',
            backgroundColor: const Color(0xFF00AA5B),
          );
          ref.invalidate(paginatedItemsProvider);
          ref.invalidate(paginatedFilteredItemsProvider);
        } else {
          showTopSnackBar(
            context,
            'Failed to save item',
            backgroundColor: Colors.red[700],
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showTopSnackBar(
          context,
          'Gagal menyimpan: $e',
          backgroundColor: Colors.red[700],
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  DateTime _parseDateTime(dynamic raw) {
    if (raw == null) return DateTime.now();
    if (raw is DateTime) return raw;
    if (raw is num) {
      return DateTime.fromMillisecondsSinceEpoch(raw.toInt() * 1000).toLocal();
    }
    final str = raw.toString().trim();
    if (str.isEmpty) return DateTime.now();
    final parsedInt = int.tryParse(str);
    if (parsedInt != null) {
      return DateTime.fromMillisecondsSinceEpoch(parsedInt * 1000).toLocal();
    }
    try {
      if (!str.contains('Z') &&
          !str.contains('+') &&
          !RegExp(r'-\d{2}:\d{2}$').hasMatch(str)) {
        final formatted = str.replaceAll(' ', 'T') + 'Z';
        return DateTime.parse(formatted).toLocal();
      }
      return DateTime.parse(str).toLocal();
    } catch (_) {
      try {
        return DateTime.parse(str).toLocal();
      } catch (_) {
        return DateTime.now();
      }
    }
  }
}
