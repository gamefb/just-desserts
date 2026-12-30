# Just Desserts

A petty revenge cooking game for **Godot 4.8**. Five-star food, one-star aftermath.

![Just Desserts title screen](docs/screenshots/title.png)

You run a diner. Some customers are rude, and you remember. Cook them a meal
that tastes and looks good enough to earn a glowing review, and is quietly
terrible for their stomach. Be kind to the nice ones, and don't let the health
department connect the dots before Friday night.

It is a 2D menu game: every screen is buttons and panels, played with the
mouse or by touch.

## Screenshots

| A customer with a grudge | The kitchen |
| --- | --- |
| ![Gary, your old landlord, orders a taco and drops two clues](docs/screenshots/customer.png) | ![Pantry of toppings, the order ticket, and the plate with its meters](docs/screenshots/kitchen.png) |
| **The verdict** | **Friday night** |
| ![Revenge served: a five-star review from a very green Gary](docs/screenshots/result.png) | ![Week survived, ranked Five-Star Menace](docs/screenshots/ending.png) |

## Play it

On Windows you don't need Godot: download `JustDesserts-1.0.0-windows-x64.zip`
from the repository's **Releases** page, unzip it and run `JustDesserts.exe`.
The build is not code-signed, so Windows may show a "Windows protected your
PC" prompt the first time; choose **More info**, then **Run anyway**.

## Run it from the editor

1. Open Godot 4.8, choose **Import**, and pick `project.godot` in this folder.
2. The first open takes a few seconds while Godot imports the art and sounds.
3. Press **F5**.

F11 toggles fullscreen. The **Menu** button in the top bar (press it twice)
abandons the current week and returns to the title screen.

## How to play

A week is five days of three customers each.

1. **A customer walks in.** A red GRUDGE tag means they were rude. A green
   REGULAR tag means they're nice. What they say hints at two hidden things:
   what they crave and what their stomach can't handle.
2. **Build the plate** from up to four toppings in the pantry.
   - **Taste** and **Looks** must reach the customer's standards or the plate
     is sent back.
   - **Queasy** at or above their stomach strength makes them sick.
   - **Sus** is how suspicious the toppings are.
3. **Hidden bonuses** come from reading the customer:
   - each topping they crave adds +2 Taste;
   - each topping that hits their weak spot adds +3 Queasy, even a clean one.
   The kitchen meters leave these out. The result screen reveals them.
4. **Score "pettiness"** by making rude customers sick. Sicker is worth more,
   and so is food that beats their standards.
5. **Suspicion** rises with dodgy toppings and with every sick customer. Clean
   plates lower it, and it drops a little each night. At 100% you are shut down.
6. **Nice customers** should get an honest meal. Making them sick costs points
   and draws attention.
7. **Inspectors** turn up in disguise. They act rude and carry the same red
   tag, but something about them is off. Serve them a spotless plate.

Each dish also flatters one flavour family: greasy toppings on a burger, dairy
on pasta, spicy on a taco, seafood in chowder and sugary on a sundae get +1
Taste each.

## Where things live

| Path | What it is |
| --- | --- |
| `scenes/main.tscn` | Root scene: wallpaper, top bar, and the current screen |
| `scenes/screens/` | One scene per screen: title, day intro, customer, kitchen, result, day end, ending |
| `scenes/ui/` | Reusable pieces: ingredient card, plate slot, stat meter, chips, rows |
| `scripts/autoload/game.gd` | Game state and flow (autoload `Game`) |
| `scripts/autoload/sfx.gd` | Sound effects (autoload `Sfx`) |
| `scripts/logic/meal.gd` | The rules: how a plate is scored and judged |
| `scripts/data/` | Ingredients, dishes, customers, and all the text |
| `theme/main_theme.tres` | Fonts, buttons, panels, meters |
| `assets/` | Pixel art, sounds, fonts |
| `art_src/` | Python scripts that generated the art and sounds |
| `docs/` | README screenshots (ignored by Godot, left out of builds) |

## Changing things

- **Add a topping:** add an entry to `scripts/data/ingredients.gd` and put a
  16x16 PNG with the same name in `assets/ingredients/`.
- **Add a customer:** add an entry to `scripts/data/customers.gd` and four
  32x32 portraits in `assets/customers/` named `<id>_idle.png`, `<id>_yum.png`,
  `<id>_sick.png` and `<id>_angry.png`.
- **Rewrite the jokes:** narration, reviews, tips and ranks are in
  `scripts/data/lines.gd`. Customer dialogue is in `customers.gd`.
- **Tune the difficulty:** points and suspicion formulas are in
  `scripts/logic/meal.gd`. Week length, customers per day, the nightly
  cooldown and delivery size are constants at the top of
  `scripts/autoload/game.gd`.
- **Replay the same week:** call `Game.new_run(12345)` with any seed.

### Exporting a build

`export_presets.cfg` has a **Windows Desktop** preset that packs everything
into a single `.exe`. In the editor, use **Project > Export** (Godot will offer
to download the export templates the first time). From a terminal:

```
godot --headless --path . --export-release "Windows Desktop" build/windows/JustDesserts.exe
```

### Regenerating the art

The art and sounds are ordinary PNG and WAV files, so you can simply replace
them. To regenerate them from the scripts instead (Python 3 with Pillow and
NumPy):

```
python3 art_src/make_art.py .
python3 art_src/make_sfx.py .
```

Art is drawn at its native size (16x16 toppings, 32x32 dishes and portraits,
12x12 icons) and scaled up in Godot. The project's default texture filter is
set to Nearest so it stays crisp.

## Credits

- Fonts: Jersey 10, Jersey 15 and Jersey 25 by The Soft Type Project Authors,
  under the SIL Open Font License 1.1 (`assets/fonts/OFL.txt`).
- Everything else was made for this project.
