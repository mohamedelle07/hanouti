import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../models/stock_movement.dart';
import '../services/stock_repository.dart';

/// Formulaire en bas d'écran (bottom sheet) pour une entrée ou une sortie.
///
/// Il renvoie le StockMovement créé avec Navigator.pop(context, movement) ;
/// l'écran appelant le récupère avec `await showModalBottomSheet(...)`.
class MovementSheet extends StatefulWidget {
  const MovementSheet({
    super.key,
    required this.product,
    this.initialType = MovementType.entree,
  });

  final Product product;
  final MovementType initialType;

  @override
  State<MovementSheet> createState() => _MovementSheetState();
}

class _MovementSheetState extends State<MovementSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController(text: '1');
  final _noteController = TextEditingController();
  late MovementType _type = widget.initialType;

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _validateQuantity(String? value) {
    final quantity = int.tryParse(value ?? '');
    if (quantity == null || quantity <= 0) {
      return 'Entrez une quantité supérieure à 0';
    }
    if (_type == MovementType.sortie && quantity > widget.product.quantity) {
      return 'Stock insuffisant : ${widget.product.quantity} ${widget.product.unit.symbol} disponibles';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final note = _noteController.text.trim();
    final movement = StockMovement(
      id: StockRepository.instance.nextId('m'),
      productId: widget.product.id,
      type: _type,
      quantity: int.parse(_quantityController.text),
      date: DateTime.now(),
      note: note.isNotEmpty ? note : (_type == MovementType.entree ? 'Livraison' : 'Vente'),
    );
    Navigator.pop(context, movement);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;

    return Padding(
      // Remonte le formulaire au-dessus du clavier.
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Mouvement de stock', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${product.name} · stock actuel : ${product.quantity} ${product.unit.symbol}',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              RadioGroup<MovementType>(
                groupValue: _type,
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _type = value);
                  _formKey.currentState?.validate();
                },
                child: Row(
                  children: [
                    Expanded(
                      child: RadioListTile<MovementType>(
                        value: MovementType.entree,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Entrée'),
                        subtitle: const Text('Livraison'),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<MovementType>(
                        value: MovementType.sortie,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Sortie'),
                        subtitle: const Text('Vente, perte'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Quantité',
                  suffixText: product.unit.symbol,
                  prefixIcon: Icon(_type == MovementType.entree ? Icons.add_box_outlined : Icons.indeterminate_check_box_outlined),
                ),
                validator: _validateQuantity,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (facultatif)',
                  hintText: 'ex. Bon de livraison n° 152',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: const Text('Enregistrer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
