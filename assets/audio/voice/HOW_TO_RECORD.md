# How to Record & Drop In Squad Voice Lines (Travis, Chef & Starfox)

Every `.wav`, `.mp3`, or `.ogg` file dropped into these folders is **loaded automatically at game launch** (no Godot coding or manual re-importing required!).

## Folders
- `grunts/` — Short effort grunts (*"ugh!"*, *"huh!"*, *"ah!"*, *"hrngh!"*) → plays randomly on jumps, vaults, heaves, and big swings!
- `tumbles/` — Panic screams & groans (*"AAAAH!"*, *"NOOO MY THIRD LEG!"*) → plays when you tumble >3.5m or spill the wheelbarrow!
- `wheelbarrow/` — Hype lines (*"OH YEAH WHEELBARROW!"*, *"TURBO TIME!"*) → plays when loading/boosting the wheelbarrow!
- `summit/` — Victory roars → plays when reaching the pyramid peak!

## Quick Recording Steps (Windows Sound Recorder)
1. Press **Windows Key** → open **Sound Recorder** (or free **Audacity**).
2. In Sound Recorder **Settings (`...`) → Recording format**, pick **WAV** (or **MP3**).
3. Record short, punchy 0.5–2 second clips (*"ugh!"*, *"ah!"*, *"huh!"*, *"hrngh!"*).
4. Drag & drop the `.wav` / `.mp3` / `.ogg` files straight into `assets/audio/voice/grunts/` (or `tumbles/`, `wheelbarrow/`, `summit/`).
5. Launch the game and press **`Shift + V`** anytime to test-play your voice clips live!
6. Push to GitHub as usual — `.wav`, `.mp3`, and `.ogg` are already tracked by **Git LFS** in `.gitattributes`!
