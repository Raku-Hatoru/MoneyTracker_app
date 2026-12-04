import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/bauhaus_icons.dart';
import '../../../../core/utils/idr_formatter.dart';
import '../../auth/domain/entities/auth_entities.dart';
import '../../categories/presentation/categories_provider.dart';
import '../../categories/presentation/categories_screen.dart';
import '../../wallets/presentation/wallets_provider.dart';
import '../domain/entities/transaction_entity.dart';
import 'transactions_provider.dart';

Future<void> showQuickAddTransactionSheet(
  BuildContext context, {
  String initialType = 'expense',
  TransactionEntity? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => QuickAddTransactionSheet(
      initialType: existing?.type ?? initialType,
      existing: existing,
    ),
  );
}

class QuickAddTransactionSheet extends ConsumerStatefulWidget {
  const QuickAddTransactionSheet({
    super.key,
    this.initialType = 'expense',
    this.existing,
  });

  final String initialType;
  final TransactionEntity? existing;

  @override
  ConsumerState<QuickAddTransactionSheet> createState() =>
      _QuickAddTransactionSheetState();
}

class _QuickAddTransactionSheetState
    extends ConsumerState<QuickAddTransactionSheet> {
  late String _type;
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  final TextEditingController _tagInputController = TextEditingController();

  int? _walletId;
  int? _destinationWalletId;
  int? _categoryId;
  int? _subcategoryId;
  late DateTime _selectedDate;
  late List<String> _tags;
  File? _receiptFile;
  bool _removeExistingReceipt = false;
  bool _showDetails = false;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.type ?? widget.initialType;
    _amountController = TextEditingController(
      text: ex != null ? IdrFormatter.formatNumberOnly(ex.amount) : '',
    );
    _noteController = TextEditingController(text: ex?.note ?? '');
    _walletId = ex?.walletId;
    _destinationWalletId = ex?.destinationWalletId;
    _categoryId = ex?.categoryId;
    _subcategoryId = ex?.subcategoryId;
    _selectedDate = ex != null
        ? (DateTime.tryParse(ex.transactionDate) ?? DateTime.now())
        : DateTime.now();
    _tags = ex?.tags.map((t) => t.name).toList() ?? [];
    _showDetails = ex != null &&
        (ex.subcategoryId != null ||
            ex.tags.isNotEmpty ||
            (ex.note?.isNotEmpty ?? false) ||
            ex.receiptUrl != null);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _tagInputController.dispose();
    super.dispose();
  }

  void _ensureDefaults(
    List<WalletEntity> wallets,
    List<CategoryEntity> categories,
  ) {
    if (wallets.isNotEmpty && _walletId == null) {
      _walletId = wallets.first.id;
    }
    if (_type == 'transfer' && wallets.length >= 2) {
      final src = _walletId ?? wallets.first.id;
      if (_destinationWalletId == null || _destinationWalletId == src) {
        _destinationWalletId =
            wallets.firstWhere((w) => w.id != src, orElse: () => wallets.last).id;
      }
    }
    if (_type != 'transfer') {
      final roots = categories
          .where((cat) => cat.type == _type && cat.parentId == null)
          .toList();
      if (roots.isNotEmpty &&
          (_categoryId == null ||
              !roots.any((r) => r.id == _categoryId))) {
        _categoryId = roots.first.id;
        _subcategoryId = null;
      }
    }
  }

  Future<void> _pickReceipt(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (picked != null && mounted) {
      setState(() {
        _receiptFile = File(picked.path);
        _removeExistingReceipt = false;
      });
    }
  }

  void _addTag(String raw) {
    final normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty || _tags.contains(normalized)) return;
    setState(() {
      _tags = [..._tags, normalized];
      _tagInputController.clear();
    });
  }

  Future<void> _submit() async {
    final amount = IdrFormatter.parseDigits(_amountController.text);
    if (amount <= 0) {
      setState(() => _errorText = 'MASUKKAN NOMINAL TRANSAKSI (> RP 0).');
      return;
    }
    if (_walletId == null) {
      setState(() => _errorText = 'PILIH DOMPET TERLEBIH DAHULU.');
      return;
    }
    if (_type == 'transfer' &&
        (_destinationWalletId == null || _destinationWalletId == _walletId)) {
      setState(() => _errorText = 'PILIH DOMPET TUJUAN YANG BERBEDA.');
      return;
    }
    if (_type != 'transfer' && _categoryId == null) {
      setState(() => _errorText = 'PILIH KATEGORI TERLEBIH DAHULU.');
      return;
    }

    setState(() {
      _submitting = true;
      _errorText = null;
    });

    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      await ref.read(transactionsControllerProvider.notifier).saveTransaction(
            existingId: widget.existing?.id,
            type: _type,
            amount: amount,
            walletId: _walletId!,
            destinationWalletId:
                _type == 'transfer' ? _destinationWalletId : null,
            categoryId: _type == 'transfer' ? null : _categoryId,
            subcategoryId: _type == 'transfer' ? null : _subcategoryId,
            transactionDate: dateStr,
            note: _noteController.text.trim(),
            tags: _tags,
            receiptFile: _receiptFile,
            removeReceipt: _removeExistingReceipt,
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorText = e.toString().toUpperCase();
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final wallets = ref.watch(walletsProvider);
    final categories =
        ref.watch(categoriesControllerProvider).valueOrNull ?? const [];
    final allTags = ref.watch(tagsProvider).valueOrNull ?? const [];

    _ensureDefaults(wallets, categories);

    final rootCategories = categories
        .where((cat) => cat.type == _type && cat.parentId == null)
        .toList();
    final subcategories = _categoryId == null
        ? <CategoryEntity>[]
        : categories.where((cat) => cat.parentId == _categoryId).toList();

    final bankWallet = wallets.where((w) => w.isBank).firstOrNull;
    final cashWallet = wallets.where((w) => w.isCash).firstOrNull;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.92,
        ),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(
            top: BorderSide(color: c.border, width: 3),
            left: BorderSide(color: c.border, width: 3),
            right: BorderSide(color: c.border, width: 3),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.existing != null
                            ? 'EDIT TRANSAKSI'
                            : 'CATAT CEPAT (3-4 KETUKAN)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.inkMuted,
                        ),
                      ),
                      Text(
                        widget.existing != null
                            ? 'Perbarui Catatan'
                            : 'Transaksi Baru',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: c.surfaceCard,
                        border: Border.all(color: c.border, width: 2),
                      ),
                      child: Icon(Icons.close, size: 18, color: c.ink),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_errorText != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.primaryRed,
                    border: Border.all(color: c.border, width: 2),
                  ),
                  child: Text(
                    _errorText!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: c.onPrimaryRed,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // 1. Switch Tipe: PENGELUARAN | PEMASUKAN | TRANSFER
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: c.border, width: 3),
                ),
                child: Row(
                  children: [
                    _QuickTypeOption(
                      label: 'KELUAR',
                      selected: _type == 'expense',
                      activeBg: c.primaryRed,
                      activeFg: c.onPrimaryRed,
                      onTap: () => setState(() {
                        _type = 'expense';
                        _categoryId = null;
                        _subcategoryId = null;
                      }),
                    ),
                    _QuickTypeOption(
                      label: 'MASUK',
                      selected: _type == 'income',
                      activeBg: c.tertiaryBlue,
                      activeFg: c.onTertiaryBlue,
                      onTap: () => setState(() {
                        _type = 'income';
                        _categoryId = null;
                        _subcategoryId = null;
                      }),
                    ),
                    _QuickTypeOption(
                      label: 'TRANSFER',
                      selected: _type == 'transfer',
                      activeBg: c.secondaryYellow,
                      activeFg: c.onSecondaryYellow,
                      onTap: () => setState(() {
                        _type = 'transfer';
                        _categoryId = null;
                        _subcategoryId = null;
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 2. Big Bauhaus Amount Input (IDR without decimals)
              BauhausCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NOMINAL',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: c.inkMuted,
                          ),
                        ),
                        Text(
                          'IDR (Rp)',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: c.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _amountController,
                        autofocus: widget.existing == null,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.right,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          IdrCurrencyInputFormatter(),
                        ],
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: c.ink,
                        ),
                        decoration: InputDecoration(
                          prefixText: 'Rp ',
                          prefixStyle: theme.textTheme.headlineMedium?.copyWith(
                            color: c.inkMuted,
                          ),
                          hintText: '0',
                          hintStyle: theme.textTheme.displayLarge?.copyWith(
                            color: c.inkMuted.withValues(alpha: 0.4),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3. Wallet Chips (or Transfer Direction)
              if (_type == 'transfer' && bankWallet != null && cashWallet != null) ...[
                Text(
                  'ARAH TRANSFER DOMPET',
                  style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _WalletChip(
                        title: 'BANK → TUNAI',
                        subtitle:
                            '${IdrFormatter.format(bankWallet.currentBalance)} → ${IdrFormatter.format(cashWallet.currentBalance)}',
                        selected: _walletId == bankWallet.id &&
                            _destinationWalletId == cashWallet.id,
                        onTap: () => setState(() {
                          _walletId = bankWallet.id;
                          _destinationWalletId = cashWallet.id;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _WalletChip(
                        title: 'TUNAI → BANK',
                        subtitle:
                            '${IdrFormatter.format(cashWallet.currentBalance)} → ${IdrFormatter.format(bankWallet.currentBalance)}',
                        selected: _walletId == cashWallet.id &&
                            _destinationWalletId == bankWallet.id,
                        onTap: () => setState(() {
                          _walletId = cashWallet.id;
                          _destinationWalletId = bankWallet.id;
                        }),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Text(
                  'PILIH DOMPET',
                  style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
                ),
                const SizedBox(height: 6),
                Row(
                  children: wallets.map((w) {
                    final selected = _walletId == w.id;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: w == wallets.last ? 0 : 10,
                        ),
                        child: _WalletChip(
                          title: w.name.toUpperCase(),
                          subtitle: IdrFormatter.format(w.currentBalance),
                          selected: selected,
                          onTap: () => setState(() => _walletId = w.id),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 12),

              // 4. Quick Category Grid + Quick Date Row
              if (_type != 'transfer') ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'KATEGORI UTAMA',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CategoriesScreen(),
                          ),
                        );
                      },
                      child: Text(
                        'KELOLA KATEGORI →',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.tertiaryBlue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rootCategories.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, idx) {
                    final cat = rootCategories[idx];
                    final selected = _categoryId == cat.id;
                    final catColor = BauhausIcons.parseHex(
                      cat.colorHex,
                      fallback: c.primaryRed,
                    );
                    return GestureDetector(
                      onTap: () => setState(() {
                        _categoryId = cat.id;
                        _subcategoryId = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: selected ? c.secondaryYellow : c.surfaceCard,
                          border: Border.all(
                            color: c.border,
                            width: selected ? 3 : 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: catColor,
                                border: Border.all(
                                  color: c.border,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                BauhausIcons.resolve(cat.icon),
                                size: 15,
                                color: catColor.computeLuminance() > 0.45
                                    ? Colors.black
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cat.name.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                color: selected ? c.onSecondaryYellow : c.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],

              // Date quick selector (1 tap Today / Yesterday / Calendar)
              Row(
                children: [
                  Expanded(
                    child: _DateQuickChip(
                      label: 'HARI INI',
                      selected: _isSameDay(_selectedDate, DateTime.now()),
                      onTap: () =>
                          setState(() => _selectedDate = DateTime.now()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DateQuickChip(
                      label: 'KEMARIN',
                      selected: _isSameDay(
                        _selectedDate,
                        DateTime.now().subtract(const Duration(days: 1)),
                      ),
                      onTap: () => setState(
                        () => _selectedDate =
                            DateTime.now().subtract(const Duration(days: 1)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null && mounted) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: c.surfaceCard,
                          border: Border.all(color: c.border, width: 2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.calendar_today, size: 14, color: c.ink),
                            const SizedBox(width: 6),
                            Text(
                              DateFormat('dd MMM yyyy').format(_selectedDate),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: c.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Primary Save Action right in Quick Section (3-4 taps!)
              BauhausButton(
                label: widget.existing != null
                    ? 'PERBARUI TRANSAKSI'
                    : 'SIMPAN TRANSAKSI',
                variant: BauhausButtonVariant.tertiary,
                trailingIcon: Icons.arrow_forward,
                isLoading: _submitting,
                onPressed: _submitting ? null : _submit,
              ),
              const SizedBox(height: 14),

              // Bottom Collapsible "DETAIL TAMBAHAN"
              GestureDetector(
                onTap: () => setState(() => _showDetails = !_showDetails),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: c.surfaceContainer,
                    border: Border.all(color: c.border, width: 2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DETAIL TAMBAHAN (SUBKATEGORI, TAG, STRUK)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.ink,
                        ),
                      ),
                      Icon(
                        _showDetails
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: c.ink,
                      ),
                    ],
                  ),
                ),
              ),

              if (_showDetails) ...[
                const SizedBox(height: 12),
                BauhausCard(
                  showShadow: false,
                  borderWidth: 2,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_type != 'transfer' && subcategories.isNotEmpty) ...[
                        Text(
                          'SUBKATEGORI',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: c.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: subcategories.map((sub) {
                            final selected = _subcategoryId == sub.id;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _subcategoryId = selected ? null : sub.id;
                              }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? c.secondaryYellow
                                      : c.surfaceCard,
                                  border: Border.all(color: c.border, width: 2),
                                ),
                                child: Text(
                                  sub.name.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: selected
                                        ? c.onSecondaryYellow
                                        : c.ink,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Note
                      BauhausInput(
                        label: 'CATATAN SINGKAT',
                        controller: _noteController,
                        hintText: 'Contoh: Kopi pagi bersama tim',
                      ),
                      const SizedBox(height: 12),

                      // Custom Tags + Autocomplete Suggestions
                      BauhausInput(
                        label: 'TAG KUSTOM',
                        controller: _tagInputController,
                        hintText: 'Ketik tag lalu tekan +',
                        onSubmitted: _addTag,
                        suffixWidget: InkWell(
                          onTap: () => _addTag(_tagInputController.text),
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: c.secondaryYellow,
                              border: Border(
                                left: BorderSide(color: c.border, width: 2),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.add,
                              color: c.onSecondaryYellow,
                            ),
                          ),
                        ),
                      ),
                      if (_tags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _tags.map((tag) {
                            return GestureDetector(
                              onTap: () => setState(() {
                                _tags = _tags.where((t) => t != tag).toList();
                              }),
                              child: BauhausBadge(
                                label: '#$tag ✕',
                                backgroundColor: c.tertiaryBlue,
                                foregroundColor: c.onTertiaryBlue,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      if (allTags.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'SARAN TAG:',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: c.inkMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: allTags
                              .where((t) => !_tags.contains(t.name))
                              .take(8)
                              .map((t) {
                            return GestureDetector(
                              onTap: () => _addTag(t.name),
                              child: BauhausBadge(
                                label: '+ #${t.name}',
                                backgroundColor: c.surfaceContainer,
                                foregroundColor: c.ink,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 14),

                      // Receipt Photo Picker
                      Text(
                        'FOTO STRUK (OPSIONAL)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: c.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: BauhausButton(
                              label: 'KAMERA',
                              leadingIcon: Icons.camera_alt_outlined,
                              variant: BauhausButtonVariant.outline,
                              onPressed: () => _pickReceipt(ImageSource.camera),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: BauhausButton(
                              label: 'GALERI',
                              leadingIcon: Icons.photo_library_outlined,
                              variant: BauhausButtonVariant.outline,
                              onPressed: () =>
                                  _pickReceipt(ImageSource.gallery),
                            ),
                          ),
                        ],
                      ),
                      if (_receiptFile != null) ...[
                        const SizedBox(height: 10),
                        Stack(
                          children: [
                            Container(
                              height: 140,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                border: Border.all(color: c.border, width: 2),
                              ),
                              child: Image.file(
                                _receiptFile!,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: GestureDetector(
                                onTap: () => setState(() => _receiptFile = null),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  color: c.primaryRed,
                                  child: Icon(
                                    Icons.close,
                                    size: 16,
                                    color: c.onPrimaryRed,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else if (widget.existing?.receiptUrl != null &&
                          !_removeExistingReceipt) ...[
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Struk terlampir sebelumnya',
                              style: theme.textTheme.bodySmall,
                            ),
                            TextButton(
                              onPressed: () => setState(
                                () => _removeExistingReceipt = true,
                              ),
                              child: const Text('HAPUS STRUK'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _QuickTypeOption extends StatelessWidget {
  const _QuickTypeOption({
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.activeFg,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeBg;
  final Color activeFg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          color: selected ? activeBg : c.surfaceCard,
          alignment: Alignment.center,
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? activeFg : c.ink,
                ),
          ),
        ),
      ),
    );
  }
}

class _WalletChip extends StatelessWidget {
  const _WalletChip({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? c.secondaryYellow : c.surfaceCard,
          border: Border.all(color: c.border, width: selected ? 3 : 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected ? c.onSecondaryYellow : c.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: selected ? c.onSecondaryYellow : c.inkMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateQuickChip extends StatelessWidget {
  const _DateQuickChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? c.ink : c.surfaceCard,
          border: Border.all(color: c.border, width: 2),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? c.surface : c.ink,
              ),
        ),
      ),
    );
  }
}
