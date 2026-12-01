import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sample/core/widgets/app_sheet_scaffold.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:sample/features/subscription/presentation/widgets/paywall_content.dart';
import 'package:sample/l10n/generated/app_localizations.dart';

/// Shows the paywall as a draggable bottom sheet. Use this when a user
/// hits a usage limit mid-flow — feels less interruptive than a full
/// page navigation.
///
/// The caller must have a [SubscriptionCubit] available in the widget
/// tree (it's provided globally in this app).
Future<void> showPaywallSheet(
  BuildContext context, {
  bool limitReached = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      return BlocProvider.value(
        value: context.read<SubscriptionCubit>(),
        child: _PaywallSheetBody(limitReached: limitReached),
      );
    },
  );
}

class _PaywallSheetBody extends StatelessWidget {
  const _PaywallSheetBody({required this.limitReached});

  final bool limitReached;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return AppSheetScaffold(
          child: PaywallContent(
            compact: true,
            scrollController: scrollController,
            headline: limitReached ? l10n.paywallLimitReachedTitle : null,
            subhead: limitReached ? l10n.paywallLimitReachedSubtitle : null,
          ),
        );
      },
    );
  }
}
