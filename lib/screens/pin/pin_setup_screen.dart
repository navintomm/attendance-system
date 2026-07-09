import 'package:flutter/material.dart';
import '../../database/database_helper.dart';

class PinSetupScreen extends StatefulWidget {
  final VoidCallback onPinSet;
  const PinSetupScreen({super.key, required this.onPinSet});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String _pin = '';
  String _confirmPin = '';
  bool _confirming = false;
  String _error = '';

  void _onDigit(String d) {
    setState(() {
      _error = '';
      if (!_confirming) {
        if (_pin.length < 4) _pin += d;
        if (_pin.length == 4) {
          Future.delayed(const Duration(milliseconds: 200), () {
            setState(() => _confirming = true);
          });
        }
      } else {
        if (_confirmPin.length < 4) _confirmPin += d;
        if (_confirmPin.length == 4) {
          _validatePin();
        }
      }
    });
  }

  void _onBackspace() {
    setState(() {
      _error = '';
      if (!_confirming) {
        if (_pin.isNotEmpty) _pin = _pin.substring(0, _pin.length - 1);
      } else {
        if (_confirmPin.isNotEmpty) {
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
        }
      }
    });
  }

  Future<void> _validatePin() async {
    if (_pin == _confirmPin) {
      await DatabaseHelper.instance.savePin(_pin);
      widget.onPinSet();
    } else {
      setState(() {
        _error = 'PINs do not match. Try again.';
        _confirmPin = '';
        _pin = '';
        _confirming = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(Icons.lock_outline_rounded,
                    size: 36, color: colorScheme.primary),
              ),
              const SizedBox(height: 24),
              Text(
                _confirming ? 'Confirm PIN' : 'Create PIN',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                _confirming
                    ? 'Enter your PIN again to confirm'
                    : 'Set a 4-digit PIN to secure the app',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: colorScheme.outline),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              _PinDots(
                  length: _confirming ? _confirmPin.length : _pin.length),
              if (_error.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(_error,
                    style: TextStyle(color: colorScheme.error, fontSize: 14)),
              ],
              const SizedBox(height: 48),
              _Numpad(onDigit: _onDigit, onBackspace: _onBackspace),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinDots extends StatelessWidget {
  final int length;
  const _PinDots({required this.length});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i < length ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
          ),
        );
      }),
    );
  }
}

class _Numpad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onBackspace;
  const _Numpad({required this.onDigit, required this.onBackspace});

  @override
  Widget build(BuildContext context) {
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.6,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemCount: keys.length,
      itemBuilder: (context, i) {
        final key = keys[i];
        if (key.isEmpty) return const SizedBox();
        return _NumpadKey(
          label: key,
          onTap: key == '⌫' ? onBackspace : () => onDigit(key),
        );
      },
    );
  }
}

class _NumpadKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _NumpadKey({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
