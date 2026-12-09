import 'package:material_ui/material_ui.dart';

/// Affiche un message court en bas de l'écran (retour immédiat à l'utilisateur).
void showAppSnackBar(
  BuildContext context,
  String message, {
  IconData? icon,
  SnackBarAction? action,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final color = Theme.of(context).colorScheme.onInverseSurface;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      action: action,
      duration: const Duration(seconds: 3),
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

/// Attend une action vers une autre application (appel, SMS, carte...) et
/// prévient l'utilisateur si elle n'a pas pu s'ouvrir.
Future<void> launchWithFeedback(
  BuildContext context,
  Future<bool> action, {
  String error = "Impossible d'ouvrir l'application sur cet appareil",
}) async {
  final ok = await action;
  if (!ok && context.mounted) {
    showAppSnackBar(context, error, icon: Icons.error_outline);
  }
}
