import 'package:material_ui/material_ui.dart';

import '../models/supplier.dart';

/// Carte d'un fournisseur dans l'onglet « Fournisseurs ».
class SupplierCard extends StatelessWidget {
  const SupplierCard({
    super.key,
    required this.supplier,
    required this.productCount,
    required this.onTap,
    required this.onCall,
  });

  final Supplier supplier;
  final int productCount;
  final VoidCallback onTap;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  supplier.initials,
                  style: TextStyle(fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supplier.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${supplier.contactName} · ${supplier.city}',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      productCount == 1 ? '1 produit fourni' : '$productCount produits fournis',
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Appeler ${supplier.contactName}',
                onPressed: onCall,
                icon: const Icon(Icons.call),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
