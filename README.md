# KeyRecorder

KeyRecorder is a lightweight macOS screen recorder that floats recent key presses on top of the selected display so the keys show up in the final video.

## What it does

- Records one display at a time.
- Shows a floating overlay of recent key presses while recording.
- Saves recordings to `~/Movies/KeyRecorder`.
- Prompts for Screen Recording and Accessibility permission the first time you use it.

## Requirements

- macOS 12 or newer
- Apple Command Line Tools with Swift 5.6+

## Run it

```bash
make run
```

## Build without launching

```bash
make build
```

The compiled app binary is written to `.build/debug/KeyRecorder`.

## Build a launchable app folder

```bash
make app
```

This creates `dist/KeyRecorder.app`, which is a standard macOS app bundle you can double-click or run with `open dist/KeyRecorder.app`.

## Notes

- The keystroke overlay is rendered as a transparent always-on-top window on the recorded display.
- Global key monitoring depends on Accessibility permission and may not report keys from secure input fields.
- This MVP records video only. It does not capture microphone or system audio yet.
