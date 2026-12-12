import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/page_transitions.dart';
import '../../state/vault_controller.dart';
import '../../widgets/app_logo_badge.dart';
import '../../widgets/scale_tap.dart';
import '../shell/main_shell.dart';

enum PinLockMode { unlock, setup }

class PinLockScreen extends StatefulWidget {
  final PinLockMode mode;

  const PinLockScreen({super.key, required this.mode});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen>
    with SingleTickerProviderStateMixin {
  String _entered = '';
  String? _firstPin;
  String? _errorMsg;
  late final AnimationController _shakeCtrl;

  @override
  void initState() {
    super.initState();
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    super.dispose();
  }

  void _triggerError(String message) {
    HapticFeedback.heavyImpact();
    setState(() {
      _errorMsg = message;
      _entered = '';
    });
    _shakeCtrl.forward(from: 0);
  }

  Future<void> _onDigitTap(String digit) async {
    if (_entered.length >= 4) return;
    HapticFeedback.lightImpact();
    setState(() {
      _errorMsg = null;
      _entered += digit;
    });

    if (_entered.length == 4) {
      await Future.delayed(const Duration(milliseconds: 140));
      if (!mounted) return;
      final ctrl = context.read<VaultController>();

      if (widget.mode == PinLockMode.unlock) {
        if (ctrl.verifyPin(_entered)) {
          Navigator.of(context).pushReplacement(
            VaultPageRoute(page: const MainShell()),
          );
        } else {
          _triggerError(context.tr('wrong_pin'));
        }
      } else {
        if (_firstPin == null) {
          setState(() {
            _firstPin = _entered;
            _entered = '';
          });
        } else if (_firstPin == _entered) {
          await ctrl.setAppLock(enabled: true, pin: _entered);
          if (!mounted) return;
          Navigator.of(context).pop(true);
        } else {
          _firstPin = null;
          _triggerError(context.tr('pin_mismatch'));
        }
      }
    }
  }

  void _onBackspace() {
    if (_entered.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _entered = _entered.substring(0, _entered.length - 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.mode == PinLockMode.unlock
        ? context.tr('lock_title')
        : (_firstPin == null
            ? context.tr('set_pin_title')
            : context.tr('confirm_pin_title'));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: widget.mode == PinLockMode.setup
          ? AppBar(
              backgroundColor: AppColors.background,
              leading: IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(false),
              ),
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            children: [
              const Spacer(),
              const AppLogoBadge(size: 62, borderRadius: 18, showGlow: true),
              const SizedBox(height: 22),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('lock_subtitle'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 30),
              AnimatedBuilder(
                animation: _shakeCtrl,
                builder: (context, child) {
                  final dx = (_shakeCtrl.value < 1 && _shakeCtrl.value > 0)
                      ? 12 *
                          ((_shakeCtrl.value * 4).floor().isEven ? 1 : -1) *
                          (1 - _shakeCtrl.value)
                      : 0.0;
                  return Transform.translate(offset: Offset(dx, 0), child: child);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(4, (idx) {
                    final filled = idx < _entered.length;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      width: filled ? 18 : 16,
                      height: filled ? 18 : 16,
                      decoration: BoxDecoration(
                        color: filled ? AppColors.mint : AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _errorMsg != null
                              ? AppColors.coral
                              : (filled ? AppColors.mint : AppColors.border),
                          width: 1.5,
                        ),
                        boxShadow: filled
                            ? [
                                BoxShadow(
                                  color: AppColors.mint.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                ),
                              ]
                            : null,
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 20,
                child: _errorMsg != null
                    ? Text(
                        _errorMsg!,
                        style: const TextStyle(
                          color: AppColors.coral,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
              ),
              const Spacer(),
              // Keypad
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    _keypadRow(['1', '2', '3']),
                    const SizedBox(height: 14),
                    _keypadRow(['4', '5', '6']),
                    const SizedBox(height: 14),
                    _keypadRow(['7', '8', '9']),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        const SizedBox(width: 74, height: 64),
                        _digitButton('0'),
                        ScaleTap(
                          onTap: _onBackspace,
                          child: Container(
                            width: 74,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.backspace_outlined,
                              color: AppColors.textPrimary,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _keypadRow(List<String> digits) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: digits.map(_digitButton).toList(),
    );
  }

  Widget _digitButton(String digit) {
    return ScaleTap(
      onTap: () => _onDigitTap(digit),
      child: Container(
        width: 74,
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: Text(
            digit,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}