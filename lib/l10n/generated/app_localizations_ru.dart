// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Hava Mind';

  @override
  String get signIn => 'Войти через Google';

  @override
  String get signInWithGoogle => 'Войти через Google';

  @override
  String get signInWithApple => 'Войти через Apple';

  @override
  String get signInWithEmail => 'Войти';

  @override
  String get signUp => 'Создать аккаунт';

  @override
  String get signInSubtitle => 'Войдите, чтобы сохранять заметки и анализ.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Пароль';

  @override
  String get orContinueWith => 'или продолжить через';

  @override
  String get checkEmailToConfirm =>
      'Проверьте почту, чтобы подтвердить аккаунт, затем войдите.';

  @override
  String get emailRequired => 'Введите email';

  @override
  String get invalidEmail => 'Введите корректный email';

  @override
  String get passwordRequired => 'Введите пароль';

  @override
  String get passwordTooShort => 'Пароль должен быть не короче 6 символов';

  @override
  String get showPassword => 'Показать пароль';

  @override
  String get hidePassword => 'Скрыть пароль';

  @override
  String get alreadyHaveAccount => 'Уже есть аккаунт? Войти';

  @override
  String get dontHaveAccount => 'Нет аккаунта? Создать';

  @override
  String get home => 'Главная';

  @override
  String get notes => 'Записи';

  @override
  String get favorites => 'Избранное';

  @override
  String get profile => 'Профиль';

  @override
  String get newNote => 'Новая запись';

  @override
  String get record => 'Записать';

  @override
  String get noNotesYet => 'Пока нет заметок';

  @override
  String get noNotesHint => 'Запишите голосовую заметку, и она появится здесь.';

  @override
  String get recordFirstNote => 'Записать первую заметку';

  @override
  String get recentNotes => 'Недавние записи';

  @override
  String notesCount(int count) {
    return '$count записей';
  }

  @override
  String get searchNotes => 'Поиск заметок...';

  @override
  String get searchNotesSemantics => 'Поиск по названию или транскрипту';

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get searchFailed => 'Ошибка поиска';

  @override
  String get searchMatchInTranscript => 'В транскрипте';

  @override
  String searchNNotesPlaceholder(int count) {
    return 'Поиск по $count записям...';
  }

  @override
  String get results => 'Результаты';

  @override
  String found(int count) {
    return '$count найдено';
  }

  @override
  String get noMatchesFound => 'Ничего не найдено';

  @override
  String get noMatchesHint => 'Попробуйте более короткую фразу.';

  @override
  String get voiceMemo => 'Голосовая запись';

  @override
  String get readyToCapture => 'ГОТОВО К ЗАПИСИ';

  @override
  String get recording => 'ЗАПИСЬ';

  @override
  String get paused => 'ПАУЗА';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get editSheetHint => 'Введите текст';

  @override
  String get cancelRecording => 'Отменить запись';

  @override
  String get pauseRecording => 'Пауза';

  @override
  String get resumeRecording => 'Продолжить';

  @override
  String get finishRecording => 'Готово';

  @override
  String get submitForAnalysis => 'Отправить на анализ';

  @override
  String get transcribingAndAnalyzing => 'Транскрибация и анализ...';

  @override
  String get answerQuestion => 'Ответить на вопрос';

  @override
  String get refinePlan => 'Уточнить план';

  @override
  String get reviewRecording => 'ПРОВЕРКА ЗАПИСИ';

  @override
  String get uploading => 'ЗАГРУЗКА...';

  @override
  String get refiningYourPlan => 'УТОЧНЯЕМ ПЛАН...';

  @override
  String get done => 'ГОТОВО';

  @override
  String get limitReached => 'ЛИМИТ ИСЧЕРПАН';

  @override
  String get refine => 'Уточнить';

  @override
  String maxMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Максимум $count минуты',
      many: 'Максимум $count минут',
      few: 'Максимум $count минуты',
      one: 'Максимум $count минута',
    );
    return '$_temp0';
  }

  @override
  String get recordNotificationTitle => 'Идёт запись встречи';

  @override
  String get recordNotificationContent =>
      'Запись продолжается при выключенном экране.';

  @override
  String get recordErrorMicDenied =>
      'Для записи Hava Mind нужен доступ к микрофону.';

  @override
  String get recordErrorMicBlocked =>
      'Доступ к микрофону выключен. Включите его в Настройках → Hava Mind → Микрофон.';

  @override
  String get recordErrorMicBusy =>
      'Микрофон занят другой записью. Сначала завершите её.';

  @override
  String get recordErrorFailed => 'Не получилось записать. Попробуйте ещё раз.';

  @override
  String get recordErrorUploadFailed =>
      'Не удалось загрузить запись. Она сохранена на устройстве: проверьте подключение и повторите.';

  @override
  String get recordErrorProcessingFailed =>
      'Запись загружена, но что-то пошло не так. Проверьте её в списке встреч.';

  @override
  String get recordRetryUpload => 'Повторить загрузку';

  @override
  String get recordDiscard => 'Удалить запись';

  @override
  String get recordLeaveTitle => 'Запись не загружена';

  @override
  String get recordLeaveBody => 'Удалить её и выйти?';

  @override
  String get recordLeaveConfirm => 'Удалить и выйти';

  @override
  String get recordDiscardConfirm => 'Удалить запись? Это нельзя отменить.';

  @override
  String recordMinutesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count мин, затем запись остановится',
      many: 'Осталось $count мин, затем запись остановится',
      few: 'Осталось $count мин, затем запись остановится',
      one: 'Осталась $count мин, затем запись остановится',
    );
    return '$_temp0';
  }

  @override
  String debriefAboutMinutes(int count) {
    return 'Хватит примерно $count минут';
  }

  @override
  String get note => 'Заметка';

  @override
  String get deleteNote => 'Удалить заметку?';

  @override
  String get deleteNoteBody =>
      'Файл и запись будут удалены без восстановления.';

  @override
  String get delete => 'Удалить';

  @override
  String get deleteLocalFile => 'Удалить локальный файл?';

  @override
  String get deleteLocalFileBody =>
      'Аудио будет удалено с устройства. Анализ сохранится.';

  @override
  String get deleteFile => 'Удалить файл';

  @override
  String get summary => 'Обзор';

  @override
  String get analysis => 'Анализ';

  @override
  String get transcript => 'Транскрипт';

  @override
  String get noAnalysisAvailable => 'Анализ недоступен';

  @override
  String get transcriptNotAvailable => 'Транскрипт пока недоступен';

  @override
  String get rawTranscription => 'Транскрипция';

  @override
  String get editSummary => 'Редактировать описание';

  @override
  String get renameNote => 'Переименовать заметку';

  @override
  String get ventureIntelligence => 'Аналитика';

  @override
  String get marketPotential => 'Рыночный потенциал';

  @override
  String get technicalComplexity => 'Техническая сложность';

  @override
  String get localAudioSaved => 'Локальный аудиофайл сохранён на устройстве';

  @override
  String get audioNotAvailable => 'Аудиофайл недоступен';

  @override
  String get playbackError => 'Ошибка воспроизведения';

  @override
  String get copyToClipboard => 'Скопировать в буфер';

  @override
  String get share => 'Поделиться';

  @override
  String get copiedToClipboard => 'Скопировано в буфер';

  @override
  String get startingProcessing => 'Запуск обработки...';

  @override
  String get processingWait =>
      'Это может занять пару минут.\nСтраница обновится автоматически.';

  @override
  String get processingFailed => 'Обработка не удалась';

  @override
  String get retryHint =>
      'Попробуйте повторить — возможно, это временная проблема.';

  @override
  String get retryProcessing => 'Повторить обработку';

  @override
  String get followUpQuestions => 'ДОПОЛНИТЕЛЬНЫЕ ВОПРОСЫ';

  @override
  String get noData => 'Недостаточно данных';

  @override
  String get edit => 'Редактировать';

  @override
  String get theProblem => 'ПРОБЛЕМА';

  @override
  String get theSolution => 'РЕШЕНИЕ';

  @override
  String get targetAudience => 'ЦЕЛЕВАЯ АУДИТОРИЯ';

  @override
  String get businessModel => 'БИЗНЕС-МОДЕЛЬ';

  @override
  String get keyMetrics => 'КЛЮЧЕВЫЕ МЕТРИКИ';

  @override
  String get advantages => 'ПРЕИМУЩЕСТВА';

  @override
  String get risksAndGaps => 'РИСКИ И ПРОБЕЛЫ';

  @override
  String get preferences => 'НАСТРОЙКИ';

  @override
  String get appearance => 'Оформление';

  @override
  String get lightTheme => 'Светлая тема';

  @override
  String get darkTheme => 'Тёмная тема';

  @override
  String get light => 'Светлая';

  @override
  String get dark => 'Тёмная';

  @override
  String get themeModeSystem => 'Как в системе';

  @override
  String get notifications => 'Уведомления';

  @override
  String get smartAlertsOnly => 'Только важные уведомления';

  @override
  String get disabled => 'Отключено';

  @override
  String get language => 'Язык';

  @override
  String get englishUs => 'English (US)';

  @override
  String get logOut => 'Выйти';

  @override
  String get profileSubscriptionSection => 'ПОДПИСКА';

  @override
  String get profileLegalSection => 'ПРАВОВАЯ ИНФОРМАЦИЯ';

  @override
  String get profilePrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get profileTermsOfService => 'Условия использования';

  @override
  String get profileInvalidLink => 'Некорректная ссылка';

  @override
  String get profileCouldNotOpenLink => 'Не удалось открыть ссылку';

  @override
  String get profileDeleteAccount => 'Удалить аккаунт';

  @override
  String get profileDeleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get profileDeleteAccountBody =>
      'Аккаунт и все ваши заметки, транскрипты и анализы будут удалены навсегда. Это действие нельзя отменить.';

  @override
  String profileDeleteAccountFailed(String message) {
    return 'Не удалось удалить аккаунт: $message';
  }

  @override
  String get noFavoritesYet => 'Нет избранных';

  @override
  String get noFavoritesHint =>
      'Нажмите сердечко на заметке, чтобы добавить сюда.';

  @override
  String get retry => 'Повторить';

  @override
  String get today => 'СЕГОДНЯ';

  @override
  String get yesterday => 'ВЧЕРА';

  @override
  String get thisWeek => 'НА ЭТОЙ НЕДЕЛЕ';

  @override
  String get earlier => 'РАНЕЕ';

  @override
  String get goodMorning => 'Доброе утро';

  @override
  String get goodAfternoon => 'Добрый день';

  @override
  String get goodEvening => 'Добрый вечер';

  @override
  String get total => 'Всего';

  @override
  String get ready => 'Готово';

  @override
  String get processing => 'Обработка';

  @override
  String get statusDraft => 'Черновик';

  @override
  String get statusUploaded => 'Загружено';

  @override
  String get statusTranscribing => 'Транскрибация...';

  @override
  String get statusAnalyzing => 'AI-анализ...';

  @override
  String get statusReady => 'Готово';

  @override
  String get statusFailed => 'Ошибка';

  @override
  String get addTag => 'Добавить тег';

  @override
  String get notesFavoriteAdd => 'Добавить в избранное';

  @override
  String get notesFavoriteRemove => 'Убрать из избранного';

  @override
  String get paywallTitle => 'Каждая встреча в короткой сводке';

  @override
  String get paywallSubtitle =>
      'Запишите встречу, и сразу после неё получите сводку, главные выводы и следующие шаги, готовые к отправке.';

  @override
  String get paywallLimitReachedTitle => 'Минуты на этот месяц закончились';

  @override
  String get paywallLimitReachedSubtitle =>
      'Перейдите на тариф выше, чтобы записывать встречи дальше. Готовые сводки останутся с вами.';

  @override
  String get paywallEverythingYouGet => 'Что вы получаете';

  @override
  String get paywallTierFree => 'Free';

  @override
  String get paywallTierBasic => 'Basic';

  @override
  String get paywallTierPro => 'Pro';

  @override
  String get paywallTagFree => 'Попробовать на паре встреч.';

  @override
  String get paywallTagBasic => 'Для нескольких встреч в неделю.';

  @override
  String get paywallTagPro => 'Для плотного календаря.';

  @override
  String get paywallBillingMonthly => 'Месяц';

  @override
  String get paywallBillingAnnual => 'Год';

  @override
  String paywallSavePercent(int percent) {
    return 'Экономия $percent%';
  }

  @override
  String get paywallPerYear => '/ год';

  @override
  String get paywallPerMonth => '/ месяц';

  @override
  String paywallStartFor(String price) {
    return 'Начать за $price';
  }

  @override
  String get paywallContinue => 'Продолжить';

  @override
  String get paywallCurrent => 'ТЕКУЩИЙ';

  @override
  String get paywallRestore => 'Восстановить покупки';

  @override
  String get paywallTermsLine =>
      'Подписка продлевается автоматически. Отменить можно в настройках аккаунта.';

  @override
  String get paywallCouldNotLoad =>
      'Не удалось загрузить тарифы. Попробуйте снова.';

  @override
  String get paywallTryAgain => 'Попробовать снова';

  @override
  String get paywallNoActivePurchases =>
      'Нет активных покупок для восстановления.';

  @override
  String get paywallBadge => 'HAVA MIND PRO';

  @override
  String get paywallPriceFree => 'Бесплатно';

  @override
  String get paywallPurchaseFailed =>
      'Не удалось оформить покупку. Попробуйте ещё раз.';

  @override
  String get paywallPaymentPending =>
      'Платёж ожидает подтверждения. Тариф откроется, как только он пройдёт.';

  @override
  String get paywallPurchaseNotAllowed =>
      'Покупки на этом устройстве запрещены.';

  @override
  String paywallHoursPerMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа встреч в месяц',
      many: '$count часов встреч в месяц',
      few: '$count часа встреч в месяц',
      one: '$count час встреч в месяц',
    );
    return '$_temp0';
  }

  @override
  String get paywallValueSummaryTitle => 'Сводка сразу после встречи';

  @override
  String get paywallValueSummaryBody =>
      'Кто, о чём и чем закончилось, плюс главные выводы.';

  @override
  String get paywallValueActionsTitle => 'Решения и следующие шаги';

  @override
  String get paywallValueActionsBody =>
      'Задачи, открытые вопросы и возражения, в зависимости от типа встречи.';

  @override
  String paywallValueLongTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'До $count минуты',
      many: 'До $count минут',
      few: 'До $count минут',
      one: 'До $count минуты',
    );
    return '$_temp0';
  }

  @override
  String get paywallValueLongBody =>
      'Запись идёт, даже когда экран погас или приложение свёрнуто.';

  @override
  String get paywallValueShareTitle => 'Поделиться в одно касание';

  @override
  String get paywallValueShareBody =>
      'Отправьте сводку команде текстом в чат, почту или заметки.';

  @override
  String get paywallFeatureSummary => 'Сводка, выводы и следующие шаги';

  @override
  String get paywallFeatureShare => 'Отправка текстом';

  @override
  String get paywallFeatureEverythingFree => 'Всё из Free';

  @override
  String get paywallFeatureEverythingBasic => 'Всё из Basic';

  @override
  String get subscriptionStatusActive => 'Активна';

  @override
  String get subscriptionStatusTrial => 'Пробный период';

  @override
  String get subscriptionStatusCancelled => 'Отменена';

  @override
  String get subscriptionStatusBillingIssue => 'Проблема с оплатой';

  @override
  String get subscriptionBilledMonthly => 'Оплата раз в месяц';

  @override
  String get subscriptionBilledYearly => 'Оплата раз в год';

  @override
  String get subscriptionLifetime => 'Бессрочный доступ';

  @override
  String get subscriptionBannerBillingIssue =>
      'Возникла проблема с оплатой. Обновите способ оплаты, чтобы сохранить тариф.';

  @override
  String subscriptionBannerAccessUntil(String date) {
    return 'Подписка отменена. Доступ до $date.';
  }

  @override
  String get subscriptionBannerCancelled => 'Подписка отменена.';

  @override
  String subscriptionBannerTrialEnds(String date) {
    return 'Пробный период закончится $date.';
  }

  @override
  String get subscriptionBannerTrialActive => 'Идёт пробный период.';

  @override
  String subscriptionRenewsOn(String date) {
    return 'Продление $date';
  }

  @override
  String get subscriptionDetails => 'Детали подписки';

  @override
  String get subscriptionManage => 'Управление подпиской';

  @override
  String get subscriptionResubscribe => 'Возобновить или получить помощь';

  @override
  String get subscriptionFreeSubtitle =>
      'Больше времени записи на платном тарифе';

  @override
  String get subscriptionUpgrade => 'Перейти на Pro';

  @override
  String get subscriptionLoadError => 'Не удалось загрузить подписку.';

  @override
  String get subscriptionYourAccount => 'Ваш аккаунт';

  @override
  String subscriptionMemberSince(String date) {
    return 'Аккаунт создан: $date';
  }

  @override
  String get subscriptionQuotaTitle => 'Квота записи';

  @override
  String subscriptionUsageOf(int used, int limit) {
    return '$used из $limit мин';
  }

  @override
  String subscriptionMinutesLeft(int count) {
    return 'Осталось $count мин';
  }

  @override
  String get subscriptionRingMinLeft => 'мин осталось';

  @override
  String get subscriptionUsageLabel => 'Использовано';

  @override
  String subscriptionQuotaPeriod(String range) {
    return 'Учитывается расшифрованное аудио за текущий период ($range).';
  }

  @override
  String get subscriptionQuotaExhausted =>
      'Квота на этот период исчерпана. Перейдите на тариф выше, чтобы записывать больше.';

  @override
  String subscriptionUsageRemaining(String tier, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$tier · осталось $count минуты в этом периоде',
      many: '$tier · осталось $count минут в этом периоде',
      few: '$tier · осталось $count минуты в этом периоде',
      one: '$tier · осталась $count минута в этом периоде',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionChangePlan => 'Сменить тариф';

  @override
  String get subscriptionChangePlanSubtitle =>
      'Сравнить тарифы и периоды оплаты';

  @override
  String get subscriptionManageSubtitle =>
      'Отменить, обновить оплату или получить помощь';

  @override
  String get subscriptionManageSubtitleCancelled =>
      'Возобновить или обновить оплату';

  @override
  String get subscriptionSection => 'Подписка';

  @override
  String get subscriptionNextRenewal => 'Следующее продление';

  @override
  String get subscriptionExpires => 'Действует до';

  @override
  String get subscriptionDuration => 'Срок';

  @override
  String get subscriptionForever => 'Бессрочно';

  @override
  String get subscriptionSince => 'Подписка с';

  @override
  String get subscriptionPurchasedVia => 'Куплено через';

  @override
  String get subscriptionStoreWeb => 'Веб';

  @override
  String get subscriptionStorePromotional => 'Промо';

  @override
  String get subscriptionPeriod => 'Период';

  @override
  String get subscriptionFreeTrial => 'Пробный период';

  @override
  String get subscriptionIntroOffer => 'Вводное предложение';

  @override
  String get subscriptionEnvironment => 'Среда';

  @override
  String get subscriptionSandbox => 'Песочница (тест)';

  @override
  String get subscriptionCenterTitle => 'Подписка и оплата';

  @override
  String get subscriptionCenterSubtitle => 'Тарифы, платежи и продления';

  @override
  String get subscriptionCenterIntro =>
      'Управляйте тарифом, решайте проблемы с оплатой или обратитесь за помощью. Некоторые изменения проходят через App Store или Google Play и занимают несколько минут.';

  @override
  String get planGapsTitle => 'ЗАПОЛНИТЕ ПРОБЕЛЫ';

  @override
  String get planGapsHint =>
      'В этих разделах не хватает деталей. Нажмите на микрофон и ответьте короткой голосовой заметкой.';

  @override
  String get planReadinessTitle => 'ГОТОВНОСТЬ ПЛАНА';

  @override
  String planReadinessPercent(int percent) {
    return '$percent%';
  }

  @override
  String planReadinessSections(int completed, int total) {
    return '$completed из $total разделов';
  }

  @override
  String get planReadinessComplete => 'Все ключевые разделы заполнены.';

  @override
  String get planReadinessHint =>
      'Запишите короткие дополнения, чтобы усилить слабые разделы.';

  @override
  String get answerByVoice => 'Ответить голосом';

  @override
  String get planGapAskProblem =>
      'Какую ключевую проблему вы решаете и кто от неё страдает больше всего?';

  @override
  String get planGapAskSolution =>
      'Как ваш продукт решает эту проблему и чем отличается от альтернатив?';

  @override
  String get planGapAskTargetAudience =>
      'Кто ваш идеальный клиент или ранний последователь?';

  @override
  String get planGapAskBusinessModel =>
      'Как вы будете зарабатывать — цена, модель или источники дохода?';

  @override
  String get planGapAskKeyMetrics =>
      'Какие метрики покажут, что вы движетесь в правильном направлении?';

  @override
  String get planGapAskAdvantages =>
      'В чём ваше нечестное преимущество или отличие от конкурентов?';

  @override
  String get planGapAskRisksGaps =>
      'Какие главные риски или пробелы в плане прямо сейчас?';

  @override
  String get planGapAskShortSummary =>
      'Кратко опишите стартап за одну минуту — elevator pitch.';

  @override
  String get planGapAskStartupTitle =>
      'Как бы вы назвали этот стартап или продукт?';

  @override
  String get continueRecording => 'Продолжить запись';

  @override
  String get founderPitchGuideTitle => 'Гид для питча';

  @override
  String get founderPitchGuideSubtitle =>
      'Говорите свободно — раскройте эти темы, и мы превратим заметку в структурированный план.';

  @override
  String get hideGuide => 'Скрыть подсказки';

  @override
  String get recordingGuideShowAllTopics => 'Показать все темы';

  @override
  String get recordingGuideShowLess => 'Свернуть';

  @override
  String tryCoveringTitle(String title) {
    return 'Попробуйте раскрыть: $title';
  }

  @override
  String get founderPromptProblemTitle => 'Проблема';

  @override
  String get founderPromptProblemHint => 'Какую боль вы решаете и для кого?';

  @override
  String get founderPromptAudienceTitle => 'Аудитория';

  @override
  String get founderPromptAudienceHint =>
      'Кто ваш идеальный клиент или ранний пользователь?';

  @override
  String get founderPromptSolutionTitle => 'Решение';

  @override
  String get founderPromptSolutionHint => 'Как продукт решает проблему иначе?';

  @override
  String get founderPromptMonetizationTitle => 'Монетизация';

  @override
  String get founderPromptMonetizationHint =>
      'Как будете зарабатывать — цена или модель?';

  @override
  String get founderPromptTractionTitle => 'Движение и следующие шаги';

  @override
  String get founderPromptTractionHint =>
      'Что уже пробовали и какой ближайший шаг?';

  @override
  String get recordingTemplateFounderPitch => 'Питч';

  @override
  String get recordingTemplateCustomerDiscovery => 'Customer discovery';

  @override
  String get recordingTemplateInvestorUpdate => 'Апдейт инвесторам';

  @override
  String get recordingOnboardingTitle => 'Перед записью';

  @override
  String get recordingOnboardingSubtitle =>
      'Выберите шаблон и пробегитесь по подсказкам — так заметка получится структурированной.';

  @override
  String get recordingOnboardingTemplateLabel => 'Тип записи';

  @override
  String get recordingOnboardingContinue => 'Перейти к записи';

  @override
  String get recordingOnboardingSkip => 'Пропустить';

  @override
  String get customerDiscoveryGuideTitle => 'Гид customer discovery';

  @override
  String get customerDiscoveryGuideSubtitle =>
      'Дебриф только что закончившегося разговора — хватит примерно двух минут. Обновим, что изменилось и с кем говорить дальше.';

  @override
  String get customerDiscoveryPromptWorkflowTitle => 'Ход интервью';

  @override
  String get customerDiscoveryPromptWorkflowHint =>
      'С кем говорили и что спрашивали?';

  @override
  String get customerDiscoveryPromptPainTitle => 'Боль и срочность';

  @override
  String get customerDiscoveryPromptPainHint =>
      'Какая проблема всплыла и насколько она острая сейчас?';

  @override
  String get customerDiscoveryPromptSubjectTitle => 'С кем говорили';

  @override
  String get customerDiscoveryPromptSubjectHint =>
      'Роль, сегмент или тип компании собеседника.';

  @override
  String get customerDiscoveryPromptInsightTitle => 'Ключевой инсайт';

  @override
  String get customerDiscoveryPromptInsightHint =>
      'Что удивило или изменило ваше понимание?';

  @override
  String get customerDiscoveryPromptNextTitle => 'Следующие интервью';

  @override
  String get customerDiscoveryPromptNextHint =>
      'С кем ещё поговорить и что проверить дальше?';

  @override
  String get investorUpdateGuideTitle => 'Гид для апдейта';

  @override
  String get investorUpdateGuideSubtitle =>
      'Честно опишите прогресс — мы оформим апдейт с метриками и запросом.';

  @override
  String get investorUpdatePromptHighlightsTitle => 'Главное';

  @override
  String get investorUpdatePromptHighlightsHint =>
      'Что вышло, закрылось или сдвинуло метрики за период?';

  @override
  String get investorUpdatePromptMetricsTitle => 'Метрики';

  @override
  String get investorUpdatePromptMetricsHint =>
      'Выручка, пользователи, рост, burn — цифры, которыми можно делиться.';

  @override
  String get investorUpdatePromptProductTitle => 'Продукт';

  @override
  String get investorUpdatePromptProductHint =>
      'Что изменилось в продукте или на roadmap?';

  @override
  String get investorUpdatePromptChallengesTitle => 'Сложности';

  @override
  String get investorUpdatePromptChallengesHint =>
      'Блокеры, промахи или риски, о которых стоит знать инвесторам.';

  @override
  String get investorUpdatePromptAskTitle => 'Запрос';

  @override
  String get investorUpdatePromptAskHint =>
      'Какая помощь, интро или решение нужны от инвесторов?';

  @override
  String get exportPlan => 'Экспорт плана…';

  @override
  String get exportPlanSubtitle =>
      'Скопируйте или отправьте оформленную версию анализа.';

  @override
  String get exportOnePager => 'One-pager';

  @override
  String get exportOnePagerHint => 'Markdown для документов или Notion.';

  @override
  String get exportPitchBullets => 'Пitch-буллеты';

  @override
  String get exportPitchBulletsHint =>
      'Короткий список для деков или сообщений.';

  @override
  String get exportEmailIntro => 'Email-интро';

  @override
  String get exportEmailIntroHint => 'Тёплый абзац для письма.';

  @override
  String get versionHistory => 'История версий';

  @override
  String get noVersionHistory => 'История версий пока пуста';

  @override
  String versionRound(int round) {
    return 'Раунд $round';
  }

  @override
  String get versionCurrent => 'ТЕКУЩАЯ';

  @override
  String versionRestoredFromRound(int round) {
    return 'Восстановлено из раунда $round';
  }

  @override
  String get versionChangesTitle => 'Что изменилось';

  @override
  String get versionFieldUpdated => 'Обновлено';

  @override
  String get versionFieldNew => 'Новое';

  @override
  String get versionFieldBefore => 'Было';

  @override
  String get versionFieldAfter => 'Стало';

  @override
  String get versionRestoreTitle => 'Восстановить версию?';

  @override
  String versionRestoreMessage(int round) {
    return 'Будет создана новая версия на основе раунда $round. История не удалится.';
  }

  @override
  String get restore => 'Восстановить';

  @override
  String get makeCurrentVersion => 'Сделать текущей версией';

  @override
  String get restoring => 'Восстановление…';

  @override
  String get planFieldStartupTitle => 'НАЗВАНИЕ СТАРТАПА';

  @override
  String get planFieldSummary => 'РЕЗЮМЕ';

  @override
  String get flowRecordingTitle => 'Запись встречи';

  @override
  String get flowGetSummary => 'Получить итоги';

  @override
  String get flowEmptyTitle => 'Здесь будут ваши встречи';

  @override
  String get flowEmptySubtitle =>
      'Запишите встречу — через минуту получите короткий итог с главными выводами, который удобно переслать.';

  @override
  String get flowEmptyTranscriptTitle => 'Автоматическая расшифровка';

  @override
  String get flowEmptyTranscriptSubtitle =>
      'Речь превращается в текст, по которому можно искать.';

  @override
  String get flowEmptySummaryTitle => 'Итоги встречи';

  @override
  String get flowEmptySummarySubtitle => 'Главные выводы и о чём говорили.';

  @override
  String get flowEmptyFavoritesTitle => 'Избранное';

  @override
  String get flowEmptyFavoritesSubtitle =>
      'Закрепляйте встречи, к которым вернётесь.';

  @override
  String get meetingNewTag => 'Новый тег';

  @override
  String get meetingTagNameHint => 'Название тега';

  @override
  String get meetingCreateTag => 'Создать';

  @override
  String get meetingTitleHint => 'Название';

  @override
  String meetingEditField(String field) {
    return 'Изменить: $field';
  }

  @override
  String get meetingTypeWorkMeeting => 'Рабочая встреча';

  @override
  String get meetingTypePitch => 'Питч';

  @override
  String get meetingTypeClientMeeting => 'Встреча с клиентом';

  @override
  String get meetingTypeOther => 'Другое';

  @override
  String get meetingChangeType => 'Тип встречи';

  @override
  String get meetingChangeTypeHint => 'Сводка пересоберётся по расшифровке.';

  @override
  String get meetingSummary => 'Кратко';

  @override
  String get meetingTakeaways => 'Выводы';

  @override
  String get meetingTopics => 'О чём говорили';

  @override
  String get meetingTranscript => 'Расшифровка';
}
