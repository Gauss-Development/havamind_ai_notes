import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/config/environment_config.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_theme_cubit.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/features/auth/domain/entities/user_profile.dart';
import 'package:sample/features/auth/domain/usecases/delete_account_usecase.dart';
import 'package:sample/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sample/features/subscription/presentation/widgets/subscription_status_card.dart';
import 'package:sample/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: t.surface,
      appBar: AppBar(
        title: Text(l10n.profile, style: theme.textTheme.headlineLarge),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.lg,
            obsidianFabBottomPadding(context) + AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _UserHeader(profile: profile),
              const SizedBox(height: AppSpacing.xxl),
              _SectionLabel(text: l10n.profileSubscriptionSection),
              const SizedBox(height: AppSpacing.md),
              SubscriptionStatusCard(
                accountDisplayName: profile.displayName,
                accountEmail: profile.email,
                memberSince: profile.createdAt,
              ),
              const SizedBox(height: AppSpacing.xxl),
              _SectionLabel(text: l10n.preferences),
              const SizedBox(height: AppSpacing.md),
              const _PreferencesCard(),
              const SizedBox(height: AppSpacing.xxl),
              const _LegalLinksCard(),
              const SizedBox(height: AppSpacing.xxl),
              const _LogOutButton(),
              const SizedBox(height: AppSpacing.md),
              const _DeleteAccountButton(),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── User header ─────────────────────────────────────────────────────────────

class _UserHeader extends StatelessWidget {
  const _UserHeader({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);

    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: t.surfaceContainerHigh,
          backgroundImage: profile.avatarUrl != null
              ? NetworkImage(profile.avatarUrl!)
              : null,
          child: profile.avatarUrl == null
              ? Text(
                  _initials(profile),
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: t.primary,
                  ),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.base),
        Text(
          profile.displayName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          profile.email,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: t.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  String _initials(UserProfile p) {
    final name = p.fullName ?? p.email;
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}

// ─── Section label ───────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: context.obsidian.onSurfaceVariant,
        ),
      ),
    );
  }
}

// ─── Preferences card ────────────────────────────────────────────────────────

class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard();

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    return Container(
      decoration: BoxDecoration(
        color: t.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
        border: Border.all(color: t.ghostBorder(0.12)),
      ),
      clipBehavior: Clip.antiAlias,
      child: const _AppearanceRow(),
    );
  }
}

class _AppearanceRow extends StatelessWidget {
  const _AppearanceRow();

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<AppThemeCubit, ThemeMode>(
      builder: (context, mode) {
        final isLight =
            mode == ThemeMode.light ||
            (mode == ThemeMode.system &&
                MediaQuery.platformBrightnessOf(context) == Brightness.light);

        return _PreferenceRow(
          icon: Icons.palette_rounded,
          iconBg: t.primaryContainer,
          iconColor: t.primary,
          title: l10n.appearance,
          subtitle: isLight ? l10n.lightTheme : l10n.darkTheme,
          trailing: _ThemePillToggle(isLight: isLight),
        );
      },
    );
  }
}

class _ThemePillToggle extends StatelessWidget {
  const _ThemePillToggle({required this.isLight});

  final bool isLight;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: t.surfaceContainerLow,
        borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusFull),
        border: Border.all(color: t.outlineVariant.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PillButton(
            label: l10n.light,
            selected: isLight,
            onTap: () =>
                context.read<AppThemeCubit>().setThemeMode(ThemeMode.light),
          ),
          _PillButton(
            label: l10n.dark,
            selected: !isLight,
            onTap: () =>
                context.read<AppThemeCubit>().setThemeMode(ThemeMode.dark),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? t.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusFull),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: t.primary.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: selected ? t.primary : t.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.base,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

// ─── Legal (store URLs from env) ─────────────────────────────────────────────

class _LegalLinksCard extends StatelessWidget {
  const _LegalLinksCard();

  @override
  Widget build(BuildContext context) {
    final cfg = EnvironmentConfig.instance;
    final privacy = cfg.privacyPolicyUrl.trim();
    final terms = cfg.termsOfServiceUrl.trim();
    if (privacy.isEmpty && terms.isEmpty) {
      return const SizedBox.shrink();
    }

    final t = context.obsidian;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(text: l10n.profileLegalSection),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: t.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
            border: Border.all(color: t.ghostBorder(0.12)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (privacy.isNotEmpty)
                _LegalLinkTile(
                  icon: Icons.description_outlined,
                  label: l10n.profilePrivacyPolicy,
                  onTap: () => _openExternalUrl(context, privacy),
                ),
              if (privacy.isNotEmpty && terms.isNotEmpty)
                const SizedBox(height: AppSpacing.xs),
              if (terms.isNotEmpty)
                _LegalLinkTile(
                  icon: Icons.gavel_outlined,
                  label: l10n.profileTermsOfService,
                  onTap: () => _openExternalUrl(context, terms),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openExternalUrl(BuildContext context, String url) async {
    final l10n = AppLocalizations.of(context)!;
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.profileInvalidLink)));
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.profileCouldNotOpenLink)));
    }
  }
}

class _LegalLinkTile extends StatelessWidget {
  const _LegalLinkTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.obsidian;
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.base,
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: t.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: t.primary, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text(label, style: theme.textTheme.titleSmall)),
              Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: t.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Log Out ─────────────────────────────────────────────────────────────────

class _LogOutButton extends StatelessWidget {
  const _LogOutButton();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () =>
            context.read<AuthBloc>().add(const AuthEvent.signOutPressed()),
        icon: const Icon(Icons.logout_rounded, size: 20),
        label: Text(l10n.logOut),
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.error,
          side: BorderSide(color: colorScheme.error.withValues(alpha: 0.3)),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ObsidianUiTokens.radiusMd),
          ),
          textStyle: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ─── Delete account (Guideline 5.1.1(v)) ─────────────────────────────────────

class _DeleteAccountButton extends StatefulWidget {
  const _DeleteAccountButton();

  @override
  State<_DeleteAccountButton> createState() => _DeleteAccountButtonState();
}

class _DeleteAccountButtonState extends State<_DeleteAccountButton> {
  bool _busy = false;

  Future<void> _confirmAndDelete() async {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profileDeleteAccountTitle),
        content: Text(l10n.profileDeleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final result = await getIt<DeleteAccountUseCase>()(const NoParams());
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileDeleteAccountFailed(f.message))),
      ),
      // On success the session is cleared and the top-level auth listener
      // routes back to sign-in, so there is nothing more to do here.
      (_) {},
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: _busy ? null : _confirmAndDelete,
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.error,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
        ),
        child: _busy
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: colorScheme.error,
                ),
              )
            : Text(
                l10n.profileDeleteAccount,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.error,
                ),
              ),
      ),
    );
  }
}
