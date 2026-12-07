# Hanouti – gestion de stock pour petits commerces

Application mobile Flutter réalisée dans le cadre du module **Développement mobile**
(École Supérieure de Commerce, 3e année Informatique de gestion, 3eB groupe 6).

**Binôme :** Mohamed Elleuch · Ayoub Abdelhedi
**Année universitaire :** 2026-2027

Hanouti (« ma boutique ») remplace le cahier de stock papier d'une épicerie, d'une
superette ou d'une librairie : produits, entrées et sorties de stock, alertes de rupture,
tableau de bord et commandes aux fournisseurs (appel, SMS, WhatsApp, e-mail, Google Maps).

## Fonctionnalités

- Écran d'accueil avec formulaire validé (champs texte, boutons radio, cases à cocher).
- Liste des produits en **liste** ou en **grille**, recherche, filtres par catégorie et favoris.
- Gestes : appui (fiche), **double appui** (favori), **appui long** (actions rapides),
  **balayage** droite (+1) / gauche (supprimer avec « Annuler »), balayage haut/bas sur le compteur.
- Fiche produit : image, prix, marge, valeur du stock, historique des mouvements.
- Formulaire d'ajout / modification d'un produit (le produit est renvoyé avec `Navigator.pop`).
- Tableau de bord : indicateurs, valeur par catégorie, derniers mouvements.
- Réapprovisionnement : sélection par cases à cocher et envoi du bon de commande (`share_plus`).
- Fournisseurs : appel, SMS, WhatsApp, e-mail et localisation (`url_launcher`).

## Prérequis

- **Flutter 3.47 ou plus récent** (Dart 3.10+). Vérifiez avec `flutter --version`,
  mettez à jour avec `flutter upgrade`.
  Depuis Flutter 3.47, la bibliothèque Material est un package séparé :
  le projet importe `package:material_ui/material_ui.dart`.
- VS Code ou Android Studio, un émulateur Android ou un téléphone.

## Installation

```bash
# 1. Créer les dossiers des plateformes (android/, ios/, web/...) sans écraser lib/
flutter create --project-name hanouti --org tn.esc .

# 2. Télécharger les dépendances
flutter pub get

# 3. Vérifier le code puis lancer les tests
flutter analyze
flutter test

# 4. Lancer l'application
flutter run
```

Si `flutter create` a ajouté un fichier `test/widget_test.dart` différent, gardez celui du dépôt.

### Configuration Android conseillée

Dans `android/app/src/main/AndroidManifest.xml`, ajoutez ce bloc juste avant `</manifest>`
pour qu'Android 11+ trouve les applications de téléphone, SMS, e-mail et navigateur :

```xml
<queries>
    <intent><action android:name="android.intent.action.DIAL" /><data android:scheme="tel" /></intent>
    <intent><action android:name="android.intent.action.SENDTO" /><data android:scheme="sms" /></intent>
    <intent><action android:name="android.intent.action.SENDTO" /><data android:scheme="mailto" /></intent>
    <intent><action android:name="android.intent.action.VIEW" /><data android:scheme="https" /></intent>
</queries>
```

Vous pouvez aussi changer le nom affiché sous l'icône : `android:label="Hanouti"`.

## Structure du code

```
lib/
├── main.dart                  # MaterialApp, thème, routes nommées
├── models/                    # Product, Supplier, StockMovement, ShopInfo
├── data/sample_data.dart      # Données de démonstration (fictives)
├── services/
│   ├── stock_repository.dart  # Dépôt en mémoire (source unique des données)
│   └── contact_service.dart   # url_launcher + share_plus
├── theme/app_theme.dart       # Thème Material 3 clair / sombre
├── utils/                     # Formatage des prix et dates, couleurs, messages
├── screens/                   # Écrans (+ tabs/ pour les 3 onglets)
└── widgets/                   # Composants réutilisables
assets/images/                 # Logo, illustrations, images des produits
test/widget_test.dart          # Tests du modèle, du formatage et de l'accueil
```

## Notes

- Les données sont gardées **en mémoire** : elles sont réinitialisées au redémarrage.
- Les fournisseurs, numéros et e-mails sont **fictifs** (domaine `example.com`). Pour tester
  l'appel ou le SMS, remplacez un numéro par le vôtre dans `lib/data/sample_data.dart`.
- Les images des produits sont des illustrations générées pour le projet ; vous pouvez les
  remplacer par vos propres photos (mêmes noms de fichiers dans `assets/images/products/`).

## Utilisation de l'intelligence artificielle

Conformément aux consignes du module, l'utilisation d'un assistant IA (Claude) est déclarée et
documentée dans le **Rapport d'intégration de l'IA** remis avec le projet.
