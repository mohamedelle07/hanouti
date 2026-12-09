import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/category_style.dart';
import '../utils/formatters.dart';

/// Graphique en barres horizontales construit uniquement avec des widgets
/// de mise en page (Row, Expanded, FractionallySizedBox), sans package.
class CategoryBarChart extends StatelessWidget {
  const CategoryBarChart({super.key, required this.values});

  final Map<ProductCategory, double> values;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final max = values.values.fold<double>(0, (a, b) => b > a ? b : a);

    return Column(
      children: [
        for (final entry in values.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 112,
                  child: Row(
                    children: [
                      Icon(entry.key.icon, size: 16, color: entry.key.color),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(entry.key.label, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 12,
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    // La barre « pousse » de 0 jusqu'à sa valeur à l'affichage.
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: max == 0 ? 0 : entry.value / max),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (context, factor, _) => FractionallySizedBox(
                        widthFactor: factor,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: entry.key.color,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 76,
                  child: Text(
                    formatCompactPrice(entry.value),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
