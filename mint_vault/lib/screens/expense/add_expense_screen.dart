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

  late String _currencyCode;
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
    final ctrl = context.read<VaultController>();

    _currencyCode = e?.currencyCode ?? ctrl.settings.baseCurrencyCode;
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
                  leading: const Icon(Icons.camera_alt_rounded, color: AppColors.mint),
                  title: Text(context.tr('camera')),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickReceipt(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded, color: AppColors.violet),
                  title: Text(context.tr('gallery')),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickReceipt(ImageSource.gallery);
                  },
                ),
                if (_receiptPath != null)
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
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

  void _showAllCurrenciesSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: CurrencyData.supported.map((cur) {
                final active = cur.code == _currencyCode;
                return ScaleTap(
                  onTap: () {
                    setState(() => _currencyCode = cur.code);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.mintSoft
                          : AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active ? AppColors.mint : AppColors.border,
                      ),
                    ),
                    child: Text(
                      '${cur.symbol} ${cur.code}',
                      style: TextStyle(
                        color: active ? AppColors.mint : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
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
      currencyCode: _currencyCode,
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
            prefillCurrency: savedExpense.currencyCode,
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
      // Reset fields for quick next entry and jump back to Overview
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
    final curInfo = CurrencyData.byCode(_currencyCode);
    const quickCurrencies = ['USD', 'INR', 'EUR', 'GBP'];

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
                  // Big Amount Stepper Card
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
                                padding: const EdgeInsets.symmetric(horizontal: 4),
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
                                      border: Border.all(color: AppColors.border),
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

                  const SizedBox(height: 16),

                  // Currency Pills
                  AnimatedEntrance(
                    index: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel(context.tr('currency')),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ...quickCurrencies.map((code) {
                              final info = CurrencyData.byCode(code);
                              final active = _currencyCode == code;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ScaleTap(
                                    onTap: () =>
                                        setState(() => _currencyCode = code),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? AppColors.mintSoft
                                            : AppColors.surface,
                                        borderRadius: BorderRadius.circular(13),
                                        border: Border.all(
                                          color: active
                                              ? AppColors.mint
                                              : AppColors.border,
                                          width: active ? 1.4 : 1,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            info.symbol,
                                            style: TextStyle(
                                              color: active
                                                  ? AppColors.mint
                                                  : AppColors.textPrimary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            info.code,
                                            style: TextStyle(
                                              color: active
                                                  ? AppColors.mint
                                                  : AppColors.textSecondary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            ScaleTap(
                              onTap: _showAllCurrenciesSheet,
                              child: Container(
                                width: 46,
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                decoration: BoxDecoration(
                                  color: !quickCurrencies.contains(_currencyCode)
                                      ? AppColors.mintSoft
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color:
                                        !quickCurrencies.contains(_currencyCode)
                                            ? AppColors.mint
                                            : AppColors.border,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    !quickCurrencies.contains(_currencyCode)
                                        ? _currencyCode
                                        : '•••',
                                    style: const TextStyle(
                                      color: AppColors.mint,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Category Selector
                  AnimatedEntrance(
                    index: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionLabel(context.tr('category')),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.categories.map((cat) {
                            final active = _category == cat.name;
                            return ScaleTap(
                              onTap: () => setState(() => _category = cat.name),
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
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Title & Payment Method
                  AnimatedEntrance(
                    index: 3,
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

                  // Notes + Receipt + Optional Warranty Link
                  AnimatedEntrance(
                    index: 4,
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