# Forkline Play Store listing (draft)

Text for the Google Play listing, ready to paste into Play Console. Google's limits are in brackets. Graphics are in docs/store/graphics/. Bart approved the first upload to Internal testing; the listing is entered in Play Console only when Bart says so. Bart reviews and decides everything marked "Bart decides".

The character counts below are checked by `bash tools/store/check_store.sh`, which fails if a count is wrong, a limit is passed, or the text has a character outside plain ASCII (no em dashes, no curly quotes).

## App name (30 characters at most)

```
Forkline: Tower Defense
```

Characters: 23 of 30.

## Short description (80 characters at most)

```
Tower defense where the roads fork. Place gates to steer the creatures.
```

Characters: 71 of 80.

## Full description (4,000 characters at most)

```
Forkline is a tower defense game for Android phones. Night creatures come down the roads of a hillside village toward your home. The roads fork. You build towers beside them, and you place gates that close one branch and send the creatures down another. Solve each map like a puzzle.

HOW IT PLAYS
Each level has a build phase and then waves of creatures. In the build phase you place and upgrade towers and gates. A line on the map shows the route the next wave will take, and a preview shows what is coming. Then you start the wave and watch. You can pause, play at 2x or 3x, and call the next wave early for a bonus.

26 TOWERS
Fighters: Sling Post (quick pebbles), Pumpkin Catapult (splash), Longbow Loft (long range, ignores armor), Bramble Cottage (thorns), Snow Fort (a snowball line), Nettle Hut (stings over time), Lighthouse (builds up on one target), Fox Den (hits slowed walkers hard), Treehouse (grows), Firefly Jar (its spark jumps), Woodpecker Post (strips armor), Dovecote (reaches the whole map).
For flyers: Firework Tower, Kite Post and Moth Lantern.
Helpers: Lullaby Bell (slows), Bakery (faster towers), Scarecrow (more damage taken), Cuckoo Clock (holds walkers), Wishing Well (more gold), Tinker's Shed (mends towers), Gingerbread House (draws attacks), Library (stops attacks on towers), Gatehouse (tough gates), Weather Vane (turns flyers), Rooster Coop (sends a walker home).
At tier 3 each tower picks one of two paths. In regions 9 to 16 towers climb to tier 6, creatures can damage towers, and a damaged tower costs gold to repair and sells for less.

NIGHT CREATURES
Scamps, Pips, fast Skitters, flying Flitters, armored Shellbacks, Puffballs that split, Gatecrashers that break gates, and many more. Some hurt towers, climb gates, take gold or hide. Each region ends with a boss, sixteen in all. A beaten creature puffs into sparkles. There is no blood.

CAMPAIGN
96 levels in 16 regions, from Lantern Hill to Dawnreach. Every level brings a new idea. Later regions add tunnels, bridges, ice slides, hollow stumps, hilltops and stepping stones. From region 9 the maps are taller and scroll. A drawn map shows your progress. Each level has three stars: win it, keep 15 lives, and meet its own challenge. Three stars open the level's Twist, the same map with one rule changed. Every win gets a score from your lives, gold and towers. Your best is kept, and the win screen shows if you did better.

ROGUELITE RUNS
One run is 18 waves on a map built from pieces. After each wave you pick a card: new towers, tower perks or risks that pay more. A run takes about 15 to 20 minutes. Once you clear level 9-6, a run started within an hour of your last one can be an Advanced run, with the new towers, tiers up to 6 and harder waves.

DAILY CHALLENGE
One run a day, the same for every player at the same stage of the campaign. Your best result and your streak stay on your phone.

MAP MAKER
Draw your own map, set the creatures in every wave and pick the towers you allow. Save up to 50 maps and play them again, using what you have met in the campaign.

SCOREBOARDS
Best results for the campaign, roguelite runs, the daily and your own maps, kept on your phone. There is no online leaderboard, and maps cannot be shared or imported.

Roguelite runs, the daily challenge and the map maker open at 12 stars.

RELAXED DIFFICULTY
Stuck? Pick Relaxed before a level or run for more lives and more gold. Nothing else changes. A Relaxed win earns one star, and the daily is always Normal.

MADE FOR PHONES AND FOLDABLES
Forkline plays in portrait, and switches to a landscape layout on a foldable's inner screen. Your game is saved when you leave.

FREE, PRIVATE AND OFFLINE: free, and it always will be. No ads, no in-app purchases, no accounts and no tracking. Works fully offline, asks for no permissions, collects no data.
Forkline is free software under the GNU GPL version 3. The source code is at github.com/bartbasi/forkline.
```

Characters: 3949 of 4000.

## Category and tags (up to five)

- App or game: Game.
- Category: Strategy.
- Tags: pick from Play Console's own list when the listing is created. Good fits are Tower defense, Strategy, Offline, Casual and Puzzle, if they are on offer. Bart decides.

## Contact details

- Email (shown publicly): bartbasi@gmail.com
- Website: https://bartbasi.github.io/forkline/
- Privacy policy URL: https://bartbasi.github.io/forkline/privacy-policy/

The website and the privacy policy are live on GitHub Pages (approved by Bart on 2026-10-26). The source code is at https://github.com/bartbasi/forkline.

## Upload

First upload, to Internal testing: versionCode 1, versionName 0.1 (set in export_presets.cfg). What's new was "First release." The second expansion is versionCode 2, versionName 0.2, with the What's new text below. Production waits for the last QA pass.

