import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Heart toggle for one note. Hit area is always 48dp, whatever [size].
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.noteId, this.size = 22});

  final String noteId;
  final double size;

  // TODO(T-11): token favorite.
  static const _favoriteColor = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;
    final l10n = AppLocalizations.of(context)!;

    return BlocSelector<FavoritesBloc, FavoritesState, bool>(
      selector: (state) => state.maybeWhen(
        loaded: (_, favoriteIds) => favoriteIds.contains(noteId),
        orElse: () => false,
      ),
      builder: (context, isFavorite) {
        return IconButton(
          isSelected: isFavorite,
          tooltip: isFavorite
              ? l10n.notesFavoriteRemove
              : l10n.notesFavoriteAdd,
          constraints: const BoxConstraints(
            minWidth: AppTapTarget.minSize,
            minHeight: AppTapTarget.minSize,
          ),
          onPressed: () =>
              context.read<FavoritesBloc>().add(FavoritesEvent.toggled(noteId)),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              key: ValueKey(isFavorite),
              size: size,
              color: isFavorite
                  ? _favoriteColor
                  : t.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ),
        );
      },
    );
  }
}
