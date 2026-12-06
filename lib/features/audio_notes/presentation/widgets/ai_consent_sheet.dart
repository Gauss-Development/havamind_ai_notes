import 'package:flutter/material.dart';
import 'package:sample/core/di/injection.dart';
import 'package:sample/core/theme/app_spacing.dart';
import 'package:sample/core/theme/app_tokens.dart';
import 'package:sample/core/utils/open_external_url.dart';
import 'package:sample/core/widgets/app_gradient_button.dart';
import 'package:sample/core/widgets/app_sheet_scaffold.dart';
import 'package:sample/features/audio_notes/data/datasources/ai_consent_storage.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Asks once, before the first recording, for consent to send audio to
/// OpenAI (App Store 5.1.2(i)). True when consent is on file or was just
/// given; false when the user declined or dismissed the sheet.
Future<bool> ensureAiConsent(BuildContext context) async {
  final storage = getIt<AiConsentStorage>();
  if (storage.granted) return true;
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => AiConsentSheet(
      privacyPolicyUrl: storage.privacyPolicyUrl,
      onAgree: () => Navigator.of(ctx).pop(true),
      onLater: () => Navigator.of(ctx).pop(false),
    ),
  );
  if (agreed != true) return false;
  await storage.grant();
  return true;
}

/// Body of the consent sheet shown by [ensureAiConsent].
///
/// An empty [privacyPolicyUrl] (dev builds) hides the policy link.
class AiConsentSheet extends StatelessWidget {
  const AiConsentSheet({
    super.key,
    required this.privacyPolicyUrl,
    required this.onAgree,
    required this.onLater,
  });

  final String privacyPolicyUrl;
  final VoidCallback onAgree;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = context.appTokens;
    final theme = Theme.of(context);

    return AppSheetScaffold(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.aiConsentTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.aiConsentBody,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: t.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.record_voice_over_rounded,
                  size: AppIconSize.md,
                  color: t.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.aiConsentParticipants,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            if (privacyPolicyUrl.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  // Flush with the text above; height still meets the target.
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, AppTapTarget.minSize),
                  ),
                  onPressed: () => openExternalUrl(context, privacyPolicyUrl),
                  icon: const Icon(
                    Icons.open_in_new_rounded,
                    size: AppIconSize.sm,
                  ),
                  iconAlignment: IconAlignment.end,
                  label: Text(l10n.aiConsentPrivacyPolicy),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppGradientButton(
              onPressed: onAgree,
              label: l10n.aiConsentAgree,
              expand: true,
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton(onPressed: onLater, child: Text(l10n.aiConsentNotNow)),
          ],
        ),
      ),
    );
  }
}
