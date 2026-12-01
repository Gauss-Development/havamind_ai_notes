import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hava Mind'**
  String get appTitle;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signIn;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get signInWithApple;

  /// No description provided for @signInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInWithEmail;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to save your notes and analysis.'**
  String get signInSubtitle;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @orContinueWith.
  ///
  /// In en, this message translates to:
  /// **'or continue with'**
  String get orContinueWith;

  /// No description provided for @checkEmailToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm your account, then sign in.'**
  String get checkEmailToConfirm;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get invalidEmail;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Create one'**
  String get dontHaveAccount;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @newNote.
  ///
  /// In en, this message translates to:
  /// **'New Note'**
  String get newNote;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @noNotesYet.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noNotesYet;

  /// No description provided for @noNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Record a voice note and it will appear here.'**
  String get noNotesHint;

  /// No description provided for @recordFirstNote.
  ///
  /// In en, this message translates to:
  /// **'Record your first note'**
  String get recordFirstNote;

  /// No description provided for @recentNotes.
  ///
  /// In en, this message translates to:
  /// **'Recent Notes'**
  String get recentNotes;

  /// No description provided for @notesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} notes'**
  String notesCount(int count);

  /// No description provided for @searchNotes.
  ///
  /// In en, this message translates to:
  /// **'Search meetings...'**
  String get searchNotes;

  /// No description provided for @searchNotesSemantics.
  ///
  /// In en, this message translates to:
  /// **'Search notes by title or transcript'**
  String get searchNotesSemantics;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed'**
  String get searchFailed;

  /// No description provided for @searchMatchInTranscript.
  ///
  /// In en, this message translates to:
  /// **'In transcript'**
  String get searchMatchInTranscript;

  /// No description provided for @searchNNotesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search meetings ({count})...'**
  String searchNNotesPlaceholder(int count);

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @found.
  ///
  /// In en, this message translates to:
  /// **'{count} found'**
  String found(int count);

  /// No description provided for @noMatchesFound.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get noMatchesFound;

  /// No description provided for @noMatchesHint.
  ///
  /// In en, this message translates to:
  /// **'Try a shorter phrase or check spelling.'**
  String get noMatchesHint;

  /// No description provided for @voiceMemo.
  ///
  /// In en, this message translates to:
  /// **'Voice Memo'**
  String get voiceMemo;

  /// No description provided for @readyToCapture.
  ///
  /// In en, this message translates to:
  /// **'READY TO CAPTURE'**
  String get readyToCapture;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'RECORDING'**
  String get recording;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get paused;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @editSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Enter text'**
  String get editSheetHint;

  /// No description provided for @cancelRecording.
  ///
  /// In en, this message translates to:
  /// **'Cancel recording'**
  String get cancelRecording;

  /// No description provided for @pauseRecording.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseRecording;

  /// No description provided for @resumeRecording.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeRecording;

  /// No description provided for @finishRecording.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get finishRecording;

  /// No description provided for @submitForAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Submit for analysis'**
  String get submitForAnalysis;

  /// No description provided for @transcribingAndAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing & analyzing...'**
  String get transcribingAndAnalyzing;

  /// No description provided for @answerQuestion.
  ///
  /// In en, this message translates to:
  /// **'Answer question'**
  String get answerQuestion;

  /// No description provided for @refinePlan.
  ///
  /// In en, this message translates to:
  /// **'Refine plan'**
  String get refinePlan;

  /// No description provided for @reviewRecording.
  ///
  /// In en, this message translates to:
  /// **'REVIEW RECORDING'**
  String get reviewRecording;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'UPLOADING...'**
  String get uploading;

  /// No description provided for @refiningYourPlan.
  ///
  /// In en, this message translates to:
  /// **'REFINING YOUR PLAN...'**
  String get refiningYourPlan;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get done;

  /// No description provided for @limitReached.
  ///
  /// In en, this message translates to:
  /// **'LIMIT REACHED'**
  String get limitReached;

  /// No description provided for @refine.
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get refine;

  /// No description provided for @maxMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Max {count} minute} other{Max {count} minutes}}'**
  String maxMinutes(int count);

  /// No description provided for @recordNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording a meeting'**
  String get recordNotificationTitle;

  /// No description provided for @recordNotificationContent.
  ///
  /// In en, this message translates to:
  /// **'Recording continues while the screen is off.'**
  String get recordNotificationContent;

  /// No description provided for @recordErrorMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Hava Mind needs microphone access to record.'**
  String get recordErrorMicDenied;

  /// No description provided for @recordErrorMicBlocked.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is off. Turn it on in Settings → Hava Mind → Microphone.'**
  String get recordErrorMicBlocked;

  /// No description provided for @recordErrorMicBusy.
  ///
  /// In en, this message translates to:
  /// **'The microphone is busy with another recording. Finish it first.'**
  String get recordErrorMicBusy;

  /// No description provided for @recordErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the recording. Try again.'**
  String get recordErrorFailed;

  /// No description provided for @recordErrorUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the recording. It\'s saved on this device: check your connection and retry.'**
  String get recordErrorUploadFailed;

  /// No description provided for @recordErrorProcessingFailed.
  ///
  /// In en, this message translates to:
  /// **'The recording is uploaded, but something went wrong. Check it in your meetings list.'**
  String get recordErrorProcessingFailed;

  /// No description provided for @recordRetryUpload.
  ///
  /// In en, this message translates to:
  /// **'Retry upload'**
  String get recordRetryUpload;

  /// No description provided for @recordDiscard.
  ///
  /// In en, this message translates to:
  /// **'Delete recording'**
  String get recordDiscard;

  /// No description provided for @recordLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording not uploaded'**
  String get recordLeaveTitle;

  /// No description provided for @recordLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Delete it and leave?'**
  String get recordLeaveBody;

  /// No description provided for @recordLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete and leave'**
  String get recordLeaveConfirm;

  /// No description provided for @debriefAboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {count} minutes is enough'**
  String debriefAboutMinutes(int count);

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @deleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note?'**
  String get deleteNote;

  /// No description provided for @deleteNoteBody.
  ///
  /// In en, this message translates to:
  /// **'The file and record will be permanently deleted.'**
  String get deleteNoteBody;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteLocalFile.
  ///
  /// In en, this message translates to:
  /// **'Delete local file?'**
  String get deleteLocalFile;

  /// No description provided for @deleteLocalFileBody.
  ///
  /// In en, this message translates to:
  /// **'The audio will be removed from this device. The analysis will remain.'**
  String get deleteLocalFileBody;

  /// No description provided for @deleteFile.
  ///
  /// In en, this message translates to:
  /// **'Delete file'**
  String get deleteFile;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @analysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get analysis;

  /// No description provided for @transcript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get transcript;

  /// No description provided for @noAnalysisAvailable.
  ///
  /// In en, this message translates to:
  /// **'No analysis available'**
  String get noAnalysisAvailable;

  /// No description provided for @transcriptNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Transcript not available yet'**
  String get transcriptNotAvailable;

  /// No description provided for @rawTranscription.
  ///
  /// In en, this message translates to:
  /// **'Raw Transcription'**
  String get rawTranscription;

  /// No description provided for @editSummary.
  ///
  /// In en, this message translates to:
  /// **'Edit summary'**
  String get editSummary;

  /// No description provided for @renameNote.
  ///
  /// In en, this message translates to:
  /// **'Rename note'**
  String get renameNote;

  /// No description provided for @ventureIntelligence.
  ///
  /// In en, this message translates to:
  /// **'Venture Intelligence'**
  String get ventureIntelligence;

  /// No description provided for @marketPotential.
  ///
  /// In en, this message translates to:
  /// **'Market Potential'**
  String get marketPotential;

  /// No description provided for @technicalComplexity.
  ///
  /// In en, this message translates to:
  /// **'Technical Complexity'**
  String get technicalComplexity;

  /// No description provided for @localAudioSaved.
  ///
  /// In en, this message translates to:
  /// **'Local audio file saved on device'**
  String get localAudioSaved;

  /// No description provided for @audioNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Audio file not available'**
  String get audioNotAvailable;

  /// No description provided for @playbackError.
  ///
  /// In en, this message translates to:
  /// **'Playback error'**
  String get playbackError;

  /// No description provided for @copyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy to clipboard'**
  String get copyToClipboard;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @startingProcessing.
  ///
  /// In en, this message translates to:
  /// **'Starting processing...'**
  String get startingProcessing;

  /// No description provided for @processingWait.
  ///
  /// In en, this message translates to:
  /// **'This may take a couple of minutes.\nThe page will refresh automatically.'**
  String get processingWait;

  /// No description provided for @processingFailed.
  ///
  /// In en, this message translates to:
  /// **'Processing failed'**
  String get processingFailed;

  /// No description provided for @retryHint.
  ///
  /// In en, this message translates to:
  /// **'Try again — this might be a temporary issue.'**
  String get retryHint;

  /// No description provided for @retryProcessing.
  ///
  /// In en, this message translates to:
  /// **'Retry processing'**
  String get retryProcessing;

  /// No description provided for @followUpQuestions.
  ///
  /// In en, this message translates to:
  /// **'FOLLOW-UP QUESTIONS'**
  String get followUpQuestions;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @theProblem.
  ///
  /// In en, this message translates to:
  /// **'THE PROBLEM'**
  String get theProblem;

  /// No description provided for @theSolution.
  ///
  /// In en, this message translates to:
  /// **'THE SOLUTION'**
  String get theSolution;

  /// No description provided for @targetAudience.
  ///
  /// In en, this message translates to:
  /// **'TARGET AUDIENCE'**
  String get targetAudience;

  /// No description provided for @businessModel.
  ///
  /// In en, this message translates to:
  /// **'BUSINESS MODEL'**
  String get businessModel;

  /// No description provided for @keyMetrics.
  ///
  /// In en, this message translates to:
  /// **'KEY METRICS'**
  String get keyMetrics;

  /// No description provided for @advantages.
  ///
  /// In en, this message translates to:
  /// **'ADVANTAGES'**
  String get advantages;

  /// No description provided for @risksAndGaps.
  ///
  /// In en, this message translates to:
  /// **'RISKS & GAPS'**
  String get risksAndGaps;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES'**
  String get preferences;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light theme'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @smartAlertsOnly.
  ///
  /// In en, this message translates to:
  /// **'Smart alerts only'**
  String get smartAlertsOnly;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @englishUs.
  ///
  /// In en, this message translates to:
  /// **'English (US)'**
  String get englishUs;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// No description provided for @profileSubscriptionSection.
  ///
  /// In en, this message translates to:
  /// **'SUBSCRIPTION'**
  String get profileSubscriptionSection;

  /// No description provided for @profileLegalSection.
  ///
  /// In en, this message translates to:
  /// **'LEGAL'**
  String get profileLegalSection;

  /// No description provided for @profilePrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get profilePrivacyPolicy;

  /// No description provided for @profileTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get profileTermsOfService;

  /// No description provided for @profileInvalidLink.
  ///
  /// In en, this message translates to:
  /// **'Invalid link'**
  String get profileInvalidLink;

  /// No description provided for @profileCouldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link'**
  String get profileCouldNotOpenLink;

  /// No description provided for @profileDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get profileDeleteAccount;

  /// No description provided for @profileDeleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get profileDeleteAccountTitle;

  /// No description provided for @profileDeleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and all your notes, transcripts and analyses. This cannot be undone.'**
  String get profileDeleteAccountBody;

  /// No description provided for @profileDeleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account: {message}'**
  String profileDeleteAccountFailed(String message);

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// No description provided for @noFavoritesHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart icon on any note to save it here.'**
  String get noFavoritesHint;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get yesterday;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get thisWeek;

  /// No description provided for @earlier.
  ///
  /// In en, this message translates to:
  /// **'EARLIER'**
  String get earlier;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @ready.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get statusUploaded;

  /// No description provided for @statusTranscribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing...'**
  String get statusTranscribing;

  /// No description provided for @statusAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get statusAnalyzing;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @notesFavoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get notesFavoriteAdd;

  /// No description provided for @notesFavoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get notesFavoriteRemove;

  /// No description provided for @notesScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get notesScreenTitle;

  /// No description provided for @notesFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notesFilterAll;

  /// No description provided for @notesFilterEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No meetings match these filters'**
  String get notesFilterEmptyTitle;

  /// No description provided for @notesFilterEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Try another type or tag, or show everything.'**
  String get notesFilterEmptyHint;

  /// No description provided for @notesFilterReset.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get notesFilterReset;

  /// No description provided for @notesSummaryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Summary unavailable for this meeting.'**
  String get notesSummaryUnavailable;

  /// No description provided for @notesBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get notesBack;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'Every meeting, summed up'**
  String get paywallTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record the meeting. Right after it ends you get the summary, key takeaways and next steps, ready to share.'**
  String get paywallSubtitle;

  /// No description provided for @paywallLimitReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used this month\'s minutes'**
  String get paywallLimitReachedTitle;

  /// No description provided for @paywallLimitReachedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to keep recording meetings. Your summaries stay with you.'**
  String get paywallLimitReachedSubtitle;

  /// No description provided for @paywallEverythingYouGet.
  ///
  /// In en, this message translates to:
  /// **'Everything you get'**
  String get paywallEverythingYouGet;

  /// No description provided for @paywallTierFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get paywallTierFree;

  /// No description provided for @paywallTierBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get paywallTierBasic;

  /// No description provided for @paywallTierPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get paywallTierPro;

  /// No description provided for @paywallTagFree.
  ///
  /// In en, this message translates to:
  /// **'Try it on a couple of meetings.'**
  String get paywallTagFree;

  /// No description provided for @paywallTagBasic.
  ///
  /// In en, this message translates to:
  /// **'For a few meetings a week.'**
  String get paywallTagBasic;

  /// No description provided for @paywallTagPro.
  ///
  /// In en, this message translates to:
  /// **'For a busy calendar.'**
  String get paywallTagPro;

  /// No description provided for @paywallBillingMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywallBillingMonthly;

  /// No description provided for @paywallBillingAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get paywallBillingAnnual;

  /// No description provided for @paywallSavePercent.
  ///
  /// In en, this message translates to:
  /// **'Save {percent}%'**
  String paywallSavePercent(int percent);

  /// No description provided for @paywallPerYear.
  ///
  /// In en, this message translates to:
  /// **'/ year'**
  String get paywallPerYear;

  /// No description provided for @paywallPerMonth.
  ///
  /// In en, this message translates to:
  /// **'/ month'**
  String get paywallPerMonth;

  /// No description provided for @paywallStartFor.
  ///
  /// In en, this message translates to:
  /// **'Start with {price}'**
  String paywallStartFor(String price);

  /// No description provided for @paywallContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get paywallContinue;

  /// No description provided for @paywallCurrent.
  ///
  /// In en, this message translates to:
  /// **'CURRENT'**
  String get paywallCurrent;

  /// No description provided for @paywallRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get paywallRestore;

  /// No description provided for @paywallTermsLine.
  ///
  /// In en, this message translates to:
  /// **'Subscription auto-renews. Cancel anytime in your account settings.'**
  String get paywallTermsLine;

  /// No description provided for @paywallCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load plans. Please try again.'**
  String get paywallCouldNotLoad;

  /// No description provided for @paywallTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get paywallTryAgain;

  /// No description provided for @paywallNoActivePurchases.
  ///
  /// In en, this message translates to:
  /// **'No active purchases to restore.'**
  String get paywallNoActivePurchases;

  /// No description provided for @paywallBadge.
  ///
  /// In en, this message translates to:
  /// **'HAVA MIND PRO'**
  String get paywallBadge;

  /// No description provided for @paywallPriceFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get paywallPriceFree;

  /// No description provided for @paywallPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete the purchase. Try again.'**
  String get paywallPurchaseFailed;

  /// No description provided for @paywallPaymentPending.
  ///
  /// In en, this message translates to:
  /// **'Payment is pending approval. Your plan unlocks once it goes through.'**
  String get paywallPaymentPending;

  /// No description provided for @paywallPurchaseNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Purchases aren\'t allowed on this device.'**
  String get paywallPurchaseNotAllowed;

  /// No description provided for @paywallHoursPerMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} hour of meetings a month} other{{count} hours of meetings a month}}'**
  String paywallHoursPerMonth(int count);

  /// No description provided for @paywallValueSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary right after the meeting'**
  String get paywallValueSummaryTitle;

  /// No description provided for @paywallValueSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'Who, what and how it ended, plus the main takeaways.'**
  String get paywallValueSummaryBody;

  /// No description provided for @paywallValueActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Decisions and next steps'**
  String get paywallValueActionsTitle;

  /// No description provided for @paywallValueActionsBody.
  ///
  /// In en, this message translates to:
  /// **'Tasks, open questions and objections, depending on the meeting type.'**
  String get paywallValueActionsBody;

  /// No description provided for @paywallValueLongTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Up to {count} minute} other{Up to {count} minutes}}'**
  String paywallValueLongTitle(int count);

  /// No description provided for @paywallValueLongBody.
  ///
  /// In en, this message translates to:
  /// **'Keeps recording with the screen off or the app in the background.'**
  String get paywallValueLongBody;

  /// No description provided for @paywallValueShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share in one tap'**
  String get paywallValueShareTitle;

  /// No description provided for @paywallValueShareBody.
  ///
  /// In en, this message translates to:
  /// **'Send the summary to your team as text: chat, email, notes.'**
  String get paywallValueShareBody;

  /// No description provided for @paywallFeatureSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary, takeaways and next steps'**
  String get paywallFeatureSummary;

  /// No description provided for @paywallFeatureShare.
  ///
  /// In en, this message translates to:
  /// **'Share as text'**
  String get paywallFeatureShare;

  /// No description provided for @paywallFeatureEverythingFree.
  ///
  /// In en, this message translates to:
  /// **'Everything in Free'**
  String get paywallFeatureEverythingFree;

  /// No description provided for @paywallFeatureEverythingBasic.
  ///
  /// In en, this message translates to:
  /// **'Everything in Basic'**
  String get paywallFeatureEverythingBasic;

  /// No description provided for @subscriptionStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionStatusActive;

  /// No description provided for @subscriptionStatusTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get subscriptionStatusTrial;

  /// No description provided for @subscriptionStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get subscriptionStatusCancelled;

  /// No description provided for @subscriptionStatusBillingIssue.
  ///
  /// In en, this message translates to:
  /// **'Billing issue'**
  String get subscriptionStatusBillingIssue;

  /// No description provided for @subscriptionBilledMonthly.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly'**
  String get subscriptionBilledMonthly;

  /// No description provided for @subscriptionBilledYearly.
  ///
  /// In en, this message translates to:
  /// **'Billed yearly'**
  String get subscriptionBilledYearly;

  /// No description provided for @subscriptionLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime access'**
  String get subscriptionLifetime;

  /// No description provided for @subscriptionBannerBillingIssue.
  ///
  /// In en, this message translates to:
  /// **'There\'s a problem with your payment. Update your payment method to keep your plan.'**
  String get subscriptionBannerBillingIssue;

  /// No description provided for @subscriptionBannerAccessUntil.
  ///
  /// In en, this message translates to:
  /// **'Subscription cancelled. Access until {date}.'**
  String subscriptionBannerAccessUntil(String date);

  /// No description provided for @subscriptionBannerCancelled.
  ///
  /// In en, this message translates to:
  /// **'Subscription cancelled.'**
  String get subscriptionBannerCancelled;

  /// No description provided for @subscriptionBannerTrialEnds.
  ///
  /// In en, this message translates to:
  /// **'Free trial ends {date}.'**
  String subscriptionBannerTrialEnds(String date);

  /// No description provided for @subscriptionBannerTrialActive.
  ///
  /// In en, this message translates to:
  /// **'Free trial is active.'**
  String get subscriptionBannerTrialActive;

  /// No description provided for @subscriptionRenewsOn.
  ///
  /// In en, this message translates to:
  /// **'Renews {date}'**
  String subscriptionRenewsOn(String date);

  /// No description provided for @subscriptionDetails.
  ///
  /// In en, this message translates to:
  /// **'Subscription details'**
  String get subscriptionDetails;

  /// No description provided for @subscriptionManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get subscriptionManage;

  /// No description provided for @subscriptionResubscribe.
  ///
  /// In en, this message translates to:
  /// **'Resubscribe or get help'**
  String get subscriptionResubscribe;

  /// No description provided for @subscriptionFreeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade for more recording time'**
  String get subscriptionFreeSubtitle;

  /// No description provided for @subscriptionUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get subscriptionUpgrade;

  /// No description provided for @subscriptionLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your subscription.'**
  String get subscriptionLoadError;

  /// No description provided for @subscriptionYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get subscriptionYourAccount;

  /// No description provided for @subscriptionMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String subscriptionMemberSince(String date);

  /// No description provided for @subscriptionQuotaTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording quota'**
  String get subscriptionQuotaTitle;

  /// No description provided for @subscriptionUsageOf.
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit} min'**
  String subscriptionUsageOf(int used, int limit);

  /// No description provided for @subscriptionMinutesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} min left'**
  String subscriptionMinutesLeft(int count);

  /// No description provided for @subscriptionRingMinLeft.
  ///
  /// In en, this message translates to:
  /// **'min left'**
  String get subscriptionRingMinLeft;

  /// No description provided for @subscriptionUsageLabel.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get subscriptionUsageLabel;

  /// No description provided for @subscriptionQuotaPeriod.
  ///
  /// In en, this message translates to:
  /// **'Counts transcribed audio for the current billing period ({range}).'**
  String subscriptionQuotaPeriod(String range);

  /// No description provided for @subscriptionQuotaExhausted.
  ///
  /// In en, this message translates to:
  /// **'Quota used for this period. Upgrade for more recording time.'**
  String get subscriptionQuotaExhausted;

  /// No description provided for @subscriptionUsageRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{tier} · {count} minute left this period} other{{tier} · {count} minutes left this period}}'**
  String subscriptionUsageRemaining(String tier, int count);

  /// No description provided for @subscriptionChangePlan.
  ///
  /// In en, this message translates to:
  /// **'Change plan'**
  String get subscriptionChangePlan;

  /// No description provided for @subscriptionChangePlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compare plans and billing periods'**
  String get subscriptionChangePlanSubtitle;

  /// No description provided for @subscriptionManageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel, update payment, or get help'**
  String get subscriptionManageSubtitle;

  /// No description provided for @subscriptionManageSubtitleCancelled.
  ///
  /// In en, this message translates to:
  /// **'Resubscribe or update payment'**
  String get subscriptionManageSubtitleCancelled;

  /// No description provided for @subscriptionSection.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscriptionSection;

  /// No description provided for @subscriptionNextRenewal.
  ///
  /// In en, this message translates to:
  /// **'Next renewal'**
  String get subscriptionNextRenewal;

  /// No description provided for @subscriptionExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get subscriptionExpires;

  /// No description provided for @subscriptionDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get subscriptionDuration;

  /// No description provided for @subscriptionForever.
  ///
  /// In en, this message translates to:
  /// **'Forever'**
  String get subscriptionForever;

  /// No description provided for @subscriptionSince.
  ///
  /// In en, this message translates to:
  /// **'Subscribed since'**
  String get subscriptionSince;

  /// No description provided for @subscriptionPurchasedVia.
  ///
  /// In en, this message translates to:
  /// **'Purchased via'**
  String get subscriptionPurchasedVia;

  /// No description provided for @subscriptionStoreWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get subscriptionStoreWeb;

  /// No description provided for @subscriptionStorePromotional.
  ///
  /// In en, this message translates to:
  /// **'Promotional'**
  String get subscriptionStorePromotional;

  /// No description provided for @subscriptionPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get subscriptionPeriod;

  /// No description provided for @subscriptionFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free trial'**
  String get subscriptionFreeTrial;

  /// No description provided for @subscriptionIntroOffer.
  ///
  /// In en, this message translates to:
  /// **'Introductory offer'**
  String get subscriptionIntroOffer;

  /// No description provided for @subscriptionEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get subscriptionEnvironment;

  /// No description provided for @subscriptionSandbox.
  ///
  /// In en, this message translates to:
  /// **'Sandbox (testing)'**
  String get subscriptionSandbox;

  /// No description provided for @subscriptionCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription & billing'**
  String get subscriptionCenterTitle;

  /// No description provided for @subscriptionCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plans, payments, and renewals'**
  String get subscriptionCenterSubtitle;

  /// No description provided for @subscriptionCenterIntro.
  ///
  /// In en, this message translates to:
  /// **'Manage your plan, fix payment issues, or get help. Some changes go through the App Store or Google Play and may take a few minutes.'**
  String get subscriptionCenterIntro;

  /// No description provided for @planGapsTitle.
  ///
  /// In en, this message translates to:
  /// **'FILL IN THE GAPS'**
  String get planGapsTitle;

  /// No description provided for @planGapsHint.
  ///
  /// In en, this message translates to:
  /// **'These sections need more detail. Tap the mic to answer with a short voice note.'**
  String get planGapsHint;

  /// No description provided for @planReadinessTitle.
  ///
  /// In en, this message translates to:
  /// **'PLAN READINESS'**
  String get planReadinessTitle;

  /// No description provided for @planReadinessPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String planReadinessPercent(int percent);

  /// No description provided for @planReadinessSections.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} sections'**
  String planReadinessSections(int completed, int total);

  /// No description provided for @planReadinessComplete.
  ///
  /// In en, this message translates to:
  /// **'All core sections are filled in.'**
  String get planReadinessComplete;

  /// No description provided for @planReadinessHint.
  ///
  /// In en, this message translates to:
  /// **'Record short follow-ups to strengthen weak sections.'**
  String get planReadinessHint;

  /// No description provided for @answerByVoice.
  ///
  /// In en, this message translates to:
  /// **'Answer by voice'**
  String get answerByVoice;

  /// No description provided for @planGapAskProblem.
  ///
  /// In en, this message translates to:
  /// **'What is the core problem you are solving, and who feels it most?'**
  String get planGapAskProblem;

  /// No description provided for @planGapAskSolution.
  ///
  /// In en, this message translates to:
  /// **'How does your product solve this problem in a unique way?'**
  String get planGapAskSolution;

  /// No description provided for @planGapAskTargetAudience.
  ///
  /// In en, this message translates to:
  /// **'Who is your ideal customer or early adopter?'**
  String get planGapAskTargetAudience;

  /// No description provided for @planGapAskBusinessModel.
  ///
  /// In en, this message translates to:
  /// **'How will you make money — pricing, model, or revenue streams?'**
  String get planGapAskBusinessModel;

  /// No description provided for @planGapAskKeyMetrics.
  ///
  /// In en, this message translates to:
  /// **'What metrics will you track to know you are making progress?'**
  String get planGapAskKeyMetrics;

  /// No description provided for @planGapAskAdvantages.
  ///
  /// In en, this message translates to:
  /// **'What is your unfair advantage or differentiator?'**
  String get planGapAskAdvantages;

  /// No description provided for @planGapAskRisksGaps.
  ///
  /// In en, this message translates to:
  /// **'What are the biggest risks or gaps in your plan right now?'**
  String get planGapAskRisksGaps;

  /// No description provided for @planGapAskShortSummary.
  ///
  /// In en, this message translates to:
  /// **'Give a one-minute elevator pitch summary of your startup.'**
  String get planGapAskShortSummary;

  /// No description provided for @planGapAskStartupTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you call this startup or product?'**
  String get planGapAskStartupTitle;

  /// No description provided for @continueRecording.
  ///
  /// In en, this message translates to:
  /// **'Continue recording'**
  String get continueRecording;

  /// No description provided for @founderPitchGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Founder pitch guide'**
  String get founderPitchGuideTitle;

  /// No description provided for @founderPitchGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Speak freely — hit these points and we will turn your memo into a structured plan.'**
  String get founderPitchGuideSubtitle;

  /// No description provided for @hideGuide.
  ///
  /// In en, this message translates to:
  /// **'Hide guide'**
  String get hideGuide;

  /// No description provided for @recordingGuideShowAllTopics.
  ///
  /// In en, this message translates to:
  /// **'Show all topics'**
  String get recordingGuideShowAllTopics;

  /// No description provided for @recordingGuideShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get recordingGuideShowLess;

  /// No description provided for @tryCoveringTitle.
  ///
  /// In en, this message translates to:
  /// **'Try covering: {title}'**
  String tryCoveringTitle(String title);

  /// No description provided for @founderPromptProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get founderPromptProblemTitle;

  /// No description provided for @founderPromptProblemHint.
  ///
  /// In en, this message translates to:
  /// **'What pain are you solving, and for whom?'**
  String get founderPromptProblemHint;

  /// No description provided for @founderPromptAudienceTitle.
  ///
  /// In en, this message translates to:
  /// **'Audience'**
  String get founderPromptAudienceTitle;

  /// No description provided for @founderPromptAudienceHint.
  ///
  /// In en, this message translates to:
  /// **'Who is your ideal customer or early adopter?'**
  String get founderPromptAudienceHint;

  /// No description provided for @founderPromptSolutionTitle.
  ///
  /// In en, this message translates to:
  /// **'Solution'**
  String get founderPromptSolutionTitle;

  /// No description provided for @founderPromptSolutionHint.
  ///
  /// In en, this message translates to:
  /// **'How does your product solve it differently?'**
  String get founderPromptSolutionHint;

  /// No description provided for @founderPromptMonetizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Monetization'**
  String get founderPromptMonetizationTitle;

  /// No description provided for @founderPromptMonetizationHint.
  ///
  /// In en, this message translates to:
  /// **'How will you make money — pricing or model?'**
  String get founderPromptMonetizationHint;

  /// No description provided for @founderPromptTractionTitle.
  ///
  /// In en, this message translates to:
  /// **'Traction & next steps'**
  String get founderPromptTractionTitle;

  /// No description provided for @founderPromptTractionHint.
  ///
  /// In en, this message translates to:
  /// **'What have you tried, and what is the immediate next move?'**
  String get founderPromptTractionHint;

  /// No description provided for @recordingTemplateFounderPitch.
  ///
  /// In en, this message translates to:
  /// **'Founder pitch'**
  String get recordingTemplateFounderPitch;

  /// No description provided for @recordingTemplateCustomerDiscovery.
  ///
  /// In en, this message translates to:
  /// **'Customer discovery'**
  String get recordingTemplateCustomerDiscovery;

  /// No description provided for @recordingTemplateInvestorUpdate.
  ///
  /// In en, this message translates to:
  /// **'Investor update'**
  String get recordingTemplateInvestorUpdate;

  /// No description provided for @recordingOnboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you record'**
  String get recordingOnboardingTitle;

  /// No description provided for @recordingOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a template and skim the prompts so your note lands with the right structure.'**
  String get recordingOnboardingSubtitle;

  /// No description provided for @recordingOnboardingTemplateLabel.
  ///
  /// In en, this message translates to:
  /// **'Recording type'**
  String get recordingOnboardingTemplateLabel;

  /// No description provided for @recordingOnboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue to recording'**
  String get recordingOnboardingContinue;

  /// No description provided for @recordingOnboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get recordingOnboardingSkip;

  /// No description provided for @customerDiscoveryGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer discovery guide'**
  String get customerDiscoveryGuideTitle;

  /// No description provided for @customerDiscoveryGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Debrief the call you just finished — about two minutes is enough. We will update what changed and who to talk to next.'**
  String get customerDiscoveryGuideSubtitle;

  /// No description provided for @customerDiscoveryPromptWorkflowTitle.
  ///
  /// In en, this message translates to:
  /// **'Interview flow'**
  String get customerDiscoveryPromptWorkflowTitle;

  /// No description provided for @customerDiscoveryPromptWorkflowHint.
  ///
  /// In en, this message translates to:
  /// **'Who did you talk to and what did you ask?'**
  String get customerDiscoveryPromptWorkflowHint;

  /// No description provided for @customerDiscoveryPromptPainTitle.
  ///
  /// In en, this message translates to:
  /// **'Pain & urgency'**
  String get customerDiscoveryPromptPainTitle;

  /// No description provided for @customerDiscoveryPromptPainHint.
  ///
  /// In en, this message translates to:
  /// **'What problem came up, and how painful is it today?'**
  String get customerDiscoveryPromptPainHint;

  /// No description provided for @customerDiscoveryPromptSubjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Who you spoke with'**
  String get customerDiscoveryPromptSubjectTitle;

  /// No description provided for @customerDiscoveryPromptSubjectHint.
  ///
  /// In en, this message translates to:
  /// **'Role, segment, or company type of the interviewee.'**
  String get customerDiscoveryPromptSubjectHint;

  /// No description provided for @customerDiscoveryPromptInsightTitle.
  ///
  /// In en, this message translates to:
  /// **'Key insight'**
  String get customerDiscoveryPromptInsightTitle;

  /// No description provided for @customerDiscoveryPromptInsightHint.
  ///
  /// In en, this message translates to:
  /// **'What surprised you or changed your thinking?'**
  String get customerDiscoveryPromptInsightHint;

  /// No description provided for @customerDiscoveryPromptNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Next interviews'**
  String get customerDiscoveryPromptNextTitle;

  /// No description provided for @customerDiscoveryPromptNextHint.
  ///
  /// In en, this message translates to:
  /// **'Who else should you talk to, and what will you validate next?'**
  String get customerDiscoveryPromptNextHint;

  /// No description provided for @investorUpdateGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Investor update guide'**
  String get investorUpdateGuideTitle;

  /// No description provided for @investorUpdateGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share progress honestly — we will turn your memo into a crisp update with metrics and asks.'**
  String get investorUpdateGuideSubtitle;

  /// No description provided for @investorUpdatePromptHighlightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get investorUpdatePromptHighlightsTitle;

  /// No description provided for @investorUpdatePromptHighlightsHint.
  ///
  /// In en, this message translates to:
  /// **'What shipped, closed, or moved the needle this period?'**
  String get investorUpdatePromptHighlightsHint;

  /// No description provided for @investorUpdatePromptMetricsTitle.
  ///
  /// In en, this message translates to:
  /// **'Metrics'**
  String get investorUpdatePromptMetricsTitle;

  /// No description provided for @investorUpdatePromptMetricsHint.
  ///
  /// In en, this message translates to:
  /// **'Revenue, users, growth, burn — numbers you can share.'**
  String get investorUpdatePromptMetricsHint;

  /// No description provided for @investorUpdatePromptProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get investorUpdatePromptProductTitle;

  /// No description provided for @investorUpdatePromptProductHint.
  ///
  /// In en, this message translates to:
  /// **'What changed in the product or roadmap?'**
  String get investorUpdatePromptProductHint;

  /// No description provided for @investorUpdatePromptChallengesTitle.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get investorUpdatePromptChallengesTitle;

  /// No description provided for @investorUpdatePromptChallengesHint.
  ///
  /// In en, this message translates to:
  /// **'Blockers, misses, or risks investors should know.'**
  String get investorUpdatePromptChallengesHint;

  /// No description provided for @investorUpdatePromptAskTitle.
  ///
  /// In en, this message translates to:
  /// **'The ask'**
  String get investorUpdatePromptAskTitle;

  /// No description provided for @investorUpdatePromptAskHint.
  ///
  /// In en, this message translates to:
  /// **'What help, intro, or decision do you need from investors?'**
  String get investorUpdatePromptAskHint;

  /// No description provided for @exportPlan.
  ///
  /// In en, this message translates to:
  /// **'Export plan…'**
  String get exportPlan;

  /// No description provided for @exportPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy or share a formatted version of your analysis.'**
  String get exportPlanSubtitle;

  /// No description provided for @exportOnePager.
  ///
  /// In en, this message translates to:
  /// **'One-pager'**
  String get exportOnePager;

  /// No description provided for @exportOnePagerHint.
  ///
  /// In en, this message translates to:
  /// **'Markdown summary for docs or Notion.'**
  String get exportOnePagerHint;

  /// No description provided for @exportPitchBullets.
  ///
  /// In en, this message translates to:
  /// **'Pitch bullets'**
  String get exportPitchBullets;

  /// No description provided for @exportPitchBulletsHint.
  ///
  /// In en, this message translates to:
  /// **'Short bullet list for decks or messages.'**
  String get exportPitchBulletsHint;

  /// No description provided for @exportEmailIntro.
  ///
  /// In en, this message translates to:
  /// **'Email intro'**
  String get exportEmailIntro;

  /// No description provided for @exportEmailIntroHint.
  ///
  /// In en, this message translates to:
  /// **'Warm intro paragraph you can paste into email.'**
  String get exportEmailIntroHint;

  /// No description provided for @versionHistory.
  ///
  /// In en, this message translates to:
  /// **'Version history'**
  String get versionHistory;

  /// No description provided for @noVersionHistory.
  ///
  /// In en, this message translates to:
  /// **'No version history yet'**
  String get noVersionHistory;

  /// No description provided for @versionRound.
  ///
  /// In en, this message translates to:
  /// **'Round {round}'**
  String versionRound(int round);

  /// No description provided for @versionCurrent.
  ///
  /// In en, this message translates to:
  /// **'CURRENT'**
  String get versionCurrent;

  /// No description provided for @versionRestoredFromRound.
  ///
  /// In en, this message translates to:
  /// **'Restored from round {round}'**
  String versionRestoredFromRound(int round);

  /// No description provided for @versionChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get versionChangesTitle;

  /// No description provided for @versionFieldUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get versionFieldUpdated;

  /// No description provided for @versionFieldNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get versionFieldNew;

  /// No description provided for @versionFieldBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get versionFieldBefore;

  /// No description provided for @versionFieldAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get versionFieldAfter;

  /// No description provided for @versionRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore version?'**
  String get versionRestoreTitle;

  /// No description provided for @versionRestoreMessage.
  ///
  /// In en, this message translates to:
  /// **'This will create a new version based on round {round}. No history will be lost.'**
  String versionRestoreMessage(int round);

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @makeCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Make this the current version'**
  String get makeCurrentVersion;

  /// No description provided for @restoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoring;

  /// No description provided for @planFieldStartupTitle.
  ///
  /// In en, this message translates to:
  /// **'STARTUP TITLE'**
  String get planFieldStartupTitle;

  /// No description provided for @planFieldSummary.
  ///
  /// In en, this message translates to:
  /// **'SUMMARY'**
  String get planFieldSummary;

  /// No description provided for @flowRecordingTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting recording'**
  String get flowRecordingTitle;

  /// No description provided for @flowGetSummary.
  ///
  /// In en, this message translates to:
  /// **'Get summary'**
  String get flowGetSummary;

  /// No description provided for @flowEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your meetings will live here'**
  String get flowEmptyTitle;

  /// No description provided for @flowEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record a meeting and a minute later get a short summary with key takeaways, ready to share.'**
  String get flowEmptySubtitle;

  /// No description provided for @flowEmptyTranscriptTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-transcribed'**
  String get flowEmptyTranscriptTitle;

  /// No description provided for @flowEmptyTranscriptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Speech turns into searchable text.'**
  String get flowEmptyTranscriptSubtitle;

  /// No description provided for @flowEmptySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Meeting summary'**
  String get flowEmptySummaryTitle;

  /// No description provided for @flowEmptySummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Key takeaways and what was discussed.'**
  String get flowEmptySummarySubtitle;

  /// No description provided for @flowEmptyFavoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get flowEmptyFavoritesTitle;

  /// No description provided for @flowEmptyFavoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pin meetings you want to find fast.'**
  String get flowEmptyFavoritesSubtitle;

  /// No description provided for @meetingNewTag.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get meetingNewTag;

  /// No description provided for @meetingTagNameHint.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get meetingTagNameHint;

  /// No description provided for @meetingCreateTag.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get meetingCreateTag;

  /// No description provided for @meetingTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get meetingTitleHint;

  /// No description provided for @meetingEditField.
  ///
  /// In en, this message translates to:
  /// **'Edit: {field}'**
  String meetingEditField(String field);

  /// No description provided for @meetingTypeWorkMeeting.
  ///
  /// In en, this message translates to:
  /// **'Work meeting'**
  String get meetingTypeWorkMeeting;

  /// No description provided for @meetingTypePitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get meetingTypePitch;

  /// No description provided for @meetingTypeClientMeeting.
  ///
  /// In en, this message translates to:
  /// **'Client meeting'**
  String get meetingTypeClientMeeting;

  /// No description provided for @meetingTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get meetingTypeOther;

  /// No description provided for @meetingChangeType.
  ///
  /// In en, this message translates to:
  /// **'Meeting type'**
  String get meetingChangeType;

  /// No description provided for @meetingChangeTypeHint.
  ///
  /// In en, this message translates to:
  /// **'The summary will be rebuilt from the transcript.'**
  String get meetingChangeTypeHint;

  /// No description provided for @meetingSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get meetingSummary;

  /// No description provided for @meetingTakeaways.
  ///
  /// In en, this message translates to:
  /// **'Takeaways'**
  String get meetingTakeaways;

  /// No description provided for @meetingTopics.
  ///
  /// In en, this message translates to:
  /// **'What was discussed'**
  String get meetingTopics;

  /// No description provided for @meetingTranscript.
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get meetingTranscript;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
