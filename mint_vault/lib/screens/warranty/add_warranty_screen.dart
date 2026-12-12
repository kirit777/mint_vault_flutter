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
import '../../data/models/warranty_model.dart';
import '../../data/services/receipt_storage_service.dart';
import '../../state/vault_controller.dart';
import '../../widgets/animated_entrance.dart';
import '../../widgets/mint_button.dart';
import '../../widgets/scale_tap.dart';
import '../../widgets/vault_card.dart';

class AddWarrantyScreen extends StatefulWidget {
  final WarrantyModel? existingWarranty;
  final String? prefillName;
  final double? prefillPrice;
  final String? prefillCurrency;
  final DateTime? prefillDate;
  final String? prefillReceiptPath;
  final String? linkedExpenseId;

  const AddWarrantyScreen({
    super.key,
    this.existingWarranty,
    this.prefillName,
    this.prefillPrice,
    this.prefillCurrency,
    this.prefillDate,
    this.prefillReceiptPath,
    this.linkedExpenseId,
  });

  @override
  State<AddWarrantyScreen> createState() => _AddWarrantyScreenState();
}

class _AddWarrantyScreenState extends State<AddWarrantyScreen> {
  final TextEditingController _productCtrl = TextEditingController();
  final TextEditingController _brandCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  final TextEditingController _serialCtrl = TextEditingController();
  final TextEditingController _notesCtrl = TextEditingController();

  late String _currencyCode;
  late String _coverageType;
  late int _durationMonths;
  late DateTime _purchaseDate;
  late DateTime _expiryDate;
  late Set<int> _reminderDays;
  String? _receiptPath;
  bool _saving = false;

  bool get _isEditing => widget.existingWarranty != null;

  @override
  void initState() {
    super.initState();
    final ctrl = context.read<VaultController>();
    final w = widget.existingWarranty;

    _productCtrl.text = w?.productName ?? widget.prefillName ?? '';
    _brandCtrl.text = w?.brandOrStore ?? '';
    final initialPrice = w?.purchasePrice ?? widget.prefillPrice;
    if (initialPrice != null && initialPrice > 0) {
      _priceCtrl.text = initialPrice.toStringAsFixed(2);
    }
    _serialCtrl.text = w?.serialNumber ?? '';
    _notesCtrl.text = w?.notes ?? '';

    _currencyCode = w?.currencyCode ??
        widget.prefillCurrency ??
        ctrl.settings.baseCurrencyCode;
    _coverageType = w?.coverageType ?? AppConstants.coverageTypes.first;
    _durationMonths = w?.durationMonths ?? 12;
    _purchaseDate = w?.purchaseDate ?? widget.prefillDate ?? DateTime.now();
    _expiryDate = w?.expiryDate ?? _addMonths(_purchaseDate, _durationMonths);
    _reminderDays = Set<int>.from(
      w?.reminderDays ?? ctrl.settings.defaultReminderDays,
    );
    _receiptPath = w?.receiptPath ?? widget.prefillReceiptPath;
  }

  @override
  void dispose() {
    _productCtrl.dispose();
    _brandCtrl.dispose();
    _priceCtrl.dispose();
    _serialCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  DateTime _addMonths(DateTime base, int months) {
    return DateTime(base.year, base.month + months, base.day);
  }

  Future<void> _pickDate({required bool isPurchase}) async {
    final initial = isPurchase ? _purchaseDate : _expiryDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2010),
      lastDate: DateTime(2040),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.violet,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    setState(() {
      if (isPurchase) {
        _purchaseDate = picked;
        _expiryDate = _addMonths(picked, _durationMonths);
      } else {
        _expiryDate = picked;
      }
    });
  }

