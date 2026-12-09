import 'package:material_ui/material_ui.dart';

import '../../models/supplier.dart';
import '../../services/contact_service.dart';
import '../../utils/feedback.dart';
import '../../widgets/supplier_card.dart';

/// Onglet « Fournisseurs » : liste séparée (ListView.separated).
class SuppliersTab extends StatelessWidget {
  const SuppliersTab({
    super.key,
    required this.suppliers,
    required this.productCountOf,
    required this.onOpen,
  });

  final List<Supplier> suppliers;
  final int Function(Supplier supplier) productCountOf;
  final ValueChanged<Supplier> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: suppliers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final supplier = suppliers[index];
        return SupplierCard(
          supplier: supplier,
          productCount: productCountOf(supplier),
          onTap: () => onOpen(supplier),
          onCall: () => launchWithFeedback(
            context,
            ContactService.callPhone(supplier.phone),
            error: "Impossible d'ouvrir le téléphone",
          ),
        );
      },
    );
  }
}
