# record_ios 1.2.0, patched for Hava Mind

A copy of [record_ios 1.2.0](https://pub.dev/packages/record_ios/versions/1.2.0)
(upstream LICENSE kept, `example/` left out). The app's `pubspec.yaml` points
`record_ios` here through `dependency_overrides`. Every change is marked
`havamind patch:` in the code; the commit right after "vendor record_ios 1.2.0
as published" is the full diff against upstream.

## Differences from upstream

1. **A call no longer lifts the user's pause.** Upstream, with
   `AudioInterruptionMode.pauseResume`, resumed any paused take when an
   interruption (phone call) ended, including one the user had paused before
   the call. Now `Recorder` remembers whether the interruption paused the take
   (`m_interrupted`) and resumes only that one.
2. **The resume after a call reaches Dart.** Upstream resumed through the
   delegate without updating `Recorder`'s state, so Dart got `pause` at the
   start of the call and never got `record`: the app kept showing a pause
   while the take was recording. Now the resume emits `record`.
3. **`pause` is reported even when the system got there first.** If
   AVAudioRecorder is already paused when the interruption notification
   arrives, the delegate's `pause()` returns without a callback; `Recorder`
   now emits `pause` itself.
4. **One interruption observer per recorder.** Upstream added a new observer
   on every `start()` and never removed it. The observer now lives in
   `Recorder.init` (main queue) and is removed in `deinit`.
5. `pubspec.yaml`: `resolution: workspace` removed (this package is not in a
   workspace here), version `1.2.0+havamind.1`.

## Upgrading `record`

record_ios 2.1.1 fixes 2 and 4 but still resumes a take the user paused
(and resumes only when iOS sets `shouldResume`). When upgrading, port
difference 1 (and 3) to the new version or drop the override once upstream
handles it.

## Checking on a device

The Swift side has no automated tests; check it on an iPhone:

- Record, take a call, hang up: recording continues and the timer runs.
- Pause, take a call, hang up: the take stays paused, and the file has no
  audio from after the call.
