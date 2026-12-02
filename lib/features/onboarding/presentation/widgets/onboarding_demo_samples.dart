// Sample meetings for onboarding step 4. Data, not UI strings: they mimic
// what process-audio-note writes (blocks per type from spec-meetings.md),
// so they are kept per language here instead of in ARB.
// People and companies are made up.
import 'package:sample/features/audio_notes/domain/entities/meeting_summary.dart';

typedef OnboardingDemoSample = ({
  String title,
  int durationSeconds,
  MeetingSummary summary,
});

/// The sample for [type] in [languageCode]. `other` shows the work meeting,
/// languages other than ru fall back to en.
OnboardingDemoSample onboardingDemoSample(
  MeetingType type,
  String languageCode,
) {
  final samples = languageCode == 'ru' ? _ru : _en;
  return samples[type] ?? samples[MeetingType.workMeeting]!;
}

const _en = <MeetingType, OnboardingDemoSample>{
  MeetingType.workMeeting: (
    title: 'Weekly product sync',
    durationSeconds: 1455,
    summary: MeetingSummary(
      meetingType: MeetingType.workMeeting,
      summary:
          'Maya, Leo and Priya reviewed the mobile release. The team moved '
          'the launch to Thursday so QA can finish the payment tests. Leo '
          'takes the release notes, Priya the store screenshots.',
      takeaways: [
        'Launch moves to Thursday, no new scope until then',
        'Payment tests are the only blocker',
        'Store screenshots must show the new onboarding',
      ],
      topics: [
        MeetingSection(
          title: 'Release date',
          items: [
            'QA needs two more days for payments',
            'Marketing is fine with Thursday',
          ],
        ),
        MeetingSection(
          title: 'Store listing',
          items: ['Screenshots still show the old home screen'],
        ),
      ],
      blocks: [
        MeetingSection(
          title: 'Decisions',
          items: ['Release on Thursday', 'Feature freeze starts today'],
        ),
        MeetingSection(
          title: 'Tasks',
          items: [
            'Leo — release notes — Wednesday',
            'Priya — store screenshots — Wednesday',
            'Maya — confirm the date with marketing — today',
          ],
        ),
        MeetingSection(
          title: 'Open questions',
          items: ['Do we need a staged rollout on Android?'],
        ),
      ],
    ),
  ),
  MeetingType.clientMeeting: (
    title: 'Discovery call: delivery tracking',
    durationSeconds: 2490,
    summary: MeetingSummary(
      meetingType: MeetingType.clientMeeting,
      summary:
          'Daniel, head of operations at a regional freight company, walked '
          'through how dispatchers track deliveries today. Drivers report by '
          'phone, and customers call support to ask where their order is. He '
          'wants a pilot at one depot before the end of the quarter.',
      takeaways: [
        'Dispatchers lose hours a day on status calls',
        'Customers want a live arrival time, not a tracking number',
        'Pilot at one depot, decision by the end of the quarter',
      ],
      topics: [
        MeetingSection(
          title: 'How it works today',
          items: [
            'Drivers report by phone',
            'Statuses live in a shared spreadsheet',
          ],
        ),
        MeetingSection(
          title: 'Pilot scope',
          items: [
            'One depot, about 40 drivers',
            'Must connect to their routing tool',
          ],
        ),
      ],
      blocks: [
        MeetingSection(
          title: 'Pains and needs',
          items: [
            'Over 200 "where is my order" calls a week',
            'No single view of where the drivers are',
          ],
        ),
        MeetingSection(
          title: 'Quotes',
          items: [
            '"Half of my team\'s day is answering the phone."',
            '"If it doesn\'t work offline, drivers won\'t use it."',
          ],
        ),
        MeetingSection(
          title: 'Next steps',
          items: [
            'Send a pilot proposal by Friday',
            'Daniel shares the routing tool API docs',
            'Demo for the depot manager next week',
          ],
        ),
      ],
    ),
  ),
  MeetingType.pitch: (
    title: 'Seed pitch to an angel investor',
    durationSeconds: 1120,
    summary: MeetingSummary(
      meetingType: MeetingType.pitch,
      summary:
          'Anna pitched the seed round to Michael, an angel who backs B2B '
          'software. He liked the growth with clinics but pushed back on the '
          'sales cycle and pricing. He asked for cohort data and a second '
          'call with the CTO.',
      takeaways: [
        'Growth with clinics is the strongest argument',
        'Sales cycle and pricing raise the most doubts',
        'Interested, but wants numbers before deciding',
      ],
      topics: [
        MeetingSection(
          title: 'Traction',
          items: ['12 paying clinics, three months of growth'],
        ),
        MeetingSection(
          title: 'Business model',
          items: ['Per-seat pricing questioned for small clinics'],
        ),
      ],
      blocks: [
        MeetingSection(
          title: 'Questions and objections',
          items: [
            'Why does a sale take three months?',
            'Will small clinics pay per seat?',
          ],
        ),
        MeetingSection(
          title: 'Audience reaction',
          items: [
            'Engaged during the demo',
            'Skeptical about the go-to-market plan',
          ],
        ),
        MeetingSection(
          title: 'Next steps',
          items: [
            'Send cohort data by Tuesday',
            'Book a call with the CTO next week',
          ],
        ),
      ],
    ),
  ),
};

