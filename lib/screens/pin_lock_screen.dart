import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/khata_store.dart';
import '../theme/app_theme.dart';

class PinLockScreen extends StatefulWidget {
  final KhataStore store;

  const PinLockScreen({super.key, required this.store});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _pin = '';
  String _error = '';

  void _pressDigit(String digit) {
    if (_pin.length >= 4) return;
    setState(() {
      _error = '';
      _pin += digit;
    });
    if (_pin.length == 4) {
      if (widget.store.verifyPin(_pin)) {
        widget.store.unlock();
      } else {
        setState(() {
          _error = 'Incorrect PIN';
          _pin = '';
        });
      }
    }
  }

  Future<void> _tryBiometric() async {
    final auth = LocalAuthentication();
    try {
      final supported =
          await auth.canCheckBiometrics || await auth.isDeviceSupported();
      if (!supported) return;
      final ok = await auth.authenticate(
        localizedReason: 'Unlock ${widget.store.t('appName')}',
      );
      if (ok && mounted) widget.store.unlock();
    } on LocalAuthException catch (_) {
      if (mounted) setState(() => _error = 'Biometric auth cancelled');
    } catch (_) {
      if (mounted) setState(() => _error = 'Biometric unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lock_rounded,
                    size: 46,
                    color: AppTheme.incomeGreen,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.store.t('pinLock'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      4,
                      (i) => Container(
                        width: 16,
                        height: 16,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _pin.length
                              ? AppTheme.incomeGreen
                              : Colors.grey.withValues(alpha: 0.3),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 18,
                    child: Text(
                      _error,
                      style: const TextStyle(
                        color: AppTheme.expenseRed,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.4,
                    children: [
                      ...['1', '2', '3', '4', '5', '6', '7', '8', '9'].map(
                        (d) => FilledButton.tonal(
                          onPressed: () => _pressDigit(d),
                          child: Text(
                            d,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      if (widget.store.settings.biometricEnabled)
                        IconButton.filledTonal(
                          onPressed: _tryBiometric,
                          icon: const Icon(Icons.fingerprint_rounded),
                        )
                      else
                        const SizedBox.shrink(),
                      FilledButton.tonal(
                        onPressed: () => _pressDigit('0'),
                        child: const Text(
                          '0',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton.filledTonal(
                        onPressed: () {
                          if (_pin.isNotEmpty) {
                            setState(
                              () => _pin = _pin.substring(0, _pin.length - 1),
                            );
                          }
                        },
                        icon: const Icon(Icons.backspace_outlined),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
