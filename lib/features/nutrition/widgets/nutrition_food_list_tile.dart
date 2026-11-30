import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../../recipes/models/food_item_model.dart';
import '../../recipes/repository/favourite_foods_repository.dart';
import 'quick_add_bottom_sheet.dart';

const Color _accentStar = Color(0xFFC8541A);
const Color _primaryGreen = Color(0xFF2D5A27);

/// Рядок результату пошуку їжі (дашборд / модальні аркуші).
class NutritionFoodListTile extends StatelessWidget {
  const NutritionFoodListTile({
    super.key,
    required this.item,
    required this.isFavourite,
    required this.onTap,
    required this.mealType,
    required this.selectedDate,
    this.onQuickAdded,
    this.onToggleFavourite,
    this.onPickForIngredient,
  });

  final FoodItemModel item;
  final bool isFavourite;
  final VoidCallback onTap;
  final String mealType;
  final DateTime selectedDate;
  final VoidCallback? onQuickAdded;
  final VoidCallback? onToggleFavourite;
  /// Якщо задано — кнопка + додає продукт у конструктор страви (без швидкого запису).
  final void Function(FoodItemModel food)? onPickForIngredient;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (onPickForIngredient != null) {
            if (!context.mounted) return;
            onPickForIngredient!(item);
            return;
          }
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildImage(item),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle(l10n),
                      style: const TextStyle(
                        fontSize: 13,
                        color: ApriGoalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (onToggleFavourite != null)
                IconButton(
                  onPressed: onToggleFavourite,
                  icon: Icon(
                    isFavourite ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: isFavourite ? _accentStar : ApriGoalColors.textHint,
                  ),
                ),
              IconButton(
                onPressed: () {
                  if (onPickForIngredient != null) {
                    if (!context.mounted) return;
                    onPickForIngredient!(item);
                    return;
                  }
                  QuickAddBottomSheet.show(
                    context,
                    food: item,
                    mealType: mealType,
                    selectedDate: selectedDate,
                    onAdded: onQuickAdded,
                  );
                },
                style: IconButton.styleFrom(
                  backgroundColor:
                      _primaryGreen.withValues(alpha: 0.12),
                  foregroundColor: _primaryGreen,
                ),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage(FoodItemModel item) {
    if (item.imageUrl != null && item.imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          item.imageUrl!,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackThumb(item),
        ),
      );
    }
    return _fallbackThumb(item);
  }

  Widget _fallbackThumb(FoodItemModel item) {
    final em = item.emoji;
    if (item.source == 'local' &&
        em != null &&
        em.trim().isNotEmpty &&
        em.runes.isNotEmpty) {
      return Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: _primaryGreen.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          em,
          style: const TextStyle(fontSize: 28),
        ),
      );
    }
    return _colorPlaceholder(item.name);
  }

  Widget _colorPlaceholder(String name) {
    const colors = [
      Color(0xFF2D5A27),
      Color(0xFFC8541A),
      Color(0xFF1976D2),
      Color(0xFF7B1FA2),
      Color(0xFF00796B),
      Color(0xFFF57C00),
    ];
    final trimmed = name.trim();
    final idx = trimmed.isEmpty
        ? 0
        : trimmed.codeUnitAt(0).abs() % colors.length;
    final color = colors[idx];
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          trimmed.isEmpty ? '?' : trimmed[0].toUpperCase(),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  static bool favouriteIdMatch(Set<String> ids, FoodItemModel item) =>
      ids.contains(FavouriteFoodsRepository.docIdForFood(item.id));
}
