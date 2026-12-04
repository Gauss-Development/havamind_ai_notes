import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/core/usecases/usecase.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';
import 'package:sample/features/subscription/domain/entities/usage_info.dart';
import 'package:sample/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:sample/features/subscription/domain/usecases/get_current_usage_usecase.dart';
import 'package:sample/features/subscription/domain/usecases/get_offerings_usecase.dart';
import 'package:sample/features/subscription/domain/usecases/get_subscription_status_usecase.dart';
import 'package:sample/features/subscription/domain/usecases/purchase_package_usecase.dart';
import 'package:sample/features/subscription/domain/usecases/restore_purchases_usecase.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_cubit.dart';
import 'package:sample/features/subscription/presentation/cubit/subscription_state.dart';

class _MockRepo extends Mock implements SubscriptionRepository {}

class _MockUsage extends Mock implements GetCurrentUsageUseCase {}

class _MockPackage extends Mock implements Package {}

const _pro = SubscriptionStatus(
  isActive: true,
  willRenew: true,
  tier: SubscriptionTier.pro,
);
const _basic = SubscriptionStatus(
  isActive: true,
  willRenew: true,
  tier: SubscriptionTier.basic,
);

UsageInfo _usage(int used, {SubscriptionTier tier = SubscriptionTier.pro}) =>
    UsageInfo(
      usedSeconds: used,
      limitSeconds: 108000,
      tier: tier,
      periodStart: DateTime(2026, 4),
      periodEnd: DateTime(2026, 5),
    );