const _ru = <MeetingType, OnboardingDemoSample>{
  MeetingType.workMeeting: (
    title: 'Еженедельная планёрка по продукту',
    durationSeconds: 1455,
    summary: MeetingSummary(
      meetingType: MeetingType.workMeeting,
      summary:
          'Марина, Олег и Света обсудили мобильный релиз. Запуск перенесли на '
          'четверг, чтобы QA успел проверить оплату. Олег готовит описание '
          'релиза, Света — скриншоты для стора.',
      takeaways: [
        'Запуск в четверг, до него без новых задач',
        'Единственный блокер — тесты оплаты',
        'На скриншотах в сторе нужен новый онбординг',
      ],
      topics: [
        MeetingSection(
          title: 'Дата релиза',
          items: [
            'QA нужно ещё два дня на оплату',
            'Маркетинг согласен на четверг',
          ],
        ),
        MeetingSection(
          title: 'Страница в сторе',
          items: ['На скриншотах всё ещё старый главный экран'],
        ),
      ],
      blocks: [
        MeetingSection(
          title: 'Решения',
          items: ['Релиз в четверг', 'С сегодняшнего дня фича-фриз'],
        ),
        MeetingSection(
          title: 'Задачи',
          items: [
            'Олег — описание релиза — до среды',
            'Света — скриншоты для стора — до среды',
            'Марина — согласовать дату с маркетингом — сегодня',
          ],
        ),
        MeetingSection(
          title: 'Открытые вопросы',
          items: ['Нужен ли поэтапный релиз на Android?'],
        ),
      ],
    ),
  ),
  MeetingType.clientMeeting: (
    title: 'Встреча с клиентом: отслеживание доставок',
    durationSeconds: 2490,
    summary: MeetingSummary(
      meetingType: MeetingType.clientMeeting,
      summary:
          'Денис, руководитель операционного отдела региональной транспортной '
          'компании, рассказал, как диспетчеры сейчас следят за доставками. '
          'Водители отчитываются по телефону, а клиенты звонят в поддержку '
          'узнать, где заказ. Он хочет пилот на одном складе до конца '
          'квартала.',
      takeaways: [
        'Диспетчеры теряют часы в день на звонки о статусах',
        'Клиентам нужно время прибытия вживую, а не трек-номер',
        'Пилот на одном складе, решение до конца квартала',
      ],
      topics: [
        MeetingSection(
          title: 'Как устроено сейчас',
          items: [
            'Водители отчитываются по телефону',
            'Статусы ведут в общей таблице',
          ],
        ),
        MeetingSection(
          title: 'Объём пилота',
          items: [
            'Один склад, около 40 водителей',
            'Нужна связка с их системой маршрутов',
          ],
        ),
      ],
      blocks: [
        MeetingSection(
          title: 'Боли и потребности',
          items: [
            'Больше 200 звонков в неделю «где мой заказ»',
            'Нет общей картины, где сейчас водители',
          ],
        ),
        MeetingSection(
          title: 'Цитаты',
          items: [
            '«Половина дня моей команды уходит на телефон»',
            '«Если не работает без интернета, водители не будут этим '
                'пользоваться»',
          ],
        ),
        MeetingSection(
          title: 'Следующие шаги',
          items: [
            'Отправить предложение по пилоту до пятницы',
            'Денис пришлёт документацию API системы маршрутов',
            'Демо для начальника склада на следующей неделе',
          ],
        ),
      ],
    ),
  ),
  MeetingType.pitch: (
    title: 'Питч посевного раунда бизнес-ангелу',
    durationSeconds: 1120,
    summary: MeetingSummary(
      meetingType: MeetingType.pitch,
      summary:
          'Анна представила посевной раунд Михаилу, бизнес-ангелу, который '
          'вкладывается в B2B-софт. Ему понравился рост среди клиник, но он '
          'усомнился в длине цикла продаж и в цене. Попросил данные по '
          'когортам и второй созвон с CTO.',
      takeaways: [
        'Рост среди клиник — самый сильный аргумент',
        'Больше всего сомнений в цикле продаж и цене',
        'Интерес есть, но до решения нужны цифры',
      ],
      topics: [
        MeetingSection(
          title: 'Рост',
          items: ['12 платящих клиник, рост три месяца подряд'],
        ),
        MeetingSection(
          title: 'Бизнес-модель',
          items: ['Сомнения в оплате за место для маленьких клиник'],
        ),
      ],
      blocks: [
        MeetingSection(
          title: 'Вопросы и возражения',
          items: [
            'Почему продажа занимает три месяца?',
            'Будут ли маленькие клиники платить за каждое место?',
          ],
        ),
        MeetingSection(
          title: 'Реакция слушателей',
          items: [
            'Внимательно слушал демо',
            'Скептически отнёсся к плану выхода на рынок',
          ],
        ),
        MeetingSection(
          title: 'Следующие шаги',
          items: [
            'Отправить данные по когортам до вторника',
            'Назначить созвон с CTO на следующей неделе',
          ],
        ),
      ],
    ),
  ),
};
