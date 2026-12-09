import 'package:material_ui/material_ui.dart';

import '../models/shop_info.dart';
import '../services/stock_repository.dart';
import 'home_screen.dart';

/// Écran d'accueil : le gérant présente son commerce.
///
/// Contrôles utilisés : TextFormField, boutons radio (RadioGroup),
/// cases à cocher (CheckboxListTile), ElevatedButton et TextButton.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  static const routeName = '/';

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _managerController = TextEditingController();
  final _shopController = TextEditingController();
  ShopType _shopType = ShopType.epicerie;
  bool _alertsEnabled = true;
  bool _loadDemoData = true;

  @override
  void dispose() {
    _managerController.dispose();
    _shopController.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().length < 2) ? 'Entrez au moins 2 caractères' : null;

  void _start() {
    if (!_formKey.currentState!.validate()) return;

    final shop = ShopInfo(
      managerName: _managerController.text.trim(),
      shopName: _shopController.text.trim(),
      shopType: _shopType,
      alertsEnabled: _alertsEnabled,
    );
    StockRepository.instance.reset(withSampleProducts: _loadDemoData);

    // Remplace l'accueil par l'écran principal : le bouton retour ne
    // ramènera pas ici. ShopInfo est passé comme argument de la route.
    Navigator.pushReplacementNamed(context, HomeScreen.routeName, arguments: shop);
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Hanouti',
      applicationVersion: '1.0.0',
      applicationIcon: Image.asset('assets/images/logo.png', width: 48, height: 48),
      children: const [
        Text(
          'Gestion de stock pour petits commerces.\n\n'
          'Projet de développement mobile (Flutter), École Supérieure de '
          'Commerce, 3eB groupe 6.\n'
          'Réalisé par Mohamed Elleuch et Ayoub Abdelhedi.',
        ),
      ],
    );
  }

  Widget _shopTypeRadio(ShopType type) {
    return RadioListTile<ShopType>(
      value: type,
      title: Text(type.label),
      contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // Bandeau coloré en arrière-plan, sous le formulaire.
          Container(
            height: 300,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [scheme.primary, scheme.tertiary],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        height: 88,
                        // Icône de secours si l'image n'est pas trouvée.
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.storefront, size: 88, color: scheme.onPrimary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Hanouti',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Votre stock, dans votre poche',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text('Bienvenue !', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(
                                  'Présentez votre commerce pour commencer.',
                                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _managerController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'Nom du gérant',
                                    hintText: 'ex. Hédi Trabelsi',
                                    prefixIcon: Icon(Icons.person_outline),
                                  ),
                                  validator: _required,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _shopController,
                                  textCapitalization: TextCapitalization.words,
                                  textInputAction: TextInputAction.done,
                                  decoration: const InputDecoration(
                                    labelText: 'Nom du commerce',
                                    hintText: 'ex. Épicerie du Centre',
                                    prefixIcon: Icon(Icons.storefront_outlined),
                                  ),
                                  validator: _required,
                                ),
                                const SizedBox(height: 16),
                                Text('Type de commerce', style: theme.textTheme.titleSmall),
                                RadioGroup<ShopType>(
                                  groupValue: _shopType,
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _shopType = value);
                                    }
                                  },
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(child: _shopTypeRadio(ShopType.epicerie)),
                                          Expanded(child: _shopTypeRadio(ShopType.superette)),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Expanded(child: _shopTypeRadio(ShopType.librairie)),
                                          Expanded(child: _shopTypeRadio(ShopType.droguerie)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Divider(height: 24),
                                CheckboxListTile(
                                  value: _alertsEnabled,
                                  onChanged: (value) => setState(() => _alertsEnabled = value ?? false),
                                  controlAffinity: ListTileControlAffinity.leading,
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Activer les alertes de stock'),
                                  subtitle: const Text('Un badge signale les produits à commander'),
                                ),
                                CheckboxListTile(
                                  value: _loadDemoData,
                                  onChanged: (value) => setState(() => _loadDemoData = value ?? false),
                                  controlAffinity: ListTileControlAffinity.leading,
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Charger un stock de démonstration'),
                                  subtitle: const Text('18 produits et 5 fournisseurs fictifs'),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: _start,
                                  icon: const Icon(Icons.arrow_forward),
                                  label: const Text('Commencer'),
                                ),
                                const SizedBox(height: 4),
                                TextButton(
                                  onPressed: _showAbout,
                                  child: const Text('À propos de Hanouti'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
