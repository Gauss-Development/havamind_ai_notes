// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hava Mind';

  @override
  String get signIn => 'Sign in with Google';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get signInWithApple => 'Sign in with Apple';

  @override
  String get signInWithEmail => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signInSubtitle => 'Sign in to save your notes and analysis.';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get checkEmailToConfirm =>
      'Check your email to confirm your account, then sign in.';

  @override
  String get emailRequired => 'Enter your email';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get alreadyHaveAccount => 'Already have an account? Sign in';

  @override
  String get dontHaveAccount => 'Don\'t have an account? Create one';

  @override
  String get home => 'Home';

  @override
  String get notes => 'Notes';

  @override
  String get favorites => 'Favorites';

  @override
  String get profile => 'Profile';

  @override
  String get newNote => 'New Note';

  @override
  String get record => 'Record';

  @override
  String get noNotesYet => 'No notes yet';

  @override
  String get noNotesHint => 'Record a voice note and it will appear here.';

  @override
  String get recordFirstNote => 'Record your first note';

  @override
  String get recentNotes => 'Recent Notes';

  @override
  String notesCount(int count) {
    return '$count notes';
  }

  @override
  String get searchNotes => 'Search meetings...';

  @override
  String get searchNotesSemantics => 'Search notes by title or transcript';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get searchFailed => 'Search failed';

  @override
  String get searchMatchInTranscript => 'In transcript';

  @override
  String searchNNotesPlaceholder(int count) {
    return 'Search meetings ($count)...';
  }

  @override
  String get results => 'Results';

  @override
  String found(int count) {
    return '$count found';
  }

  @override
  String get noMatchesFound => 'No matches found';

  @override
  String get noMatchesHint => 'Try a shorter phrase or check spelling.';

  @override
  String get voiceMemo => 'Voice Memo';

  @override
  String get readyToCapture => 'READY TO CAPTURE';

  @override
  String get recording => 'RECORDING';

  @override
  String get paused => 'PAUSED';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get editSheetHint => 'Enter text';

  @override
  String get cancelRecording => 'Cancel recording';

  @override
  String get pauseRecording => 'Pause';

  @override
  String get resumeRecording => 'Resume';

  @override
  String get finishRecording => 'Done';

  @override
  String get submitForAnalysis => 'Submit for analysis';

  @override
  String get transcribingAndAnalyzing => 'Transcribing & analyzing...';

  @override
  String get answerQuestion => 'Answer question';

  @override
  String get refinePlan => 'Refine plan';

  @override
  String get reviewRecording => 'REVIEW RECORDING';

  @override
  String get uploading => 'UPLOADING...';

  @override
  String get refiningYourPlan => 'REFINING YOUR PLAN...';

  @override
  String get done => 'DONE';

  @override
  String get limitReached => 'LIMIT REACHED';

  @override
  String get refine => 'Refine';

  @override
  String maxMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Max $count minutes',
      one: 'Max $count minute',
    );
    return '$_temp0';
  }

  @override
  String get recordNotificationTitle => 'Recording a meeting';

  @override
  String get recordNotificationContent =>
      'Recording continues while the screen is off.';

  @override
  String get recordErrorMicDenied =>
      'Hava Mind needs microphone access to record.';

  @override
  String get recordErrorMicBlocked =>
      'Microphone access is off. Turn it on in Settings → Hava Mind → Microphone.';

  @override
  String get recordErrorMicBusy =>
      'The microphone is busy with another recording. Finish it first.';

  @override
  String get recordErrorFailed =>
      'Something went wrong with the recording. Try again.';

  @override
  String get recordErrorUploadFailed =>
      'Couldn\'t upload the recording. It\'s saved on this device: check your connection and retry.';

  @override
  String get recordErrorProcessingFailed =>
      'The recording is uploaded, but something went wrong. Check it in your meetings list.';

  @override
  String get recordRetryUpload => 'Retry upload';

  @override
  String get recordDiscard => 'Delete recording';

  @override
  String get recordLeaveTitle => 'Recording not uploaded';

  @override
  String get recordLeaveBody => 'Delete it and leave?';

  @override
  String get recordLeaveConfirm => 'Delete and leave';

  @override
  String debriefAboutMinutes(int count) {
    return 'About $count minutes is enough';
  }

  @override
  String get note => 'Note';

  @override
  String get deleteNote => 'Delete note?';

  @override
  String get deleteNoteBody =>
      'The file and record will be permanently deleted.';

  @override
  String get delete => 'Delete';

  @override
  String get deleteLocalFile => 'Delete local file?';

  @override
  String get deleteLocalFileBody =>
      'The audio will be removed from this device. The analysis will remain.';

  @override
  String get deleteFile => 'Delete file';

  @override
  String get summary => 'Summary';

  @override
  String get analysis => 'Analysis';

  @override
  String get transcript => 'Transcript';

  @override
  String get noAnalysisAvailable => 'No analysis available';

  @override
  String get transcriptNotAvailable => 'Transcript not available yet';

  @override
  String get rawTranscription => 'Raw Transcription';

  @override
  String get editSummary => 'Edit summary';

  @override
  String get renameNote => 'Rename note';

  @override
  String get ventureIntelligence => 'Venture Intelligence';

  @override
  String get marketPotential => 'Market Potential';

  @override
  String get technicalComplexity => 'Technical Complexity';

  @override
  String get localAudioSaved => 'Local audio file saved on device';

  @override
  String get audioNotAvailable => 'Audio file not available';

  @override
  String get playbackError => 'Playback error';

  @override
  String get copyToClipboard => 'Copy to clipboard';

  @override
  String get share => 'Share';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get startingProcessing => 'Starting processing...';

  @override
  String get processingWait =>
      'This may take a couple of minutes.\nThe page will refresh automatically.';

  @override
  String get processingFailed => 'Processing failed';

  @override
  String get retryHint => 'Try again — this might be a temporary issue.';

  @override
  String get retryProcessing => 'Retry processing';

  @override
  String get followUpQuestions => 'FOLLOW-UP QUESTIONS';

  @override
  String get noData => 'No data available';

  @override
  String get edit => 'Edit';

  @override
  String get theProblem => 'THE PROBLEM';

  @override
  String get theSolution => 'THE SOLUTION';

  @override
  String get targetAudience => 'TARGET AUDIENCE';

  @override
  String get businessModel => 'BUSINESS MODEL';

  @override
  String get keyMetrics => 'KEY METRICS';

  @override
  String get advantages => 'ADVANTAGES';

  @override
  String get risksAndGaps => 'RISKS & GAPS';

  @override
  String get preferences => 'PREFERENCES';

  @override
  String get appearance => 'Appearance';

  @override
  String get lightTheme => 'Light theme';

  @override
  String get darkTheme => 'Dark theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get themeModeSystem => 'System';

  @override
  String get notifications => 'Notifications';

  @override
  String get smartAlertsOnly => 'Smart alerts only';

  @override
  String get disabled => 'Disabled';

  @override
  String get language => 'Language';

  @override
  String get englishUs => 'English (US)';

  @override
  String get logOut => 'Log Out';

  @override
  String get profileSubscriptionSection => 'SUBSCRIPTION';

  @override
  String get profileLegalSection => 'LEGAL';

  @override
  String get profilePrivacyPolicy => 'Privacy Policy';

  @override
  String get profileTermsOfService => 'Terms of Service';

  @override
  String get profileInvalidLink => 'Invalid link';

  @override
  String get profileCouldNotOpenLink => 'Could not open link';

  @override
  String get profileDeleteAccount => 'Delete Account';

  @override
  String get profileDeleteAccountTitle => 'Delete account?';

  @override
  String get profileDeleteAccountBody =>
      'This permanently deletes your account and all your notes, transcripts and analyses. This cannot be undone.';

  @override
  String profileDeleteAccountFailed(String message) {
    return 'Could not delete account: $message';
  }

  @override
  String get noFavoritesYet => 'No favorites yet';

  @override
  String get noFavoritesHint =>
      'Tap the heart icon on any note to save it here.';

  @override
  String get retry => 'Retry';

  @override
  String get today => 'TODAY';

  @override
  String get yesterday => 'YESTERDAY';

  @override
  String get thisWeek => 'THIS WEEK';

  @override
  String get earlier => 'EARLIER';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get total => 'Total';

  @override
  String get ready => 'Ready';

  @override
  String get processing => 'Processing';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusUploaded => 'Uploaded';

  @override
  String get statusTranscribing => 'Transcribing...';

  @override
  String get statusAnalyzing => 'Analyzing...';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusFailed => 'Failed';

  @override
  String get addTag => 'Add tag';

  @override
  String get notesFavoriteAdd => 'Add to favorites';

  @override
  String get notesFavoriteRemove => 'Remove from favorites';

  @override
  String get notesScreenTitle => 'Meetings';

  @override
  String get notesFilterAll => 'All';

  @override
  String get notesFilterEmptyTitle => 'No meetings match these filters';

  @override
  String get notesFilterEmptyHint =>
      'Try another type or tag, or show everything.';

  @override
  String get notesFilterReset => 'Show all';

  @override
  String get notesSummaryUnavailable => 'Summary unavailable for this meeting.';

  @override
  String get notesBack => 'Back';

  @override
  String get paywallTitle => 'Every meeting, summed up';

  @override
  String get paywallSubtitle =>
      'Record the meeting. Right after it ends you get the summary, key takeaways and next steps, ready to share.';

  @override
  String get paywallLimitReachedTitle => 'You\'ve used this month\'s minutes';

  @override
  String get paywallLimitReachedSubtitle =>
      'Upgrade to keep recording meetings. Your summaries stay with you.';

  @override
  String get paywallEverythingYouGet => 'Everything you get';

  @override
  String get paywallTierFree => 'Free';

  @override
  String get paywallTierBasic => 'Basic';

  @override
  String get paywallTierPro => 'Pro';

  @override
  String get paywallTagFree => 'Try it on a couple of meetings.';

  @override
  String get paywallTagBasic => 'For a few meetings a week.';

  @override
  String get paywallTagPro => 'For a busy calendar.';

  @override
  String get paywallBillingMonthly => 'Monthly';

  @override
  String get paywallBillingAnnual => 'Annual';

  @override
  String paywallSavePercent(int percent) {
    return 'Save $percent%';
  }

  @override
  String get paywallPerYear => '/ year';

  @override
  String get paywallPerMonth => '/ month';

  @override
  String paywallStartFor(String price) {
    return 'Start with $price';
  }

  @override
  String get paywallContinue => 'Continue';

  @override
  String get paywallCurrent => 'CURRENT';

  @override
  String get paywallRestore => 'Restore purchases';

  @override
  String get paywallTermsLine =>
      'Subscription auto-renews. Cancel anytime in your account settings.';

  @override
  String get paywallCouldNotLoad => 'Could not load plans. Please try again.';

  @override
  String get paywallTryAgain => 'Try again';

  @override
  String get paywallNoActivePurchases => 'No active purchases to restore.';

  @override
  String get paywallBadge => 'HAVA MIND PRO';

  @override
  String get paywallPriceFree => 'Free';

  @override
  String get paywallPurchaseFailed =>
      'Couldn\'t complete the purchase. Try again.';

  @override
  String get paywallPaymentPending =>
      'Payment is pending approval. Your plan unlocks once it goes through.';

  @override
  String get paywallPurchaseNotAllowed =>
      'Purchases aren\'t allowed on this device.';

  @override
  String paywallHoursPerMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours of meetings a month',
      one: '$count hour of meetings a month',
    );
    return '$_temp0';
  }

  @override
  String get paywallValueSummaryTitle => 'Summary right after the meeting';

  @override
  String get paywallValueSummaryBody =>
      'Who, what and how it ended, plus the main takeaways.';

  @override
  String get paywallValueActionsTitle => 'Decisions and next steps';

  @override
  String get paywallValueActionsBody =>
      'Tasks, open questions and objections, depending on the meeting type.';

  @override
  String paywallValueLongTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Up to $count minutes',
      one: 'Up to $count minute',
    );
    return '$_temp0';
  }

  @override
  String get paywallValueLongBody =>
      'Keeps recording with the screen off or the app in the background.';

  @override
  String get paywallValueShareTitle => 'Share in one tap';

  @override
  String get paywallValueShareBody =>
      'Send the summary to your team as text: chat, email, notes.';

  @override
  String get paywallFeatureSummary => 'Summary, takeaways and next steps';

  @override
  String get paywallFeatureShare => 'Share as text';

  @override
  String get paywallFeatureEverythingFree => 'Everything in Free';

  @override
  String get paywallFeatureEverythingBasic => 'Everything in Basic';

  @override
  String get subscriptionStatusActive => 'Active';

  @override
  String get subscriptionStatusTrial => 'Trial';

  @override
  String get subscriptionStatusCancelled => 'Cancelled';

  @override
  String get subscriptionStatusBillingIssue => 'Billing issue';

  @override
  String get subscriptionBilledMonthly => 'Billed monthly';

  @override
  String get subscriptionBilledYearly => 'Billed yearly';

  @override
  String get subscriptionLifetime => 'Lifetime access';

  @override
  String get subscriptionBannerBillingIssue =>
      'There\'s a problem with your payment. Update your payment method to keep your plan.';

  @override
  String subscriptionBannerAccessUntil(String date) {
    return 'Subscription cancelled. Access until $date.';
  }

  @override
  String get subscriptionBannerCancelled => 'Subscription cancelled.';

  @override
  String subscriptionBannerTrialEnds(String date) {
    return 'Free trial ends $date.';
  }

  @override
  String get subscriptionBannerTrialActive => 'Free trial is active.';

  @override
  String subscriptionRenewsOn(String date) {
    return 'Renews $date';
  }

  @override
  String get subscriptionDetails => 'Subscription details';

  @override
  String get subscriptionManage => 'Manage subscription';

  @override
  String get subscriptionResubscribe => 'Resubscribe or get help';

  @override
  String get subscriptionFreeSubtitle => 'Upgrade for more recording time';

  @override
  String get subscriptionUpgrade => 'Upgrade to Pro';

  @override
  String get subscriptionLoadError => 'Couldn\'t load your subscription.';

  @override
  String get subscriptionYourAccount => 'Your account';

  @override
  String subscriptionMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get subscriptionQuotaTitle => 'Recording quota';

  @override
  String subscriptionUsageOf(int used, int limit) {
    return '$used of $limit min';
  }

  @override
  String subscriptionMinutesLeft(int count) {
    return '$count min left';
  }

  @override
  String get subscriptionRingMinLeft => 'min left';

  @override
  String get subscriptionUsageLabel => 'Usage';

  @override
  String subscriptionQuotaPeriod(String range) {
    return 'Counts transcribed audio for the current billing period ($range).';
  }

  @override
  String get subscriptionQuotaExhausted =>
      'Quota used for this period. Upgrade for more recording time.';

  @override
  String subscriptionUsageRemaining(String tier, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$tier · $count minutes left this period',
      one: '$tier · $count minute left this period',
    );
    return '$_temp0';
  }

  @override
  String get subscriptionChangePlan => 'Change plan';

  @override
  String get subscriptionChangePlanSubtitle =>
      'Compare plans and billing periods';

  @override
  String get subscriptionManageSubtitle =>
      'Cancel, update payment, or get help';

  @override
  String get subscriptionManageSubtitleCancelled =>
      'Resubscribe or update payment';

  @override
  String get subscriptionSection => 'Subscription';

  @override
  String get subscriptionNextRenewal => 'Next renewal';

  @override
  String get subscriptionExpires => 'Expires';

  @override
  String get subscriptionDuration => 'Duration';

  @override
  String get subscriptionForever => 'Forever';

  @override
  String get subscriptionSince => 'Subscribed since';

  @override
  String get subscriptionPurchasedVia => 'Purchased via';

  @override
  String get subscriptionStoreWeb => 'Web';

  @override
  String get subscriptionStorePromotional => 'Promotional';

  @override
  String get subscriptionPeriod => 'Period';

  @override
  String get subscriptionFreeTrial => 'Free trial';

  @override
  String get subscriptionIntroOffer => 'Introductory offer';

  @override
  String get subscriptionEnvironment => 'Environment';

  @override
  String get subscriptionSandbox => 'Sandbox (testing)';

  @override
  String get subscriptionCenterTitle => 'Subscription & billing';

  @override
  String get subscriptionCenterSubtitle => 'Plans, payments, and renewals';

  @override
  String get subscriptionCenterIntro =>
      'Manage your plan, fix payment issues, or get help. Some changes go through the App Store or Google Play and may take a few minutes.';

  @override
  String get planGapsTitle => 'FILL IN THE GAPS';

  @override
  String get planGapsHint =>
      'These sections need more detail. Tap the mic to answer with a short voice note.';

  @override
  String get planReadinessTitle => 'PLAN READINESS';

  @override
  String planReadinessPercent(int percent) {
    return '$percent%';
  }

  @override
  String planReadinessSections(int completed, int total) {
    return '$completed of $total sections';
  }

  @override
  String get planReadinessComplete => 'All core sections are filled in.';

  @override
  String get planReadinessHint =>
      'Record short follow-ups to strengthen weak sections.';

  @override
  String get answerByVoice => 'Answer by voice';

  @override
  String get planGapAskProblem =>
      'What is the core problem you are solving, and who feels it most?';

  @override
  String get planGapAskSolution =>
      'How does your product solve this problem in a unique way?';

  @override
  String get planGapAskTargetAudience =>
      'Who is your ideal customer or early adopter?';

  @override
  String get planGapAskBusinessModel =>
      'How will you make money — pricing, model, or revenue streams?';

  @override
  String get planGapAskKeyMetrics =>
      'What metrics will you track to know you are making progress?';

  @override
  String get planGapAskAdvantages =>
      'What is your unfair advantage or differentiator?';

  @override
  String get planGapAskRisksGaps =>
      'What are the biggest risks or gaps in your plan right now?';

  @override
  String get planGapAskShortSummary =>
      'Give a one-minute elevator pitch summary of your startup.';

  @override
  String get planGapAskStartupTitle =>
      'What would you call this startup or product?';

  @override
  String get continueRecording => 'Continue recording';

  @override
  String get founderPitchGuideTitle => 'Founder pitch guide';

  @override
  String get founderPitchGuideSubtitle =>
      'Speak freely — hit these points and we will turn your memo into a structured plan.';

  @override
  String get hideGuide => 'Hide guide';

  @override
  String get recordingGuideShowAllTopics => 'Show all topics';

  @override
  String get recordingGuideShowLess => 'Show less';

  @override
  String tryCoveringTitle(String title) {
    return 'Try covering: $title';
  }

  @override
  String get founderPromptProblemTitle => 'Problem';

  @override
  String get founderPromptProblemHint =>
      'What pain are you solving, and for whom?';

  @override
  String get founderPromptAudienceTitle => 'Audience';

  @override
  String get founderPromptAudienceHint =>
      'Who is your ideal customer or early adopter?';

  @override
  String get founderPromptSolutionTitle => 'Solution';

  @override
  String get founderPromptSolutionHint =>
      'How does your product solve it differently?';

  @override
  String get founderPromptMonetizationTitle => 'Monetization';

  @override
  String get founderPromptMonetizationHint =>
      'How will you make money — pricing or model?';

  @override
  String get founderPromptTractionTitle => 'Traction & next steps';

  @override
  String get founderPromptTractionHint =>
      'What have you tried, and what is the immediate next move?';

  @override
  String get recordingTemplateFounderPitch => 'Founder pitch';

  @override
  String get recordingTemplateCustomerDiscovery => 'Customer discovery';

  @override
  String get recordingTemplateInvestorUpdate => 'Investor update';

  @override
  String get recordingOnboardingTitle => 'Before you record';

  @override
  String get recordingOnboardingSubtitle =>
      'Pick a template and skim the prompts so your note lands with the right structure.';

  @override
  String get recordingOnboardingTemplateLabel => 'Recording type';

  @override
  String get recordingOnboardingContinue => 'Continue to recording';

  @override
  String get recordingOnboardingSkip => 'Skip';

  @override
  String get customerDiscoveryGuideTitle => 'Customer discovery guide';

  @override
  String get customerDiscoveryGuideSubtitle =>
      'Debrief the call you just finished — about two minutes is enough. We will update what changed and who to talk to next.';

  @override
  String get customerDiscoveryPromptWorkflowTitle => 'Interview flow';

  @override
  String get customerDiscoveryPromptWorkflowHint =>
      'Who did you talk to and what did you ask?';

  @override
  String get customerDiscoveryPromptPainTitle => 'Pain & urgency';

  @override
  String get customerDiscoveryPromptPainHint =>
      'What problem came up, and how painful is it today?';

  @override
  String get customerDiscoveryPromptSubjectTitle => 'Who you spoke with';

  @override
  String get customerDiscoveryPromptSubjectHint =>
      'Role, segment, or company type of the interviewee.';

  @override
  String get customerDiscoveryPromptInsightTitle => 'Key insight';

  @override
  String get customerDiscoveryPromptInsightHint =>
      'What surprised you or changed your thinking?';

  @override
  String get customerDiscoveryPromptNextTitle => 'Next interviews';

  @override
  String get customerDiscoveryPromptNextHint =>
      'Who else should you talk to, and what will you validate next?';

  @override
  String get investorUpdateGuideTitle => 'Investor update guide';

  @override
  String get investorUpdateGuideSubtitle =>
      'Share progress honestly — we will turn your memo into a crisp update with metrics and asks.';

  @override
  String get investorUpdatePromptHighlightsTitle => 'Highlights';

  @override
  String get investorUpdatePromptHighlightsHint =>
      'What shipped, closed, or moved the needle this period?';

  @override
  String get investorUpdatePromptMetricsTitle => 'Metrics';

  @override
  String get investorUpdatePromptMetricsHint =>
      'Revenue, users, growth, burn — numbers you can share.';

  @override
  String get investorUpdatePromptProductTitle => 'Product';

  @override
  String get investorUpdatePromptProductHint =>
      'What changed in the product or roadmap?';

  @override
  String get investorUpdatePromptChallengesTitle => 'Challenges';

  @override
  String get investorUpdatePromptChallengesHint =>
      'Blockers, misses, or risks investors should know.';

  @override
  String get investorUpdatePromptAskTitle => 'The ask';

  @override
  String get investorUpdatePromptAskHint =>
      'What help, intro, or decision do you need from investors?';

  @override
  String get exportPlan => 'Export plan…';

  @override
  String get exportPlanSubtitle =>
      'Copy or share a formatted version of your analysis.';

  @override
  String get exportOnePager => 'One-pager';

  @override
  String get exportOnePagerHint => 'Markdown summary for docs or Notion.';

  @override
  String get exportPitchBullets => 'Pitch bullets';

  @override
  String get exportPitchBulletsHint =>
      'Short bullet list for decks or messages.';

  @override
  String get exportEmailIntro => 'Email intro';

  @override
  String get exportEmailIntroHint =>
      'Warm intro paragraph you can paste into email.';

  @override
  String get versionHistory => 'Version history';

  @override
  String get noVersionHistory => 'No version history yet';

  @override
  String versionRound(int round) {
    return 'Round $round';
  }

  @override
  String get versionCurrent => 'CURRENT';

  @override
  String versionRestoredFromRound(int round) {
    return 'Restored from round $round';
  }

  @override
  String get versionChangesTitle => 'What changed';

  @override
  String get versionFieldUpdated => 'Updated';

  @override
  String get versionFieldNew => 'New';

  @override
  String get versionFieldBefore => 'Before';

  @override
  String get versionFieldAfter => 'After';

  @override
  String get versionRestoreTitle => 'Restore version?';

  @override
  String versionRestoreMessage(int round) {
    return 'This will create a new version based on round $round. No history will be lost.';
  }

  @override
  String get restore => 'Restore';

  @override
  String get makeCurrentVersion => 'Make this the current version';

  @override
  String get restoring => 'Restoring…';

  @override
  String get planFieldStartupTitle => 'STARTUP TITLE';

  @override
  String get planFieldSummary => 'SUMMARY';

  @override
  String get flowRecordingTitle => 'Meeting recording';

  @override
  String get flowGetSummary => 'Get summary';

  @override
  String get flowEmptyTitle => 'Your meetings will live here';

  @override
  String get flowEmptySubtitle =>
      'Record a meeting and a minute later get a short summary with key takeaways, ready to share.';

  @override
  String get flowEmptyTranscriptTitle => 'Auto-transcribed';

  @override
  String get flowEmptyTranscriptSubtitle =>
      'Speech turns into searchable text.';

  @override
  String get flowEmptySummaryTitle => 'Meeting summary';

  @override
  String get flowEmptySummarySubtitle =>
      'Key takeaways and what was discussed.';

  @override
  String get flowEmptyFavoritesTitle => 'Favorites';

  @override
  String get flowEmptyFavoritesSubtitle =>
      'Pin meetings you want to find fast.';

  @override
  String get meetingNewTag => 'New tag';

  @override
  String get meetingTagNameHint => 'Tag name';

  @override
  String get meetingCreateTag => 'Create';

  @override
  String get meetingTitleHint => 'Title';

  @override
  String meetingEditField(String field) {
    return 'Edit: $field';
  }

  @override
  String get meetingTypeWorkMeeting => 'Work meeting';

  @override
  String get meetingTypePitch => 'Pitch';

  @override
  String get meetingTypeClientMeeting => 'Client meeting';

  @override
  String get meetingTypeOther => 'Other';

  @override
  String get meetingChangeType => 'Meeting type';

  @override
  String get meetingChangeTypeHint =>
      'The summary will be rebuilt from the transcript.';

  @override
  String get meetingSummary => 'Summary';

  @override
  String get meetingTakeaways => 'Takeaways';

  @override
  String get meetingTopics => 'What was discussed';

  @override
  String get meetingTranscript => 'Transcript';
}
