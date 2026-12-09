import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Compteur de quantité avec boutons et gestes (GestureDetector) :
/// - balayage vers le haut : +1 ; balayage vers le bas : -1 ;
/// - double appui sur le chiffre : saisir la quantité exacte.
///
/// Widget avec état : il retient le sens du dernier changement pour animer
/// le chiffre (il monte quand on ajoute, il descend quand on retire).
class QuantityStepper extends StatefulWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.unit,
    required this.onChanged,
    required this.onExactValueRequested,
  });

  final int value;
  final String unit;
  final ValueChanged<int> onChanged;
  final VoidCallback onExactValueRequested;

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  int _lastDelta = 1;

  void _change(int delta) {
    final next = widget.value + delta;
    if (next < 0) {
      HapticFeedback.heavyImpact(); // on ne descend pas sous zéro
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _lastDelta = delta);
    widget.onChanged(next);
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 100) return; // geste trop lent : ignoré
    // Vitesse négative = le doigt monte = on ajoute.
    _change(velocity < 0 ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          tooltip: 'Retirer 1',
          iconSize: 28,
          onPressed: widget.value > 0 ? () => _change(-1) : null,
          icon: const Icon(Icons.remove),
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onVerticalDragEnd: _onVerticalDragEnd,
          onDoubleTap: widget.onExactValueRequested,
          child: Container(
            width: 140,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(Icons.keyboard_arrow_up, size: 20, color: scheme.onSurfaceVariant),
                ClipRect(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    transitionBuilder: (child, animation) {
                      final begin = Offset(0, _lastDelta > 0 ? 0.6 : -0.6);
                      return SlideTransition(
                        position: Tween(begin: begin, end: Offset.zero).animate(animation),
                        child: FadeTransition(opacity: animation, child: child),
                      );
                    },
                    child: Text(
                      '${widget.value}',
                      key: ValueKey(widget.value),
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                ),
                Text(widget.unit, style: theme.textTheme.labelMedium),
                Icon(Icons.keyboard_arrow_down, size: 20, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        IconButton.filled(
          tooltip: 'Ajouter 1',
          iconSize: 28,
          onPressed: () => _change(1),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

/// Boîte de dialogue pour saisir une quantité exacte (inventaire).
///
/// C'est un StatefulWidget pour que le TextEditingController soit libéré
/// dans dispose(), après la fermeture complète de la boîte de dialogue.
class ExactQuantityDialog extends StatefulWidget {
  const ExactQuantityDialog({super.key, required this.initialValue, required this.unit});

  final int initialValue;
  final String unit;

  @override
  State<ExactQuantityDialog> createState() => _ExactQuantityDialogState();
}

class _ExactQuantityDialogState extends State<ExactQuantityDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: '${widget.initialValue}');
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_controller.text);
    if (value == null) {
      setState(() => _error = 'Entrez un nombre entier');
      return;
    }
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Quantité comptée'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Quantité réelle en rayon',
          suffixText: widget.unit,
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        FilledButton(onPressed: _submit, child: const Text('Valider')),
      ],
    );
  }
}
