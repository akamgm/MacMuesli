# MacMuesli

Native macOS audio recorder and transcription app. Built with SwiftUI + WhisperKit.

Replaces the Python/tkinter Muesli GUI with a proper `.app` — no Python dependency management, no Tkinter, 5-10x faster transcription on Apple Silicon via Core ML.

## What it does

- Record from microphone (AVFoundation, 16 kHz mono)
- Transcribe locally with WhisperKit (runs on Neural Engine on M-series)
- Summarise with Anthropic API (optional — transcripts saved regardless)
- NavigationSplitView session list, like Notes.app
- Menu bar icon for quick record/stop from anywhere

## Requirements

- macOS 14+
- Xcode 15+ (to build)
- Apple Silicon recommended for fast WhisperKit inference

## Setup

```bash
git clone https://github.com/akamgm/MacMuesli.git
cd MacMuesli
open Package.swift   # opens in Xcode
```

Or build from the command line (no Xcode.app needed):

```bash
swift build
```

## Run

```bash
swift run
```

On first launch: macOS will prompt for microphone access.

## Settings

- **Whisper model**: `base.en` is the default (fast, good quality on M-series). Switch to `large-v3` for maximum accuracy.
- **Anthropic API key**: optional. Add in Settings → Summarization. If empty, sessions are saved with transcript only.

Sessions are stored in `~/Library/Application Support/MacMuesli/`.

## Relationship to Muesli

The Python files (`muesli.py`, `muesli_batch_transcribe.py`) in the original [Muesli repo](https://github.com/joshwhitk/Muesli) remain useful as standalone CLI tools for batch transcription workflows. MacMuesli replaces the GUI only.