void main() {
  late _MockRepo repo;
  late _MockUsage usage;
  late StreamController<SubscriptionStatus> updates;
  late SubscriptionCubit cubit;
  late List<SubscriptionState> states;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(_MockPackage());
  });

  setUp(() {
    repo = _MockRepo();
    usage = _MockUsage();
    updates = StreamController<SubscriptionStatus>.broadcast();
    when(
      () => repo.watchSubscriptionStatus(),
    ).thenAnswer((_) => updates.stream);
    when(
      () => repo.getSubscriptionStatus(),
    ).thenAnswer((_) async => const Right(_pro));
    when(() => usage(any())).thenAnswer((_) async => Right(_usage(600)));
    cubit = SubscriptionCubit(
      getSubscriptionStatus: GetSubscriptionStatusUseCase(repo),
      restorePurchases: RestorePurchasesUseCase(repo),
      getOfferings: GetOfferingsUseCase(repo),
      purchasePackage: PurchasePackageUseCase(repo),
      repository: repo,
      getCurrentUsage: usage,
    );
    states = [];
    cubit.stream.listen(states.add);
  });

  tearDown(() async {
    await cubit.close();
    await updates.close();
  });

  group('loadStatus', () {
    test('loading → loaded with status and usage', () async {
      cubit.loadStatus();
      await pumpEventQueue();
      expect(states, [
        const SubscriptionLoading(),
        SubscriptionLoaded(_pro, usageInfo: _usage(600)),
      ]);
    });

    test('status failure → error with the failure message', () async {
      when(
        () => repo.getSubscriptionStatus(),
      ).thenAnswer((_) async => const Left(PurchaseFailure('rc down')));
      cubit.loadStatus();
      await pumpEventQueue();
      expect(states, [
        const SubscriptionLoading(),
        const SubscriptionError('rc down'),
      ]);
      verifyNever(() => usage(any()));
    });

    test('closing mid-load: a late failure is dropped', () async {
      final reply = Completer<Either<Failure, SubscriptionStatus>>();
      when(() => repo.getSubscriptionStatus()).thenAnswer((_) => reply.future);
      cubit.loadStatus();
      await cubit.close();
      reply.complete(const Left(PurchaseFailure('rc down')));
      // An emit after close would surface here as an uncaught StateError.
      await pumpEventQueue();
      expect(states, [const SubscriptionLoading()]);
    });

    test('usage failure still loads the status, usage null', () async {
      when(
        () => usage(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('db down')));
      cubit.loadStatus();
      await pumpEventQueue();
      expect(states.last, const SubscriptionLoaded(_pro));
    });
  });

  group('status updates from RevenueCat', () {
    test('each update reloads usage and emits loaded', () async {
      cubit.loadStatus();
      await pumpEventQueue();
      states.clear();

      when(() => usage(any())).thenAnswer((_) async => Right(_usage(900)));
      updates.add(_basic);
      await pumpEventQueue();
      expect(states, [SubscriptionLoaded(_basic, usageInfo: _usage(900))]);
    });

    test('back-to-back updates emit in arrival order', () async {
      cubit.loadStatus();
      await pumpEventQueue();
      states.clear();

      final replies = <Completer<Either<Failure, UsageInfo>>>[];
      when(() => usage(any())).thenAnswer((_) {
        final c = Completer<Either<Failure, UsageInfo>>();
        replies.add(c);
        return c.future;
      });

      updates
        ..add(_basic)
        ..add(_pro);
      await pumpEventQueue();
      // Serialized: the second usage fetch waits for the first.
      expect(replies, hasLength(1));

      replies[0].complete(Right(_usage(1, tier: SubscriptionTier.basic)));
      await pumpEventQueue();
      expect(replies, hasLength(2));
      replies[1].complete(Right(_usage(2)));
      await pumpEventQueue();

      expect(states, [
        SubscriptionLoaded(
          _basic,
          usageInfo: _usage(1, tier: SubscriptionTier.basic),
        ),
        SubscriptionLoaded(_pro, usageInfo: _usage(2)),
      ]);
    });

    test('a failed usage fetch does not break the chain', () async {
      cubit.loadStatus();
      await pumpEventQueue();
      states.clear();

      when(
        () => usage(any()),
      ).thenAnswer((_) async => const Left(ServerFailure('db down')));
      updates.add(_basic);
      await pumpEventQueue();
      when(() => usage(any())).thenAnswer((_) async => Right(_usage(5)));
      updates.add(_pro);
      await pumpEventQueue();

      expect(states, [
        const SubscriptionLoaded(_basic),
        SubscriptionLoaded(_pro, usageInfo: _usage(5)),
      ]);
    });

    test('loadStatus twice keeps a single listener', () async {
      cubit
        ..loadStatus()
        ..loadStatus();
      await pumpEventQueue();
      states.clear();
      clearInteractions(usage);

      updates.add(_basic);
      await pumpEventQueue();
      expect(states, hasLength(1));
      verify(() => usage(any())).called(1);
    });

    test('no emits after close', () async {
      cubit.loadStatus();
      await pumpEventQueue();
      await cubit.close();
      states.clear();
      clearInteractions(usage);

      updates.add(_basic);
      await pumpEventQueue();
      expect(states, isEmpty);
      verifyNever(() => usage(any()));
    });
  });

  group('restore', () {
    test('loading → loaded with the restored status', () async {
      when(
        () => repo.restorePurchases(),
      ).thenAnswer((_) async => const Right(_basic));
      await cubit.restore();
      expect(states, [
        const SubscriptionLoading(),
        SubscriptionLoaded(_basic, usageInfo: _usage(600)),
      ]);
    });

    test('loading → error on failure', () async {
      when(
        () => repo.restorePurchases(),
      ).thenAnswer((_) async => const Left(PurchaseFailure('network')));
      await cubit.restore();
      expect(states, [
        const SubscriptionLoading(),
        const SubscriptionError('network'),
      ]);
    });

    test('closing mid-restore does not throw', () async {
      final reply = Completer<Either<Failure, SubscriptionStatus>>();
      when(() => repo.restorePurchases()).thenAnswer((_) => reply.future);
      final restoring = cubit.restore();
      await cubit.close();
      reply.complete(const Left(PurchaseFailure('network')));
      await expectLater(restoring, completes);
    });
  });

  group('purchase', () {
    test('success emits loaded and returns success', () async {
      final package = _MockPackage();
      when(
        () => repo.purchasePackage(package),
      ).thenAnswer((_) async => const Right(_pro));
      final outcome = await cubit.purchase(package);
      expect(outcome, isA<PurchaseSuccess>());
      expect(states, [SubscriptionLoaded(_pro, usageInfo: _usage(600))]);
    });

    test('user cancel returns cancelled, state untouched', () async {
      when(
        () => repo.purchasePackage(any()),
      ).thenAnswer((_) async => const Left(PurchaseCancelledFailure()));
      final outcome = await cubit.purchase(_MockPackage());
      expect(outcome, isA<PurchaseCancelled>());
      expect(states, isEmpty);
    });

    for (final failure in [
      const PurchaseFailure('This product is already purchased'),
      const PaymentPendingFailure(),
      const PurchaseNotAllowedFailure(),
    ]) {
      test('${failure.runtimeType} returns error, state untouched', () async {
        when(
          () => repo.purchasePackage(any()),
        ).thenAnswer((_) async => Left(failure));
        final outcome = await cubit.purchase(_MockPackage());
        expect(outcome, isA<PurchaseError>());
        expect((outcome as PurchaseError).failure, failure);
        expect(states, isEmpty);
        verifyNever(() => usage(any()));
      });
    }
  });

  group('loadOfferings', () {
    test('success returns offerings without emitting', () async {
      const offerings = Offerings({});
      when(
        () => repo.getOfferings(),
      ).thenAnswer((_) async => const Right(offerings));
      expect(await cubit.loadOfferings(), offerings);
      expect(states, isEmpty);
    });

    test('failure returns null without emitting', () async {
      when(
        () => repo.getOfferings(),
      ).thenAnswer((_) async => const Left(PurchaseFailure('no offerings')));
      expect(await cubit.loadOfferings(), isNull);
      expect(states, isEmpty);
    });

    test('failure keeps the loaded subscription status', () async {
      cubit.loadStatus();
      await pumpEventQueue();
      when(
        () => repo.getOfferings(),
      ).thenAnswer((_) async => const Left(PurchaseFailure('no offerings')));
      await cubit.loadOfferings();
      expect(cubit.state, SubscriptionLoaded(_pro, usageInfo: _usage(600)));
    });
  });

  test('loaded flags: paid plan vs pro', () {
    expect(
      const SubscriptionLoaded(SubscriptionStatus.inactive).isPaidPlan,
      isFalse,
    );
    expect(
      const SubscriptionLoaded(SubscriptionStatus.inactive).isPro,
      isFalse,
    );
    expect(const SubscriptionLoaded(_basic).isPaidPlan, isTrue);
    expect(const SubscriptionLoaded(_basic).isPro, isFalse);
    expect(const SubscriptionLoaded(_pro).isPaidPlan, isTrue);
    expect(const SubscriptionLoaded(_pro).isPro, isTrue);
  });
}
