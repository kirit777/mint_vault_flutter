import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/currency_data.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/expense_model.dart';
import '../../data/services/receipt_storage_service.dart';
import '../../state/vault_controller.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/mint_button.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/vault_card.dart';
import '../warranty/add_warranty_screen.dart';

class AddExpenseScreen extends StatefulWidget {
  final ExpenseModel? existingExpense;
  final VoidCallback? onSavedSuccess;

  const AddExpenseScreen({
    super.key,
    this.existingExpense,
    this.onSavedSuccess,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  late String _category;
  late String _paymentMethod;
  late DateTime _date;
  String? _receiptPath;
  bool _alsoAddWarranty = false;
  bool _saving = false;

  bool get _isEditing => widget.existingExpense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingExpense;

    _category = e?.category ?? AppConstants.categories.first.name;
    _paymentMethod = e?.paymentMethod ?? AppConstants.paymentMethods.first;
    _date = e?.date ?? DateTime.now();
    _receiptPath = e?.receiptPath;

    if (e != null) {
      _amountCtrl.text = e.amount.toStringAsFixed(2);
      _titleCtrl.text = e.title;
      _notesCtrl.text = e.notes ?? '';
    } else {
      _amountCtrl.text = '0.00';
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _parsedAmount => double.tryParse(_amountCtrl.text.trim()) ?? 0.0;

  void _stepAmount(double delta) {
    HapticFeedback.selectionClick();
    final updated = (_parsedAmount + delta).clamp(0.0, 9999999.0);
    setState(() {
      _amountCtrl.text = updated.toStringAsFixed(2);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.mint,
              onPrimary: AppColors.textOnMint,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _pickReceipt(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 82);
    if (picked == null) return;
    final savedPath =
        await ReceiptStorageService.instance.saveReceiptImage(picked.path);
    if (!mounted) return;
    setState(() => _receiptPath = savedPath);
  }

  void _showReceiptSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading:
                      const Icon(Icons.camera_alt_rounded, color: AppColors.mint),
                  title: Text(context.tr('camera')),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickReceipt(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_rounded,
                    color: AppColors.violet,
                  ),
                  title: Text(context.tr('gallery')),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickReceipt(ImageSource.gallery);
                  },
                ),
                if (_receiptPath != null)
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.coral,
                    ),
                    title: Text(
                      context.tr('remove_receipt'),
                      style: const TextStyle(color: AppColors.coral),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() => _receiptPath = null);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddCustomCategorySheet() {
    final nameCtrl = TextEditingController();
    IconData selectedIcon = AppConstants.customCategoryIcons.first;
    Color selectedColor = AppConstants.customCategoryColors.first;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  MediaQuery.of(ctx).viewInsets.bottom + 20,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.tr('add_custom_category'),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        context.tr('category_name'),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: nameCtrl,
                        autofocus: true,
                        style: const TextStyle(color: AppColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: context.tr('category_name_hint'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.tr('choose_color'),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: AppConstants.customCategoryColors.map((col) {
                          final active =
                              col.toARGB32() == selectedColor.toARGB32();
                          return GestureDetector(
                            onTap: () =>
                                setSheetState(() => selectedColor = col),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: col,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: active
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: active
                                  ? const Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: Colors.black,
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.tr('choose_icon'),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: AppConstants.customCategoryIcons.map((ico) {
                          final active = ico == selectedIcon;
                          return GestureDetector(
                            onTap: () =>
                                setSheetState(() => selectedIcon = ico),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: active
                                    ? selectedColor.withValues(alpha: 0.2)
                                    : AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      active ? selectedColor : AppColors.border,
                                ),
                              ),
                              child: Icon(
                                ico,
                                size: 20,
                                color: active
                                    ? selectedColor
                                    : AppColors.textSecondary,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),
                      MintButton(
                        label: context.tr('save'),
                        icon: Icons.check_rounded,
                        height: 48,
                        onPressed: () async {
                          final name = nameCtrl.text.trim();
                          if (name.isEmpty) return;
                          final ctrl = context.read<VaultController>();
                          await ctrl.addCustomCategory(
                            ExpenseCategoryItem(
                              name: name,
                              icon: selectedIcon,
                              color: selectedColor,
                              isCustom: true,
                            ),
                          );
                          if (!mounted) return;
                          setState(() => _category = name);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteCustomCategory(ExpenseCategoryItem cat) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
        title: Text(context.tr('delete_category')),
        content: Text(
          cat.name,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              context.tr('delete'),
              style: const TextStyle(color: AppColors.coral),
            ),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await context.read<VaultController>().deleteCustomCategory(cat.name);
      if (_category == cat.name) {
        setState(() => _category = AppConstants.categories.first.name);
      }
    }
  }

  Future<void> _save() async {
    final amount = _parsedAmount;
    final title = _titleCtrl.text.trim();

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('enter_valid_amount'))),
      );
      return;
    }
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('enter_title'))),
      );
      return;
    }

    setState(() => _saving = true);
    HapticFeedback.mediumImpact();

    final ctrl = context.read<VaultController>();
    final savedExpense = await ctrl.saveExpense(
      existingId: widget.existingExpense?.id,
      title: title,
      amount: amount,
      category: _category,
      paymentMethod: _paymentMethod,
      date: _date,
      notes: _notesCtrl.text,
      receiptPath: _receiptPath,
      linkedWarrantyId: widget.existingExpense?.linkedWarrantyId,
    );

    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('expense_saved'))),
    );

    if (_alsoAddWarranty && !_isEditing) {
      await Navigator.of(context).push(
        VaultPageRoute(
          page: AddWarrantyScreen(
            prefillName: savedExpense.title,
            prefillPrice: savedExpense.amount,
            prefillCurrency: ctrl.settings.baseCurrencyCode,
            prefillDate: savedExpense.date,
            prefillReceiptPath: savedExpense.receiptPath,
            linkedExpenseId: savedExpense.id,
          ),
        ),
      );
    }

    if (!mounted) return;

    if (_isEditing) {
      Navigator.of(context).pop(true);
    } else {
      _amountCtrl.text = '0.00';
      _titleCtrl.clear();
      _notesCtrl.clear();
      setState(() {
        _receiptPath = null;
        _alsoAddWarranty = false;
        _date = DateTime.now();
      });
      widget.onSavedSuccess?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<VaultController>();
    final curInfo = CurrencyData.byCode(ctrl.settings.baseCurrencyCode);
    final allCats = ctrl.allCategories;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Row(
                children: [
                  if (_isEditing) ...[
                    ScaleTap(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      _isEditing
                          ? context.tr('edit_expense')
                          : context.tr('add_expense'),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  ScaleTap(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: AppColors.mint,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            AppFormatters.dayMonth(_date),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Form Body
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
                children: [
                  // Amount Card
                  AnimatedEntrance(
                    index: 0,
                    child: VaultCard(
                      padding: const EdgeInsets.all(18),
                      borderRadius: 20,
                      child: Column(
                        children: [
                          Text(
                            context.tr('amount'),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              children: [
                                _stepperButton(
                                  Icons.remove_rounded,
                                  () => _stepAmount(-5),
                                ),
                                Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        curInfo.symbol,
                                        style: const TextStyle(
                                          color: AppColors.mint,
                                          fontSize: 28,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      IntrinsicWidth(
                                        child: TextField(
                                          controller: _amountCtrl,
                                          keyboardType: const TextInputType
                                              .numberWithOptions(decimal: true),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 32,
                                            fontWeight: FontWeight.w800,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            enabledBorder: InputBorder.none,
                                            focusedBorder: InputBorder.none,
                                            filled: false,
                                            contentPadding: EdgeInsets.zero,
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _stepperButton(
                                  Icons.add_rounded,
                                  () => _stepAmount(5),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [5, 10, 50, 100].map((v) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: ScaleTap(
                                  onTap: () => _stepAmount(v.toDouble()),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceElevated,
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: AppColors.border),
                                    ),
                                    child: Text(
                                      '+$v',
                                      style: const TextStyle(
                                        color: AppColors.mint,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Category Selector + Custom Category Creator
                  AnimatedEntrance(
                    index: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel(context.tr('category')),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            ...allCats.map((cat) {
                              final active = _category == cat.name;
                              return ScaleTap(
                                onTap: () =>
                                    setState(() => _category = cat.name),
                                onLongPress: cat.isCustom
                                    ? () => _confirmDeleteCustomCategory(cat)
                                    : null,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? AppColors.mint
                                        : AppColors.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: active
                                          ? AppColors.mint
                                          : AppColors.border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        cat.icon,
                                        size: 16,
                                        color: active
                                            ? AppColors.textOnMint
                                            : cat.color,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        context.l10n.categoryLabel(cat.name),
                                        style: TextStyle(
                                          color: active
                                              ? AppColors.textOnMint
                                              : AppColors.textPrimary,
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            // + Custom Category button
                            ScaleTap(
                              onTap: _showAddCustomCategorySheet,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.mintSoft,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.mint.withValues(alpha: 0.55),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.add_rounded,
                                      size: 16,
                                      color: AppColors.mint,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      context.tr('custom_category'),
                                      style: const TextStyle(
                                        color: AppColors.mint,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Title & Payment Method
                  AnimatedEntrance(
                    index: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel(context.tr('title_merchant')),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _titleCtrl,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: context.tr('title_hint'),
                            prefixIcon: const Icon(
                              Icons.storefront_rounded,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _sectionLabel(context.tr('payment_method')),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.paymentMethods.map((method) {
                            final active = _paymentMethod == method;
                            return ScaleTap(
                              onTap: () =>
                                  setState(() => _paymentMethod = method),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.mintSoft
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.mint
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  context.l10n.paymentLabel(method),
                                  style: TextStyle(
                                    color: active
                                        ? AppColors.mint
                                        : AppColors.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Notes, Receipt & Optional Warranty
                  AnimatedEntrance(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel(
                          '${context.tr('notes')} (${context.tr('optional')})',
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _notesCtrl,
                          maxLines: 2,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: context.tr('notes_hint'),
                          ),
                        ),
                        const SizedBox(height: 14),
                        ScaleTap(
                          onTap: _showReceiptSourceSheet,
                          child: VaultCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            borderColor: _receiptPath != null
                                ? AppColors.mint.withValues(alpha: 0.6)
                                : AppColors.border,
                            child: Row(
                              children: [
                                if (_receiptPath != null &&
                                    File(_receiptPath!).existsSync())
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      File(_receiptPath!),
                                      width: 42,
                                      height: 42,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                else
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: AppColors.mintSoft,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.receipt_long_rounded,
                                      color: AppColors.mint,
                                      size: 20,
                                    ),
                                  ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _receiptPath != null
                                        ? context.tr('receipt_attached')
                                        : context.tr('attach_receipt'),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Icon(
                                  _receiptPath != null
                                      ? Icons.check_circle_rounded
                                      : Icons.add_a_photo_outlined,
                                  color: AppColors.mint,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!_isEditing) ...[
                          const SizedBox(height: 10),
                          VaultCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            borderColor: _alsoAddWarranty
                                ? AppColors.violet.withValues(alpha: 0.6)
                                : AppColors.border,
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.violetSoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.verified_user_rounded,
                                    color: AppColors.violet,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    context.tr('also_add_warranty'),
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Switch(
                                  value: _alsoAddWarranty,
                                  onChanged: (v) =>
                                      setState(() => _alsoAddWarranty = v),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  MintButton(
                    label: context.tr('save_expense'),
                    icon: Icons.check_rounded,
                    isLoading: _saving,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback onTap) {
    return ScaleTap(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 22),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}