import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/bauhaus_colors.dart';
import '../../../../core/theme/bauhaus_widgets.dart';
import '../../../../core/utils/bauhaus_icons.dart';
import '../../auth/domain/entities/auth_entities.dart';
import 'categories_provider.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  String _selectedType = 'expense';

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(categoriesControllerProvider);

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        backgroundColor: c.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KRONO // FITUR #2',
              style: theme.textTheme.labelSmall?.copyWith(color: c.inkMuted),
            ),
            Text(
              'Kategori & Subkategori',
              style: theme.textTheme.headlineSmall?.copyWith(color: c.ink),
            ),
          ],
        ),
      ),
      floatingActionButton: GestureDetector(
        onTap: () => _openFormSheet(context, type: _selectedType),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: c.primaryRed,
            border: Border.all(color: c.border, width: 3),
            boxShadow: [
              BoxShadow(color: c.shadow, offset: const Offset(4, 4)),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, color: c.onPrimaryRed, size: 20),
              const SizedBox(width: 8),
              Text(
                'KATEGORI BARU',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: c.onPrimaryRed,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: _TypeTab(
                    label: 'PENGELUARAN',
                    active: _selectedType == 'expense',
                    activeColor: c.primaryRed,
                    activeTextColor: c.onPrimaryRed,
                    onTap: () => setState(() => _selectedType = 'expense'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TypeTab(
                    label: 'PEMASUKAN',
                    active: _selectedType == 'income',
                    activeColor: c.tertiaryBlue,
                    activeTextColor: c.onTertiaryBlue,
                    onTap: () => setState(() => _selectedType = 'income'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: categoriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: BauhausCard(
                    child: Text('Gagal memuat kategori: $err'),
                  ),
                ),
              ),
              data: (all) {
                final roots = all
                    .where((cat) =>
                        cat.type == _selectedType && cat.parentId == null)
                    .toList();

                if (roots.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: BauhausCard(
                        child: Text(
                          'Belum ada kategori untuk tipe ini.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(categoriesControllerProvider.notifier).refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    itemCount: roots.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final root = roots[index];
                      final children = all
                          .where((sub) => sub.parentId == root.id)
                          .toList();
                      final rootColor = BauhausIcons.parseHex(
                        root.colorHex,
                        fallback: c.primaryRed,
                      );

                      return BauhausCard(
                        showShadow: false,
                        borderWidth: 2.5,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: rootColor,
                                    border:
                                        Border.all(color: c.border, width: 2),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    BauhausIcons.resolve(root.icon),
                                    color: _contrastOn(rootColor),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        root.name.toUpperCase(),
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(color: c.ink),
                                      ),
                                      Text(
                                        '${children.length} subkategori • ${root.colorHex}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Tambah Subkategori',
                                  onPressed: () => _openFormSheet(
                                    context,
                                    type: _selectedType,
                                    parentId: root.id,
                                  ),
                                  icon: Icon(
                                    Icons.playlist_add,
                                    color: c.tertiaryBlue,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Edit Kategori',
                                  onPressed: () => _openFormSheet(
                                    context,
                                    type: _selectedType,
                                    existing: root,
                                  ),
                                  icon: Icon(Icons.edit_outlined, color: c.ink),
                                ),
                                IconButton(
                                  tooltip: 'Hapus Kategori',
                                  onPressed: () => _confirmDelete(root),
                                  icon: Icon(
                                    Icons.delete_outline,
                                    color: c.primaryRed,
                                  ),
                                ),
                              ],
                            ),
                            if (children.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.only(left: 12),
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(color: c.border, width: 2),
                                  ),
                                ),
                                child: Column(
                                  children: children.map((sub) {
                                    final subColor = BauhausIcons.parseHex(
                                      sub.colorHex,
                                      fallback: c.tertiaryBlue,
                                    );
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.surfaceContainer,
                                        border: Border.all(
                                          color: c.border,
                                          width: 2,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 26,
                                            height: 26,
                                            decoration: BoxDecoration(
                                              color: subColor,
                                              border: Border.all(
                                                color: c.border,
                                                width: 1.5,
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: Icon(
                                              BauhausIcons.resolve(sub.icon),
                                              color: _contrastOn(subColor),
                                              size: 14,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              sub.name,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: c.ink,
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () => _openFormSheet(
                                              context,
                                              type: _selectedType,
                                              parentId: root.id,
                                              existing: sub,
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Icon(
                                                Icons.edit_outlined,
                                                size: 18,
                                                color: c.ink,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          InkWell(
                                            onTap: () => _confirmDelete(sub),
                                            child: Padding(
                                              padding: const EdgeInsets.all(4),
                                              child: Icon(
                                                Icons.delete_outline,
                                                size: 18,
                                                color: c.primaryRed,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFormSheet(
    BuildContext context, {
    required String type,
    int? parentId,
    CategoryEntity? existing,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategoryFormSheet(
        type: type,
        parentId: parentId,
        existing: existing,
      ),
    );
  }

  Future<void> _confirmDelete(CategoryEntity category) async {
    final c = context.bauhaus;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surfaceCard,
        shape: Border.all(color: c.border, width: 3),
        title: Text(
          'HAPUS KATEGORI?',
          style: Theme.of(ctx).textTheme.headlineSmall,
        ),
        content: Text(
          'Kategori "${category.name}"${category.parentId == null ? " beserta subkategorinya" : ""} akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('BATAL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.primaryRed,
              foregroundColor: c.onPrimaryRed,
              shape: const RoundedRectangleBorder(),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref
          .read(categoriesControllerProvider.notifier)
          .deleteCategory(category.id);
    }
  }

  Color _contrastOn(Color bg) {
    return bg.computeLuminance() > 0.45 ? Colors.black : Colors.white;
  }
}

class _TypeTab extends StatelessWidget {
  const _TypeTab({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.activeTextColor,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color activeColor;
  final Color activeTextColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? activeColor : c.surfaceCard,
          border: Border.all(color: c.border, width: 2.5),
          boxShadow: active
              ? [BoxShadow(color: c.shadow, offset: const Offset(3, 3))]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: active ? activeTextColor : c.ink,
              ),
        ),
      ),
    );
  }
}

class _CategoryFormSheet extends ConsumerStatefulWidget {
  const _CategoryFormSheet({
    required this.type,
    this.parentId,
    this.existing,
  });

  final String type;
  final int? parentId;
  final CategoryEntity? existing;

  @override
  ConsumerState<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<_CategoryFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _hexController;
  late String _selectedIcon;
  late String _selectedHex;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedIcon = widget.existing?.icon ?? 'category';
    _selectedHex = widget.existing?.colorHex ?? '#B7102A';
    _hexController = TextEditingController(text: _selectedHex);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _hexController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final hex = _hexController.text.trim().toUpperCase();
    if (name.isEmpty) {
      setState(() => _error = 'Nama kategori wajib diisi.');
      return;
    }
    if (!RegExp(r'^#[0-9A-F]{6}$').hasMatch(hex)) {
      setState(() => _error = 'Format warna hex harus #RRGGBB (contoh: #B7102A).');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final ctrl = ref.read(categoriesControllerProvider.notifier);
      if (widget.existing != null) {
        await ctrl.updateCategory(
          id: widget.existing!.id,
          name: name,
          type: widget.type,
          parentId: widget.parentId ?? widget.existing!.parentId,
          icon: _selectedIcon,
          colorHex: hex,
        );
      } else {
        await ctrl.createCategory(
          name: name,
          type: widget.type,
          parentId: widget.parentId,
          icon: _selectedIcon,
          colorHex: hex,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.bauhaus;
    final theme = Theme.of(context);
    final isSub = widget.parentId != null || widget.existing?.parentId != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceCard,
          border: Border(
            top: BorderSide(color: c.border, width: 3),
            left: BorderSide(color: c.border, width: 3),
            right: BorderSide(color: c.border, width: 3),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.existing != null
                        ? (isSub ? 'EDIT SUBKATEGORI' : 'EDIT KATEGORI')
                        : (isSub ? 'TAMBAH SUBKATEGORI' : 'TAMBAH KATEGORI'),
                    style: theme.textTheme.headlineSmall?.copyWith(color: c.ink),
                  ),
                  BauhausBadge(
                    label: widget.type == 'income' ? 'MASUK' : 'KELUAR',
                    backgroundColor:
                        widget.type == 'income' ? c.tertiaryBlue : c.primaryRed,
                    foregroundColor: Colors.white,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.primaryRed,
                    border: Border.all(color: c.border, width: 2),
                  ),
                  child: Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: c.onPrimaryRed,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              BauhausInput(
                label: 'NAMA ${isSub ? "SUBKATEGORI" : "KATEGORI"}',
                controller: _nameController,
                hintText: isSub ? 'Contoh: Kopi & Camilan' : 'Contoh: Investasi',
              ),
              const SizedBox(height: 16),
              Text(
                'PILIH IKON',
                style: theme.textTheme.labelMedium?.copyWith(color: c.ink),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: BauhausIcons.options.map((opt) {
                  final selected = _selectedIcon == opt.key;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIcon = opt.key),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color:
                            selected ? c.secondaryYellow : c.surfaceContainer,
                        border: Border.all(
                          color: c.border,
                          width: selected ? 3 : 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            opt.icon,
                            size: 20,
                            color: selected ? c.onSecondaryYellow : c.ink,
                          ),
                          Text(
                            opt.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 8,
                              color: selected ? c.onSecondaryYellow : c.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'WARNA BAUHAUS / KUSTOM HEX',
                style: theme.textTheme.labelMedium?.copyWith(color: c.ink),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: BauhausIcons.paletteHexes.map((hex) {
                  final selected = _selectedHex.toUpperCase() == hex;
                  final color = BauhausIcons.parseHex(hex);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedHex = hex;
                        _hexController.text = hex;
                      });
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        border: Border.all(
                          color: c.border,
                          width: selected ? 3.5 : 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: selected
                          ? Icon(
                              Icons.check,
                              size: 18,
                              color: color.computeLuminance() > 0.45
                                  ? Colors.black
                                  : Colors.white,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              BauhausInput(
                label: 'KODE HEX KUSTOM',
                controller: _hexController,
                hintText: '#B7102A',
              ),
              const SizedBox(height: 20),
              BauhausButton(
                label: widget.existing != null
                    ? 'SIMPAN PERUBAHAN'
                    : 'BUAT KATEGORI',
                trailingIcon: Icons.check,
                isLoading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
