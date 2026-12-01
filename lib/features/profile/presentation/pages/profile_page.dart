import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/config/environment_config.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_theme_cubit.dart';
import 'package:sample/core/theme/obsidian_ui_tokens.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/core/widgets/app_card.dart';
import 'package:sample/core/widgets/app_list_row.dart';
import 'package:sample/core/widgets/app_section_header.dart';
import 'package:sample/core/widgets/app_segmented_pill.dart';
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
    final t = context.appTokens;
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
            appFabBottomPadding(context) + AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _UserHeader(profile: profile),
              const SizedBox(height: AppSpacing.xxl),
              AppSectionHeader(
                eyebrow: l10n.profileSubscriptionSection,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: AppSpacing.md),
              SubscriptionStatusCard(
                accountDisplayName: profile.displayName,
                accountEmail: profile.email,
                memberSince: profile.createdAt,
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppSectionHeader(
                eyebrow: l10n.preferences,
                padding: EdgeInsets.zero,
              ),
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
    final t = context.appTokens;
    final theme = Theme.of(context);

    return Column(
      children: [
        CircleAvatar(
          radius: AppAvatarSize.lg / 2,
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

// ─── Preferences card ────────────────────────────────────────────────────────

class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard();

  @override
  Widget build(BuildContext context) => const AppCard(
    padding: EdgeInsets.all(AppSpacing.xs),
    child: _AppearanceRow(),
  );
}

class _AppearanceRow extends StatelessWidget {
  const _AppearanceRow();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<AppThemeCubit, ThemeMode>(
      builder: (context, mode) {
        return AppListRow(
          icon: Icons.palette_rounded,
          title: l10n.appearance,
          subtitle: switch (mode) {
            ThemeMode.system => l10n.themeModeSystem,
            ThemeMode.light => l10n.lightTheme,
            ThemeMode.dark => l10n.darkTheme,
          },
          trailing: AppSegmentedPill<ThemeMode>(
            height: AppTapTarget.minSize,
            segmentWidth: AppTapTarget.minSize,
            iconSize: AppIconSize.md,
            selected: mode,
            onChanged: (m) => context.read<AppThemeCubit>().setThemeMode(m),
            segments: [
              AppPillSegment(
                value: ThemeMode.system,
                label: l10n.themeModeSystem,
                icon: Icons.brightness_auto_outlined,
                activeIcon: Icons.brightness_auto_rounded,
              ),
              AppPillSegment(
                value: ThemeMode.light,
                label: l10n.light,
                icon: Icons.light_mode_outlined,
                activeIcon: Icons.light_mode_rounded,
              ),
              AppPillSegment(
                value: ThemeMode.dark,
                label: l10n.dark,
                icon: Icons.dark_mode_outlined,
                activeIcon: Icons.dark_mode_rounded,
              ),
            ],
          ),
        );
      },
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

    final t = context.appTokens;
    final l10n = AppLocalizations.of(context)!;
    final external = Icon(
      Icons.open_in_new_rounded,
      size: AppIconSize.sm,
      color: t.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          eyebrow: l10n.profileLegalSection,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (privacy.isNotEmpty)
                AppListRow(
                  icon: Icons.description_outlined,
                  title: l10n.profilePrivacyPolicy,
                  trailing: external,
                  onTap: () => _openExternalUrl(context, privacy),
                ),
              if (privacy.isNotEmpty && terms.isNotEmpty)
                const SizedBox(height: AppSpacing.xs),
              if (terms.isNotEmpty)
                AppListRow(
                  icon: Icons.gavel_outlined,
                  title: l10n.profileTermsOfService,
                  trailing: external,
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
