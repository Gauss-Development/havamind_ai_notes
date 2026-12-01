import 'package:flutter/material.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/widgets/obsidian_gradient_button.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

enum _Kind { loading, empty, error }

/// Whole-area placeholder for a list or screen: loading, empty or error
/// with retry. Centered and scrollable, so tall empty states never overflow.
class AppStateView extends StatelessWidget {
  const AppStateView.loading({
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
  }) : _kind = _Kind.loading,
       icon = null,
       title = null,
       message = null,
       onRetry = null,
       child = null;

  /// [child] goes under the message (e.g. hint cards).
  const AppStateView.empty({
    super.key,
    required IconData this.icon,
    required String this.title,
    this.message,
    this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
  }) : _kind = _Kind.empty,
       onRetry = null;

  const AppStateView.error({
    super.key,
    required String this.message,
    required VoidCallback this.onRetry,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
  }) : _kind = _Kind.error,
       icon = Icons.error_outline_rounded,
       title = null,
       child = null;

  final _Kind _kind;
  final IconData? icon;
  final String? title;
  final String? message;
  final VoidCallback? onRetry;
  final Widget? child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.appTokens;

    if (_kind == _Kind.loading) {
      return Center(child: CircularProgressIndicator(color: t.primary));
    }

    final theme = Theme.of(context);
    final iconColor = _kind == _Kind.error
        ? theme.colorScheme.error
        : t.primary;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.hasBoundedHeight
                ? (constraints.maxHeight - padding.vertical).clamp(
                    0,
                    double.infinity,
                  )
                : 0,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: AppSpacing.xxxxl,
                height: AppSpacing.xxxxl,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTokens.radiusXl),
                ),
                child: Icon(icon, size: AppSpacing.xxl, color: iconColor),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (title != null)
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              if (message != null) ...[
                if (title != null) const SizedBox(height: AppSpacing.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: t.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.xl),
                AppGradientButton(
                  onPressed: onRetry,
                  icon: Icons.refresh_rounded,
                  label: AppLocalizations.of(context)!.retry,
                ),
              ],
              if (child != null) ...[
                const SizedBox(height: AppSpacing.xxl),
                child!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