## What's new in 0.2 (500 characters at most)

```
Regions 9 to 16: 96 levels in all, with 16 new towers, new creatures and 8 more bosses, taller maps that scroll and six upgrade tiers. Creatures can now damage towers in those regions. Every won level gets a score. Advanced roguelite runs. A map maker. Scoreboards for campaign, roguelite, daily and your own maps, kept on your phone. A drawn campaign map.
```

Characters: 356 of 500.

## Graphics

All made by code. Rerun the tools to change them (see docs/release.md).

| Play Console slot | File | Size |
|---|---|---|
| App icon | docs/store/graphics/icon_512.png | 512 x 512 |
| Feature graphic | docs/store/graphics/feature_1024x500.png | 1024 x 500 |
| Phone screenshot 1 | docs/store/graphics/screen_4_build_phase.png | 1080 x 2160 |
| Phone screenshot 2 | docs/store/graphics/screen_5_wave.png | 1080 x 2160 |
| Phone screenshot 3 | docs/store/graphics/screen_3_levels.png | 1080 x 2160 |
| Phone screenshot 4 | docs/store/graphics/screen_2_modes.png | 1080 x 2160 |
| Phone screenshot 5 | docs/store/graphics/screen_1_front_door.png | 1080 x 2160 |

The order puts the fork and the gate first, because that is what is new: the build phase with its route line (steer them with gates), the wave (watch it play out), the campaign (three stars each), the mode screen (campaign, roguelite and daily), and the front door.

These screenshots were made for 0.1. They do not show the map maker, the scoreboards or the drawn campaign map. Retake them with `tools/store/make_screenshots.gd` if Bart wants those shown for 0.2. They are the real app, run in a window at phone size with its real data and the sound off. The gold on the build and wave screens was topped up so the picture shows a full defense. Screenshot 5 shows the Buy me a coffee row on the front door. Bart decided on 2026-10-27 to keep it there (see the known risk below). The build picture (slot 1) is level 1-2, The Fork, before wave 5. The wave picture (slot 2) is level 3-2, Puffball Pond, in wave 6, with five tower kinds built. It is the best frame of the wave, picked by the tool: creatures spread along the road, a Pumpkin Catapult shot with its dashed splash ring, at least two other kinds of shot in the air, and sparkles from beaten creatures.

Phone screenshots are 1080 x 2160, the tallest shape Play accepts (twice as tall as wide). The app has no separate tablet layout beyond its landscape layout, so no tablet screenshots are listed. If Play Console asks for large screen screenshots, take them on the Fold5's inner screen (see docs/release.md).

## Play Console answers

- Data safety: collects or shares no data. Encryption in transit and deletion requests: not applicable. The coffee, source and feedback buttons only hand an address to another app, so this stays "No data collected".
- Ads: no. App access: everything is available without a login. In-app purchases: none.
- Users can talk to each other: no. Location: none. Permissions: none. The APK requests no permissions at all (checked by scripts/check_apk.sh).
- Target audience: 13 and over. This keeps Google's Families policy and its payment link rules out.
- Government, financial, health, news: no.
- Content rating: answer the questionnaire as written in the notes below. Bart decided on 2026-10-27: mild fantasy violence.

### Content rating notes

Bart decided on 2026-10-27 to answer with mild fantasy violence. The answer must match what the game shows, and this does.

- The violence question: yes, mild fantasy violence. Cartoon creatures are hit by towers (arrows, pebbles, pumpkins, fireworks) and puff into sparkles. In regions 9 to 16 some creatures damage towers, which show as cracked and dazed. There is no blood, no gore, no injury, no dead bodies, no realistic people and no violence against people or animals that look real.
- Everything else: no. No sexual content, no nudity, no strong language, no drugs, alcohol or tobacco, no gambling or simulated gambling, no real money, no horror, no user generated content shared between players (players can make maps, but they stay on the phone, with no sharing, import or export), no way for players to talk to each other, no sharing of location.
- Digital purchases: none. The app has no ads and no in-app purchases.
- Expected result: a low rating that allows a 13 and over audience. Most likely Everyone 10+ in the ESRB, PEGI 7, USK 6 and IARC Generic 7+. Everyone and PEGI 3 are possible if the questionnaire treats the creatures as too mild to count, but do not count on it. Whatever Play Console shows is what stands. Record the actual result here after the questionnaire is done.
- If the result is higher than expected (for example Teen), stop and ask Bart before accepting it. Check that each answer matches the list above first.

## Known risk: the Buy me a coffee button

Google Play's payments policy only allows in-app donation links to tax exempt charities outside the US. Bart accepted that risk for every Play, Inc. app on 2026-10-17. The full description above does not mention the button. If review rejects the app for it, pull the button quickly. It lives in:

- src/ui/links.gd: the address constant `COFFEE_URL` and `open_coffee()`.
- src/ui/coffee_button.gd: the button itself.
- src/ui/front_door.gd: the row at the bottom of the front door.
- src/ui/about_screen.gd: the "Supporting Forkline" section.
- src/ui/pause_panel.gd: the quiet row in Pause.
- README.md: the Support section.
- docs/store/privacy-policy.md: the Buy me a coffee line.
- Screenshot 5 (screen_1_front_door.png) shows the front door's row, so retake the screenshots with `tools/store/make_screenshots.gd` after the button is gone.

Those files belong to other agents, so the DM makes the change.

## Not in the listing

No other app's or game's name. The listing describes Forkline in its own words.
