import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:sample/core/error/failure.dart';
import 'package:sample/features/subscription/data/datasources/revenuecat_data_source.dart';
import 'package:sample/features/subscription/data/repositories/subscription_repository_impl.dart';
import 'package:sample/features/subscription/domain/entities/subscription_status.dart';

class _MockRc extends Mock implements RevenueCatDataSource {}

class _MockPackage extends Mock implements Package {}

/// Real entitlement ids and precedence; the constructor touches no platform.
final _realRc = RevenueCatDataSource();
final _pro = _realRc.proEntitlementId;
final _basic = _realRc.basicEntitlementId;

EntitlementInfo _ent(
  String id, {
  String product = 'pro_monthly',
  bool willRenew = true,
  String? expires = '2026-05-01T10:00:00Z',
  PeriodType periodType = PeriodType.normal,
  Store store = Store.appStore,
  String? unsubscribed,
  String? billingIssue,
  bool sandbox = false,
}) => EntitlementInfo(
  id,
  true,
  willRenew,
  '2026-04-01T10:00:00Z',
  '2026-01-01T10:00:00Z',
  product,
  sandbox,
  store: store,
  periodType: periodType,
  expirationDate: expires,
  unsubscribeDetectedAt: unsubscribed,
  billingIssueDetectedAt: billingIssue,
);

CustomerInfo _info(List<EntitlementInfo> active, {String? managementUrl}) {
  final map = {for (final e in active) e.identifier: e};
  return CustomerInfo(
    EntitlementInfos(map, map),
    const {},
    const [],
    const [],
    const [],
    '2026-01-01T10:00:00Z',
    'user-1',
    const {},
    '2026-04-02T10:00:00Z',
    managementURL: managementUrl,
  );
}

PlatformException _rcError(PurchasesErrorCode code, {String? message}) =>
    PlatformException(code: '${code.index}', message: message);

