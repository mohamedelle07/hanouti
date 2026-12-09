import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../models/supplier.dart';
import '../services/contact_service.dart';
import '../utils/feedback.dart';
import '../widgets/product_image.dart';
import '../widgets/stock_badge.dart';

/// Fiche d'un fournisseur : contact (appel, SMS, WhatsApp, e-mail),
/// localisation sur Google Maps et produits fournis.
///
/// StatelessWidget : l'écran ne fait qu'afficher ce qu'il reçoit et lancer
/// des applications externes ; il ne modifie aucune donnée.
class SupplierDetailScreen extends StatelessWidget {
  const SupplierDetailScreen({super.key, required this.supplier, required this.products});

  final Supplier supplier;
  final List<Product> products;

  String get _greeting =>
      'Bonjour ${supplier.contactName}, je vous contacte depuis Hanouti au sujet de ma prochaine commande.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Fournisseur')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  supplier.initials,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(supplier.name, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                    Text(supplier.contactName, style: theme.textTheme.bodyLarge),
                    Text(supplier.city, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _ContactButton(
                icon: Icons.call,
                label: 'Appeler',
                onTap: () => launchWithFeedback(context, ContactService.callPhone(supplier.phone)),
              ),
              _ContactButton(
                icon: Icons.sms,
                label: 'SMS',
                onTap: () => launchWithFeedback(context, ContactService.sendSms(supplier.phone, _greeting)),
              ),
              _ContactButton(
                icon: Icons.chat,
                label: 'WhatsApp',
                onTap: () => launchWithFeedback(
                  context,
                  ContactService.sendWhatsApp(supplier.phone, _greeting),
                  error: "WhatsApp n'a pas pu être ouvert",
                ),
              ),
              _ContactButton(
                icon: Icons.email,
                label: 'E-mail',
                onTap: () => launchWithFeedback(
                  context,
                  ContactService.sendEmail(supplier.email, subject: 'Commande', body: _greeting),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Aperçu de carte : image locale + épingle, un appui ouvre Google Maps.
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => launchWithFeedback(
                context,
                ContactService.openMap(supplier.latitude, supplier.longitude),
                error: "Impossible d'ouvrir la carte",
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 150,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/map_preview.png',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              ColoredBox(color: scheme.surfaceContainerHighest),
                        ),
                        const Center(
                          child: Icon(
                            Icons.location_on,
                            size: 52,
                            color: Color(0xFFD32F2F),
                            shadows: [Shadow(blurRadius: 8, color: Colors.black38)],
                          ),
                        ),
                        Positioned(
                          right: 10,
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.map_outlined, size: 16, color: scheme.primary),
                                const SizedBox(width: 6),
                                Text('Ouvrir dans Maps', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.place_outlined),
                    title: Text(supplier.address),
                    subtitle: Text(supplier.city),
                    trailing: const Icon(Icons.directions),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text(supplier.phone),
                  subtitle: const Text('Téléphone'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.alternate_email),
                  title: Text(supplier.email),
                  subtitle: const Text('E-mail'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Produits fournis (${products.length})',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (products.isEmpty)
            const Text('Aucun produit de ce fournisseur dans le stock.')
          else
            Card(
              child: Column(
                children: [
                  for (final product in products)
                    ListTile(
                      leading: ProductImage(product: product, size: 40, borderRadius: 8),
                      title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('Stock : ${product.quantity} ${product.unit.symbol}'),
                      trailing: StockBadge(status: product.status),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Bouton rond avec libellé (InkWell pour l'effet d'encre au toucher).
class _ContactButton extends StatelessWidget {
  const _ContactButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: scheme.primaryContainer,
                child: Icon(icon, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(height: 6),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
