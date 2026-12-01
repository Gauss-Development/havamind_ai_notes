/// Supabase Storage bucket id (must match migration SQL).
const String kAudioNotesBucketId = 'audio-notes';

/// Edge Function name in Supabase (Dashboard → Edge Functions).
/// Folder `process-audio-note` deploys as `process-audio-note` by default;
/// if you renamed the deployment (e.g. `OpenAI_Convecter`), set it here.
const String kProcessAudioNoteEdgeFunction = 'process-audio-note';

/// Edge Function for iterative plan refinement (GAU-94).
const String kRefinePlanEdgeFunction = 'refine-plan';

/// Maximum number of refinement rounds per plan (MVP, feature flag).
const int kMaxRefinementRounds = 5;

/// Maximum recording length in seconds: a whole meeting. At the recorder's
/// 32 kbps mono AAC, 90 min ≈ 22 MB — under the 25 MB transcription limit.
const int kMaxRecordingDurationSeconds = 5400;

/// Voice refinement of a legacy plan stays short: refine-plan transcribes and
/// answers synchronously, so a long take would hit the gateway timeout.
const int kMaxRefinementRecordingSeconds = 600;

/// UI hint for a customer-discovery / debrief take. Not a hard stop;
/// [kMaxRecordingDurationSeconds] remains the recorder ceiling.
const int kDebriefSuggestedDurationSeconds = 120; // ~2 min

/// Monthly usage limits per subscription tier (in seconds), sized for
/// meeting notes: free ≈ one or two meetings, basic 10 h, pro 30 h.
/// MUST stay in sync with `TIER_MONTHLY_LIMIT_SECONDS` in
/// `supabase/functions/process-audio-note/index.ts`.
const int kFreeMonthlyLimitSeconds = 3600; // 60 min
const int kBasicMonthlyLimitSeconds = 36000; // 10 h
const int kProMonthlyLimitSeconds = 108000; // 30 h
