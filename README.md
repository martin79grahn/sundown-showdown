# Sundown Showdown

An original vertical-scrolling western shooter made in Godot 4.5. You're a marshal walking up through a
frontier town, a red-rock canyon and a railyard at sunset. You fire up-left, up and up-right at the
outlaws, and a wanted outlaw waits at the end of each stage.

![icon](icon.png)

**Download:** the Linux build and the Android APK are under [Releases](https://github.com/martin79grahn/sundown-showdown/releases).

## How to play

- The street scrolls on its own. Walk around it and shoot in three directions. Hold two fire buttons at
  once to fire both ways.
- Barrels, crates, rocks and wagons are cover: bullets stop at them, both yours and the outlaws'.
- Shoot barrels and crates open for loot:
  - **coins** (+$200);
  - **hearts** (up to five);
  - **fast boots** (walk faster);
  - **long rifle** (longer range);
  - **twin shot** (two bullets per shot, until you're hit);
  - the **star badge** (eight seconds of rapid fire and no damage).
- Outlaws:
  - gunmen who walk in and shoot;
  - riflemen who pop up from cover;
  - knife throwers who rush you;
  - dynamite throwers, whose dynamite lands where the red ring shows;
  - riders on horseback.
- At the end of each stage, a wanted poster shows the outlaw waiting for you:
  1. **Blackjack Mae** behind her card table, throwing fans and rings of cards.
  2. **Ironhide Jack** with a gatling cart that sweeps the canyon, and dynamite once he's hurt.
  3. **The Conductor** racing a handcar along the rails, firing and throwing dynamite.
- Collecting all three bounties wins the game. You can then ride again, with tougher outlaws and
  bigger bounties. Your best score is saved.

| | Keyboard | Controller | Touch |
| --- | --- | --- | --- |
| Walk | arrows or WASD | D-pad or left stick | joystick |
| Shoot up-left / up / up-right | Z X C or J K L | X / Y or A / B (or the shoulder buttons) | the three red buttons |
| Pause | Esc or P | Start | pause button |

M mutes and F11 toggles fullscreen. On Android, the back button pauses.

## Files

- `main.gd`: the game: screens, input, the stages and their timelines of attacks, outlaws, bosses,
  bullets, dynamite, loot, particles and the HUD.
- `art.gd`: the drawing (all made in code): gunslingers, horses, props, storefronts, freight cars and the
  wanted poster.
- `tools/make_sounds.py`: synthesizes the sound effects and the western music loop. It uses plucked
  strings (Karplus-Strong), a galloping rhythm and a whistled tune. Needs Python 3 with NumPy.
- `tools/make_icon.py`: draws the icon (Pillow).

## Building

You need Godot 4.5.1 with its export templates.

```sh
python3 tools/make_sounds.py && python3 tools/make_icon.py   # only if the sounds or the icon change
godot --headless --export-release "Linux" export/linux/SundownShowdown.x86_64
GODOT_ANDROID_KEYSTORE_RELEASE_PATH=~/.android/sundownshowdown-release.keystore \
GODOT_ANDROID_KEYSTORE_RELEASE_USER=sundownshowdown \
GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=... \
godot --headless --export-release "Android" export/SundownShowdown.apk
```

For Android, set the Android SDK and Java in Godot's editor settings. The signing key isn't in the repo.
