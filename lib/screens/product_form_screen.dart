import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/sample_data.dart';
import '../models/product.dart';
import '../models/supplier.dart';
import '../services/stock_repository.dart';
import '../utils/category_style.dart';
import '../utils/feedback.dart';
import '../utils/formatters.dart';

/// Formulaire d'ajout ou de modification d'un produit.
///
/// - Ajout : `product` est null.
/// - Modification : `product` contient le produit à modifier.
/// À l'enregistrement, le produit est renvoyé à l'écran précédent avec
/// `Navigator.pop(context, produit)` (passage de données B -> A).
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product, required this.suppliers});

  final Product? product;
  final List<Supplier> suppliers;

  bool get isEditing => product != null;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _purchaseController;
  late final TextEditingController _saleController;
  late final TextEditingController _quantityController;
  late final TextEditingController _minController;

  late ProductCategory _category;
  late ProductUnit _unit;
  late String _supplierId;
  late String _imagePath;
  late bool _alertEnabled;
  late bool _isFavorite;

  /// Vrai si l'utilisateur a choisi une image lui-même.
  late bool _imageChosen;

  /// Vrai dès qu'un champ a été modifié (pour confirmer avant de quitter).
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _purchaseController = TextEditingController(text: p == null ? '' : p.purchasePrice.toStringAsFixed(3));
    _saleController = TextEditingController(text: p == null ? '' : p.salePrice.toStringAsFixed(3));
    _quantityController = TextEditingController(text: p == null ? '' : '${p.quantity}');
    _minController = TextEditingController(text: '${p?.minQuantity ?? 5}');
    _category = p?.category ?? ProductCategory.alimentation;
    _unit = p?.unit ?? ProductUnit.piece;
    _supplierId = p?.supplierId ?? widget.suppliers.first.id;
    _imagePath = p?.imagePath ?? SampleData.genericImageFor(_category);
    _imageChosen = p != null;
    _alertEnabled = p?.alertEnabled ?? true;
    _isFavorite = p?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _purchaseController.dispose();
    _saleController.dispose();
    _quantityController.dispose();
    _minController.dispose();
    super.dispose();
  }

  /// Accepte « 2,5 » comme « 2.5 » (clavier français).
  double? _parsePrice(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  // --- Validation ------------------------------------------------------------

  String? _validateName(String? value) {
    if (value == null || value.trim().length < 2) {
      return 'Le nom doit contenir au moins 2 caractères';
    }
    return null;
  }

  String? _validatePrice(String? value) {
    final price = _parsePrice(value ?? '');
    if (price == null) return 'Entrez un prix (ex. 2,500)';
    if (price <= 0) return 'Le prix doit être positif';
    return null;
  }

  String? _validateSalePrice(String? value) {
    final error = _validatePrice(value);
    if (error != null) return error;
    final buy = _parsePrice(_purchaseController.text);
    final sell = _parsePrice(value!)!;
    if (buy != null && sell < buy) {
      return "Inférieur au prix d'achat";
    }
    return null;
  }

  String? _validateWholeNumber(String? value) {
    if (int.tryParse(value ?? '') == null) {
      return 'Entrez un nombre entier';
    }
    return null;
  }

  // --- Actions ---------------------------------------------------------------

  void _save() {
    if (!_formKey.currentState!.validate()) {
      showAppSnackBar(context, 'Corrigez les champs signalés en rouge', icon: Icons.error_outline);
      return;
    }
    final original = widget.product;
    final product = Product(
      id: original?.id ?? StockRepository.instance.nextId('p'),
      name: _nameController.text.trim(),
      category: _category,
      unit: _unit,
      purchasePrice: _parsePrice(_purchaseController.text)!,
      salePrice: _parsePrice(_saleController.text)!,
      // En modification, la quantité ne change que par des mouvements.
      quantity: original?.quantity ?? int.parse(_quantityController.text),
      minQuantity: int.tryParse(_minController.text) ?? 0,
      alertEnabled: _alertEnabled,
      isFavorite: _isFavorite,
      supplierId: _supplierId,
      imagePath: _imagePath,
      updatedAt: DateTime.now(),
    );
    _dirty = false;
    Navigator.pop(context, product);
  }

  Future<bool> _confirmDiscard() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Abandonner les modifications ?'),
        content: const Text('Les informations saisies seront perdues.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Continuer')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Abandonner')),
        ],
      ),
    );
    return leave ?? false;
  }

  // --- Interface -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.isEditing;
    final buy = _parsePrice(_purchaseController.text);
    final sell = _parsePrice(_saleController.text);

    // PopScope : demande confirmation si on quitte un formulaire modifié.
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmDiscard()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Modifier le produit' : 'Nouveau produit')),
        body: Form(
          key: _formKey,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text('Image', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              _buildImagePicker(theme),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nom du produit *',
                  hintText: 'ex. Farine 1 kg',
                  prefixIcon: Icon(Icons.label_outline),
                ),
                validator: _validateName,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ProductCategory>(
                initialValue: _category,
                decoration: InputDecoration(
                  labelText: 'Catégorie',
                  prefixIcon: Icon(_category.icon, color: _category.color),
                ),
                items: [
                  for (final category in ProductCategory.values)
                    DropdownMenuItem(value: category, child: Text(category.label)),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _category = value;
                    // Image par défaut de la catégorie, si aucune n'a été choisie.
                    if (!_imageChosen) {
                      _imagePath = SampleData.genericImageFor(value);
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              Text('Unité de vente', style: theme.textTheme.titleSmall),
              RadioGroup<ProductUnit>(
                groupValue: _unit,
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _unit = value);
                  _markDirty();
                },
                child: Row(
                  children: [
                    for (final unit in ProductUnit.values)
                      Expanded(
                        child: RadioListTile<ProductUnit>(
                          value: unit,
                          title: Text(unit.label),
                          contentPadding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _purchaseController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(labelText: "Prix d'achat *", suffixText: 'DT'),
                      validator: _validatePrice,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _saleController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(labelText: 'Prix de vente *', suffixText: 'DT'),
                      validator: _validateSalePrice,
                    ),
                  ),
                ],
              ),
              if (buy != null && sell != null && buy > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 4),
                  child: Text(
                    'Marge : ${formatPrice(sell - buy)} par ${_unit.label.toLowerCase()} '
                    '(${((sell - buy) / buy * 100).toStringAsFixed(0)} %)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: sell >= buy ? const Color(0xFF2E7D32) : theme.colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _quantityController,
                enabled: !isEditing,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: isEditing ? 'Quantité en stock' : 'Stock initial *',
                  suffixText: _unit.symbol,
                  prefixIcon: const Icon(Icons.inventory_2_outlined),
                  helperText: isEditing ? 'Modifiez le stock avec les boutons Entrée et Sortie de la fiche' : null,
                ),
                validator: isEditing ? null : _validateWholeNumber,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _alertEnabled,
                onChanged: (value) {
                  setState(() => _alertEnabled = value ?? false);
                  _markDirty();
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text('Alerte de stock faible'),
                subtitle: const Text('Prévenir quand la quantité atteint le seuil'),
              ),
              if (_alertEnabled)
                TextFormField(
                  controller: _minController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: "Seuil d'alerte *",
                    suffixText: _unit.symbol,
                    prefixIcon: const Icon(Icons.notifications_active_outlined),
                  ),
                  validator: _validateWholeNumber,
                ),
              CheckboxListTile(
                value: _isFavorite,
                onChanged: (value) {
                  setState(() => _isFavorite = value ?? false);
                  _markDirty();
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text('Produit favori'),
                subtitle: const Text('Marqué d’un cœur dans la liste'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _supplierId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Fournisseur',
                  prefixIcon: Icon(Icons.local_shipping_outlined),
                ),
                items: [
                  for (final supplier in widget.suppliers)
                    DropdownMenuItem(
                      value: supplier.id,
                      child: Text('${supplier.name} (${supplier.city})', overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _supplierId = value);
                  }
                },
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      // maybePop respecte PopScope (confirmation si modifié).
                      onPressed: () => Navigator.maybePop(context),
                      child: const Text('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: Text(isEditing ? 'Enregistrer' : 'Ajouter'),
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

  /// Liste horizontale d'images ; un appui (GestureDetector) sélectionne.
  Widget _buildImagePicker(ThemeData theme) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: SampleData.productImages.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final path = SampleData.productImages[index];
          final selected = path == _imagePath;
          return GestureDetector(
            onTap: () {
              setState(() {
                _imagePath = path;
                _imageChosen = true;
              });
              _markDirty();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 84,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? theme.colorScheme.primary : Colors.transparent,
                  width: 3,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  path,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
