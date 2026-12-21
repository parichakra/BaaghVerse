# बाघ चाल | BAAG-CHAAL

The traditional Nepali tiger-and-goat strategy game for two players, built with Flutter. Play on one phone, or on two nearby Android phones without internet.

## Download

**[Download BAAG-CHAAL v0.1.0 for Android](release/baag-chaal-v0.1.0.apk?raw=true)**

Open the downloaded file on your phone and allow installation from your browser or file manager when Android asks. All versions are in the [`release`](release/) folder.

## Features

- Two-player game on a single phone
- Nearby play: host, join and confirm with a matching code
- Host-checked moves, so both phones show the same board
- In-game chat for nearby games, with quick messages and an unread count
- Legal-move hints and rematch

## How to play

The board has 25 points joined by lines. Four tigers start in the corners. The goat player has 20 goats.

1. Goats move first, placing one goat per turn on an empty point.
2. Tigers move one step along a line, or jump in a straight line over a goat to an empty point, capturing it.
3. Goats cannot move until all 20 have been placed. They then move one step along a line.
4. Goats never capture.

**Tigers win** by capturing 5 goats, or if the goats have no legal move. **Goats win** by trapping all four tigers.

### Nearby play

1. Turn on Bluetooth, Wi-Fi and Location on both phones. Turn hotspot off. No internet is needed.
2. Tap **Play nearby** on both.
3. One player taps **Host a game** (tigers), the other **Join a game** (goats) and picks the host.
4. Check that the codes match, then accept on both phones.

Only the host can restart or start a rematch.

## Requirements

- Flutter SDK with Dart 3.4 or later
- Android SDK
- Two physical Android phones to test nearby play

## Setup and build

Run from the project root:

```bash
flutter create --project-name baag_chaal --platforms android .   # only if android/ is missing
rm -f test/widget_test.dart                                      # default test, not used
flutter pub get
dart run flutter_launcher_icons                                  # after changing the icon
flutter test
flutter run
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Publishing a new version

1. Raise `version` in `pubspec.yaml`.
2. Run `bash release.sh`.
3. Update the download link and version number at the top of this file.
4. Commit and push the APK and README.

## Project structure

```text
assets/icon/app_icon.png            App icon source
lib/
  main.dart                         Theme, routes, home screen
  services/link.dart                Nearby connection, sync, chat messages
  features/
    game/engine/game_engine.dart    Rules (pure Dart)
    game/providers/                 Game state controller
    game/screens/                   Game screen
    game/widgets/                   Board and pieces
    lobby/                          Host and join screen
    chat/                           Chat panel
test/game_engine_test.dart          Engine tests
```

## How it works

State is managed with Riverpod and navigation with GoRouter. Nearby play uses `nearby_connections` with the point-to-point strategy.

The host holds the authoritative game. The guest sends `MOVE_INTENT`; the host validates it and replies with `GAME_STATE`. Chat uses `CHAT_MESSAGE`.

To use only the two corner-to-corner diagonals instead of the traditional board, set `traditionalDiagonals = false` in `game_engine.dart`.

## Troubleshooting

| Problem | Fix |
|---|---|
| Requires Android SDK 37 | Keep `permission_handler: 12.0.1` (no `^`) in `pubspec.yaml` |
| `MISSING_PERMISSION_ACCESS_WIFI_STATE` | Remove `maxSdkVersion` from the Wi-Fi permissions in `AndroidManifest.xml` |
| `8007: STATUS_RADIO_ERROR` | Turn hotspot and airplane mode off, restart Bluetooth and Wi-Fi |
| Packages not found | Check `pubspec.yaml`, then run `flutter pub get` |
| Old app icon still shows | Uninstall the app and install it again |

## Known limitations

- Nearby play is Android only.
- No reconnection after a dropped connection; both players must start again.
- No repetition rule, so a game can go on forever.
- Player names are random, and chat history is not saved.
- The interface is mostly in English.

## Roadmap

- [ ] Reconnection and ready status
- [ ] Player profile and avatar
- [ ] Result screen with match time
- [ ] Settings: sound, vibration, language, board theme
- [ ] Nepali language support
- [ ] Game history and statistics