void main() {
  late _MockRc rc;
  late SubscriptionRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(_MockPackage());
    registerFallbackValue(_info([]));
  });

  setUp(() {
    rc = _MockRc();
    when(() => rc.proEntitlementId).thenReturn(_pro);
    when(() => rc.basicEntitlementId).thenReturn(_basic);
    when(() => rc.activeEntitlementId(any())).thenAnswer(
      (inv) => _realRc.activeEntitlementId(
        inv.positionalArguments.first as CustomerInfo,
      ),
    );
    repo = SubscriptionRepositoryImpl(dataSource: rc, apiKey: 'key');
  });

  /// Given RC returns [info], When status is read, Then the mapped status.
  Future<SubscriptionStatus> statusFor(CustomerInfo info) async {
    when(() => rc.getCustomerInfo()).thenAnswer((_) async => info);
    final result = await repo.getSubscriptionStatus();
    return result.getOrElse(() => throw StateError('expected Right: $result'));
  }

  group('maps CustomerInfo to SubscriptionStatus', () {
    test('no active entitlement → inactive free', () async {
      final status = await statusFor(_info([]));
      expect(status, SubscriptionStatus.inactive);
      expect(status.tier, SubscriptionTier.free);
    });

    test('basic entitlement → basic tier with all fields', () async {
      final status = await statusFor(
        _info([
          _ent(_basic, product: 'basic_monthly', sandbox: true),
        ], managementUrl: 'https://manage'),
      );
      expect(
        status,
        SubscriptionStatus(
          isActive: true,
          entitlementId: _basic,
          productId: 'basic_monthly',
          expirationDate: DateTime.utc(2026, 5, 1, 10),
          willRenew: true,
          managementUrl: 'https://manage',
          isSandbox: true,
          period: SubscriptionPeriod.monthly,
          store: SubscriptionStore.appStore,
          latestPurchaseDate: DateTime.utc(2026, 4, 1, 10),
          originalPurchaseDate: DateTime.utc(2026, 1, 1, 10),
          tier: SubscriptionTier.basic,
        ),
      );
      expect(status.isCancelled, isFalse);
      expect(status.hasBillingIssue, isFalse);
    });

    test('pro wins over basic when both are active', () async {
      final status = await statusFor(
        _info([_ent(_basic, product: 'basic_monthly'), _ent(_pro)]),
      );
      expect(status.tier, SubscriptionTier.pro);
      expect(status.entitlementId, _pro);
      expect(status.productId, 'pro_monthly');
    });

    test('no expiration date → lifetime, never cancelled', () async {
      final status = await statusFor(
        _info([_ent(_pro, product: 'pro_forever', expires: null)]),
      );
      expect(status.isLifetime, isTrue);
      expect(status.period, SubscriptionPeriod.lifetime);
      expect(status.expirationDate, isNull);

      final noRenew = await statusFor(
        _info([_ent(_pro, expires: null, willRenew: false)]),
      );
      expect(noRenew.isCancelled, isFalse);
    });

    for (final (product, period) in [
      ('pro_monthly', SubscriptionPeriod.monthly),
      ('pro.1month', SubscriptionPeriod.monthly),
      ('PRO_YEARLY', SubscriptionPeriod.yearly),
      ('pro_1year', SubscriptionPeriod.yearly),
      ('pro_annual', SubscriptionPeriod.yearly),
      ('pro_weekly', SubscriptionPeriod.unknown),
    ]) {
      test('period from product id: $product → ${period.name}', () async {
        final status = await statusFor(_info([_ent(_pro, product: product)]));
        expect(status.period, period);
      });
    }

    test('trial and intro offer from period type', () async {
      final trial = await statusFor(
        _info([_ent(_pro, periodType: PeriodType.trial)]),
      );
      expect(trial.isTrial, isTrue);
      expect(trial.isIntroOffer, isFalse);

      final intro = await statusFor(
        _info([_ent(_pro, periodType: PeriodType.intro)]),
      );
      expect(intro.isTrial, isFalse);
      expect(intro.isIntroOffer, isTrue);
    });

    test(
      'cancelled: no renewal, unsubscribe date kept, still active',
      () async {
        final status = await statusFor(
          _info([
            _ent(_pro, willRenew: false, unsubscribed: '2026-04-10T08:00:00Z'),
          ]),
        );
        expect(status.isActive, isTrue);
        expect(status.isCancelled, isTrue);
        expect(status.unsubscribeDetectedAt, DateTime.utc(2026, 4, 10, 8));
      },
    );

    test('billing issue date → hasBillingIssue', () async {
      final status = await statusFor(
        _info([_ent(_pro, billingIssue: '2026-04-20T08:00:00Z')]),
      );
      expect(status.hasBillingIssue, isTrue);
      expect(status.billingIssueDetectedAt, DateTime.utc(2026, 4, 20, 8));
    });

    for (final (store, mapped) in [
      (Store.appStore, SubscriptionStore.appStore),
      (Store.macAppStore, SubscriptionStore.appStore),
      (Store.playStore, SubscriptionStore.playStore),
      (Store.amazon, SubscriptionStore.amazon),
      (Store.stripe, SubscriptionStore.stripe),
      (Store.promotional, SubscriptionStore.promotional),
      (Store.unknownStore, SubscriptionStore.unknown),
    ]) {
      test('store ${store.name} → ${mapped.name}', () async {
        final status = await statusFor(_info([_ent(_pro, store: store)]));
        expect(status.store, mapped);
      });
    }
  });

  group('PlatformException → PurchaseFailure', () {
    for (final (code, failure) in [
      (
        PurchasesErrorCode.purchaseCancelledError,
        const PurchaseCancelledFailure(),
      ),
      (
        PurchasesErrorCode.purchaseNotAllowedError,
        const PurchaseNotAllowedFailure(),
      ),
      (PurchasesErrorCode.paymentPendingError, const PaymentPendingFailure()),
      (
        PurchasesErrorCode.productAlreadyPurchasedError,
        const PurchaseFailure('This product is already purchased'),
      ),
      (
        PurchasesErrorCode.networkError,
        const PurchaseFailure('Network error. Please check your connection'),
      ),
      (
        PurchasesErrorCode.storeProblemError,
        const PurchaseFailure('store said no'),
      ),
    ]) {
      test('purchase: ${code.name}', () async {
        when(
          () => rc.purchasePackage(any()),
        ).thenThrow(_rcError(code, message: 'store said no'));
        // Equatable compares runtimeType too, so subclasses are checked.
        expect(
          await repo.purchasePackage(_MockPackage()),
          Left<Failure, SubscriptionStatus>(failure),
        );
      });
    }

    test('unknown code without message → generic message', () async {
      when(
        () => rc.purchasePackage(any()),
      ).thenThrow(PlatformException(code: '9999'));
      final result = await repo.purchasePackage(_MockPackage());
      expect(
        result,
        const Left<Failure, SubscriptionStatus>(
          PurchaseFailure('An unexpected purchase error occurred'),
        ),
      );
    });

    test('non-platform error → PurchaseFailure with context', () async {
      when(() => rc.purchasePackage(any())).thenThrow(StateError('boom'));
      final result = await repo.purchasePackage(_MockPackage());
      final failure = result.fold((f) => f, (_) => null);
      expect(failure, isA<PurchaseFailure>());
      expect(failure!.message, startsWith('Failed to complete purchase:'));
    });
  });

  group('purchase and restore', () {
    test('purchase success maps the returned CustomerInfo', () async {
      final package = _MockPackage();
      when(
        () => rc.purchasePackage(package),
      ).thenAnswer((_) async => _info([_ent(_pro)]));
      final result = await repo.purchasePackage(package);
      expect(result.fold((_) => null, (s) => s.tier), SubscriptionTier.pro);
      verify(() => rc.purchasePackage(package)).called(1);
    });

    test('restore success maps the restored CustomerInfo', () async {
      when(
        () => rc.restorePurchases(),
      ).thenAnswer((_) async => _info([_ent(_basic, product: 'basic_yearly')]));
      final result = await repo.restorePurchases();
      final status = result.fold((_) => null, (s) => s)!;
      expect(status.tier, SubscriptionTier.basic);
      expect(status.period, SubscriptionPeriod.yearly);
    });

    test('restore with nothing to restore → inactive', () async {
      when(() => rc.restorePurchases()).thenAnswer((_) async => _info([]));
      expect(
        await repo.restorePurchases(),
        const Right<Failure, SubscriptionStatus>(SubscriptionStatus.inactive),
      );
    });

    test('restore network error → mapped failure', () async {
      when(
        () => rc.restorePurchases(),
      ).thenThrow(_rcError(PurchasesErrorCode.networkError));
      expect(
        await repo.restorePurchases(),
        const Left<Failure, SubscriptionStatus>(
          PurchaseFailure('Network error. Please check your connection'),
        ),
      );
    });

    test('restore non-platform error → PurchaseFailure', () async {
      when(() => rc.restorePurchases()).thenThrow(Exception('x'));
      final failure = (await repo.restorePurchases()).fold(
        (f) => f,
        (_) => null,
      );
      expect(failure!.message, startsWith('Failed to restore purchases:'));
    });

    test('status read error → PurchaseFailure', () async {
      when(() => rc.getCustomerInfo()).thenThrow(Exception('x'));
      final failure = (await repo.getSubscriptionStatus()).fold(
        (f) => f,
        (_) => null,
      );
      expect(failure, isA<PurchaseFailure>());
      expect(
        failure!.message,
        startsWith('Failed to get subscription status:'),
      );
    });
  });

  group('offerings', () {
    test('success passes offerings through', () async {
      const offerings = Offerings({});
      when(() => rc.getOfferings()).thenAnswer((_) async => offerings);
      expect(
        await repo.getOfferings(),
        const Right<Failure, Offerings>(offerings),
      );
    });

    test('error → PurchaseFailure', () async {
      when(() => rc.getOfferings()).thenThrow(Exception('x'));
      final failure = (await repo.getOfferings()).fold((f) => f, (_) => null);
      expect(failure!.message, startsWith('Failed to load offerings:'));
    });
  });

  group('logIn / logOut', () {
    test('logIn passes the app user id and returns Right', () async {
      when(() => rc.logIn('user-1')).thenAnswer(
        (_) async => LogInResult(created: false, customerInfo: _info([])),
      );
      expect(await repo.logIn('user-1'), const Right<Failure, void>(null));
      verify(() => rc.logIn('user-1')).called(1);
    });

    test('logIn platform error → mapped failure', () async {
      when(
        () => rc.logIn(any()),
      ).thenThrow(_rcError(PurchasesErrorCode.networkError));
      expect(
        await repo.logIn('user-1'),
        const Left<Failure, void>(
          PurchaseFailure('Network error. Please check your connection'),
        ),
      );
    });

    test('logIn other error → PurchaseFailure', () async {
      when(() => rc.logIn(any())).thenThrow(Exception('x'));
      final failure = (await repo.logIn('u')).fold((f) => f, (_) => null);
      expect(failure!.message, startsWith('Failed to log in to purchases:'));
    });

    test('logOut returns Right', () async {
      when(() => rc.logOut()).thenAnswer((_) async => _info([]));
      expect(await repo.logOut(), const Right<Failure, void>(null));
    });

    test('logOut platform error → mapped failure', () async {
      when(
        () => rc.logOut(),
      ).thenThrow(_rcError(PurchasesErrorCode.unknownError, message: 'nope'));
      expect(
        await repo.logOut(),
        const Left<Failure, void>(PurchaseFailure('nope')),
      );
    });

    test('logOut other error → PurchaseFailure', () async {
      when(() => rc.logOut()).thenThrow(Exception('x'));
      final failure = (await repo.logOut()).fold((f) => f, (_) => null);
      expect(failure!.message, startsWith('Failed to log out of purchases:'));
    });
  });

  group('initialize and watch', () {
    test('initialize configures with the api key and user id', () async {
      when(
        () => rc.configure(any(), appUserId: any(named: 'appUserId')),
      ).thenAnswer((_) async {});
      expect(
        await repo.initialize(appUserId: 'user-1'),
        const Right<Failure, void>(null),
      );
      verify(() => rc.configure('key', appUserId: 'user-1')).called(1);
    });

    test('initialize error → PurchaseFailure', () async {
      when(
        () => rc.configure(any(), appUserId: any(named: 'appUserId')),
      ).thenThrow(Exception('x'));
      final failure = (await repo.initialize()).fold((f) => f, (_) => null);
      expect(failure, isA<PurchaseFailure>());
      expect(failure!.message, startsWith('Failed to initialize purchases:'));
    });

    test('watch maps every CustomerInfo update', () async {
      final updates = StreamController<CustomerInfo>();
      addTearDown(updates.close);
      when(() => rc.customerInfoStream).thenAnswer((_) => updates.stream);

      final tiers = repo.watchSubscriptionStatus().map((s) => s.tier);
      final expectation = expectLater(
        tiers,
        emitsInOrder([SubscriptionTier.free, SubscriptionTier.pro]),
      );
      updates
        ..add(_info([]))
        ..add(_info([_ent(_pro)]));
      await expectation;
    });
  });
}