  Future<void> _pickReceipt(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 84);
    if (picked == null) return;
    final saved =
        await ReceiptStorageService.instance.saveReceiptImage(picked.path);
    if (!mounted) return;
    setState(() => _receiptPath = saved);
  }

  void _showReceiptOptions() {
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

  Future<void> _save() async {
    final name = _productCtrl.text.trim();
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0.0;
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('enter_title'))),
      );
      return;
    }

    setState(() => _saving = true);
    HapticFeedback.mediumImpact();

    final ctrl = context.read<VaultController>();
    final savedWarranty = await ctrl.saveWarranty(
      existingId: widget.existingWarranty?.id,
      productName: name,
      brandOrStore: _brandCtrl.text.trim(),
      purchasePrice: price,
      currencyCode: _currencyCode,
      coverageType: _coverageType,
      durationMonths: _durationMonths,
      purchaseDate: _purchaseDate,
      expiryDate: _expiryDate,
      serialNumber: _serialCtrl.text,
      notes: _notesCtrl.text,
      receiptPath: _receiptPath,
      linkedExpenseId:
          widget.existingWarranty?.linkedExpenseId ?? widget.linkedExpenseId,
      reminderDays: _reminderDays.toList()..sort((a, b) => b.compareTo(a)),
    );

    // Link back to the originating expense if created from AddExpenseScreen
    if (widget.linkedExpenseId != null) {
      final matching = ctrl.expenses
          .where((e) => e.id == widget.linkedExpenseId)
          .toList();
      if (matching.isNotEmpty) {
        final exp = matching.first;
        await ctrl.saveExpense(
          existingId: exp.id,
          title: exp.title,
          amount: exp.amount,
          currencyCode: exp.currencyCode,
          category: exp.category,
          paymentMethod: exp.paymentMethod,
          date: exp.date,
          notes: exp.notes,
          receiptPath: exp.receiptPath,
          linkedWarrantyId: savedWarranty.id,
        );
      }
    }

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.tr('warranty_saved'))),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _isEditing
              ? context.tr('edit_warranty')
              : context.tr('add_warranty'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.violetSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.violet.withValues(alpha: 0.45),
                  ),
                ),
                child: const Text(
                  'VAULT',
                  style: TextStyle(
                    color: AppColors.violetBright,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          AnimatedEntrance(
            index: 0,
            child: VaultCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(context.tr('product_name')),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _productCtrl,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: context.tr('product_hint'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(context.tr('brand_store')),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _brandCtrl,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: context.tr('brand_hint'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(context.tr('purchase_price')),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _priceCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                prefixText:
                                    '${CurrencyData.byCode(_currencyCode).symbol} ',
                                prefixStyle: const TextStyle(
                                  color: AppColors.mint,
                                  fontWeight: FontWeight.w700,
                                ),
                                hintText: '0.00',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Coverage & Duration Card
          AnimatedEntrance(
            index: 1,
            child: VaultCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(context.tr('coverage_type')),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.coverageTypes.map((type) {
                      final active = _coverageType == type;
                      return ScaleTap(
                        onTap: () => setState(() => _coverageType = type),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.violet
                                : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  active ? AppColors.violet : AppColors.border,
                            ),
                          ),
                          child: Text(
                            context.l10n.coverageLabel(type),
                            style: TextStyle(
                              color:
                                  active ? Colors.white : AppColors.textSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  _label(context.tr('duration')),
                  const SizedBox(height: 8),
                  Row(
                    children: AppConstants.durationPresetsMonths.map((months) {
                      final active = _durationMonths == months;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ScaleTap(
                            onTap: () {
                              setState(() {
                                _durationMonths = months;
                                _expiryDate = _addMonths(_purchaseDate, months);
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.violetSoft
                                    : AppColors.surfaceElevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: active
                                      ? AppColors.violet
                                      : AppColors.border,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  context.tr(
                                    'months_short',
                                    params: {'n': '$months'},
                                  ),
                                  style: TextStyle(
                                    color: active
                                        ? AppColors.violetBright
                                        : AppColors.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _dateTile(
                          label: context.tr('purchase_date'),
                          date: _purchaseDate,
                          onTap: () => _pickDate(isPurchase: true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _dateTile(
                          label: context.tr('expiry_date'),
                          date: _expiryDate,
                          accent: AppColors.violetBright,
                          onTap: () => _pickDate(isPurchase: false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Serial, Reminders & Receipt
          AnimatedEntrance(
            index: 2,
            child: VaultCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label(
                    '${context.tr('serial_number')} (${context.tr('optional')})',
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _serialCtrl,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      hintText: 'SN-XXXX-XXXX',
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label(context.tr('reminder_alerts')),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.reminderDayOptions.map((days) {
                      final active = _reminderDays.contains(days);
                      return ScaleTap(
                        onTap: () {
                          setState(() {
                            if (active) {
                              _reminderDays.remove(days);
                            } else {
                              _reminderDays.add(days);
                            }
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.violetSoft
                                : AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color:
                                  active ? AppColors.violet : AppColors.border,
                            ),
                          ),
                          child: Text(
                            context.tr('days_before', params: {'n': '$days'}),
                            style: TextStyle(
                              color: active
                                  ? AppColors.violetBright
                                  : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  ScaleTap(
                    onTap: _showReceiptOptions,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceInput,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _receiptPath != null
                              ? AppColors.mint
                              : AppColors.border,
                        ),
                      ),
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
                            const Icon(
                              Icons.receipt_long_rounded,
                              color: AppColors.mint,
                              size: 24,
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _receiptPath != null
                                  ? context.tr('receipt_attached')
                                  : context.tr('attach_receipt'),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.add_a_photo_outlined,
                            color: AppColors.mint,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          MintButton(
            label: context.tr('save_warranty'),
            icon: Icons.verified_user_rounded,
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }

  Widget _dateTile({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
    Color accent = AppColors.mint,
  }) {
    return ScaleTap(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceInput,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 14, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppFormatters.shortDate(date),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}