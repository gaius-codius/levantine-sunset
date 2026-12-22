# Levantine Sunset

Seven Omarchy themes: four places along the coast, at three depths.

**Batroun** is the coast; the Phoenician sea wall, sun going down over the water.
**Beirut** is the city after dark; warm lamplight on stone. **Tyre** is murex purple
on the harbour. Each comes in a soft depth and a near-black *Noir*. **Byblos** is the
morning: limestone and sea-glass, and the collection's one light theme.

Omarchy installs one theme per repository, so each of the seven has its own; this
repo is the collection and the generator that builds them.

| | |
|---|---|
| [![Batroun](previews/batroun.jpg)](https://github.com/gaius-codius/omarchy-batroun-theme) | **[Batroun](https://github.com/gaius-codius/omarchy-batroun-theme)**<br>The coast. The Phoenician sea wall at Ras el-Shaq’a, sun going down over the water.<br>`omarchy theme install https://github.com/gaius-codius/omarchy-batroun-theme` |
| [![Batroun Noir](previews/batroun-noir.jpg)](https://github.com/gaius-codius/omarchy-batroun-noir-theme) | **[Batroun Noir](https://github.com/gaius-codius/omarchy-batroun-noir-theme)**<br>Batroun with the lights out. The same ember and gold on near-black.<br>`omarchy theme install https://github.com/gaius-codius/omarchy-batroun-noir-theme` |
| [![Beirut](previews/beirut.jpg)](https://github.com/gaius-codius/omarchy-beirut-theme) | **[Beirut](https://github.com/gaius-codius/omarchy-beirut-theme)**<br>The city after dark. Warm lamplight on stone.<br>`omarchy theme install https://github.com/gaius-codius/omarchy-beirut-theme` |
| [![Beirut Noir](previews/beirut-noir.jpg)](https://github.com/gaius-codius/omarchy-beirut-noir-theme) | **[Beirut Noir](https://github.com/gaius-codius/omarchy-beirut-noir-theme)**<br>Beirut at the far end of the evening. The same clay and amber on near-black.<br>`omarchy theme install https://github.com/gaius-codius/omarchy-beirut-noir-theme` |
| [![Tyre](previews/tyre.jpg)](https://github.com/gaius-codius/omarchy-tyre-theme) | **[Tyre](https://github.com/gaius-codius/omarchy-tyre-theme)**<br>The harbour at dusk, dyed murex purple. Rose and ember on wine-dark.<br>`omarchy theme install https://github.com/gaius-codius/omarchy-tyre-theme` |
| [![Tyre Noir](previews/tyre-noir.jpg)](https://github.com/gaius-codius/omarchy-tyre-noir-theme) | **[Tyre Noir](https://github.com/gaius-codius/omarchy-tyre-noir-theme)**<br>Tyre after the lamps go out. The same rose and ember on near-black wine.<br>`omarchy theme install https://github.com/gaius-codius/omarchy-tyre-noir-theme` |
| [![Byblos](previews/byblos.jpg)](https://github.com/gaius-codius/omarchy-byblos-theme) | **[Byblos](https://github.com/gaius-codius/omarchy-byblos-theme)**<br>Morning on the old port. Terracotta and sea-glass on limestone; the light theme.<br>`omarchy theme install https://github.com/gaius-codius/omarchy-byblos-theme` |

## The two axes

Depth moves **luminance** only. Place moves **hue** only. Nothing moves both, so the
two are independent: both depths of a place share every accent, and at each depth
the places' grounds are matched in lightness, so only their hue tells them apart.

| theme | depth | accent | ground | cyan | blue | icons |
|---|---|---|---|---|---|---|
| Batroun | soft | `#E4744A` | `#11131B` | `#5CB6A8` | `#6F93E0` | `Yaru-red` |
| Batroun Noir | noir | `#E4744A` | `#080A0E` | `#5CB6A8` | `#6F93E0` | `Yaru-red` |
| Beirut | soft | `#E8A63F` | `#171118` | `#88ADA2` | `#92A0B9` | `Yaru-yellow` |
| Beirut Noir | noir | `#E8A63F` | `#0C080C` | `#88ADA2` | `#92A0B9` | `Yaru-yellow` |
| Tyre | soft | `#E06A66` | `#1C0F15` | `#7DB2AA` | `#9497DA` | `Yaru-magenta` |
| Tyre Noir | noir | `#E06A66` | `#0F070A` | `#7DB2AA` | `#9497DA` | `Yaru-magenta` |
| Byblos | day | `#B5502C` | `#EFEBE0` | `#2B7B74` | `#3F62A6` | `Yaru-sage` |

Batroun's ground leans blue and holds a present cyan and blue, because it is a coast.
Beirut's leans plum and pushes both toward grey, so nothing competes with the amber and
the screen reads as lit by one lamp. The cool keys are scaled ×1.25 and ×0.68 in Lab —
chroma only, hue and lightness held, so syntax highlighting keeps its relationships.

Tyre's grounds are Beirut's turned 32° toward red in Lab, chroma ×1.25, lightness held,
so the two cities sit at the same depth and differ only in dye. Byblos is the third
depth, `day`: a limestone ground with every colour darkened until it holds 3:1 on it.

## Terminals

Omarchy's terminal templates use `muted` as bright black, which is the colour most
shells and editors draw comments in. Here that is 1.4–1.6:1 on the dark grounds and 3:1
on Byblos, because `muted` is also the border and hover colour and has to stay faint
for those. So `build-pack.sh` writes each theme its own `ghostty.conf`, `kitty.conf`,
`alacritty.toml` and `foot.ini`, with a bright black that reads:

| | bright black | on its ground |
|---|---|---|
| Batroun / Batroun Noir | `#84798E` | 4.5 / 4.8 |
| Beirut / Beirut Noir | `#847A8F` | 4.6 / 4.9 |
| Tyre / Tyre Noir | `#8B7786` | 4.5 / 4.8 |
| Byblos | `#706873` | 4.5 |

For the dark themes that is `dark_foreground` lifted in Lab to 4.5:1 on the soft ground,
with hue and chroma held, and the same value at both depths. Byblos has its own value,
between its `muted` and its `dark_foreground`. Bold text uses
the bright palette, selected text stays in the foreground colour, and the cursor is
the accent. Everything that isn't a colour is copied from Omarchy's templates, so
when those change, `make_terms` in `build-pack.sh` has to follow by hand.

These configs apply only to themes you build yourself. Omarchy ignores terminal
configs in a theme installed from a git repository, since a terminal config names the
program it launches, and generates them from `colors.toml` instead, so the published
theme repos leave them out.

## Wallpapers

Four per theme, generated procedurally from each theme's own hex values — no source
photographs. `SEED` varies them per theme, so no two draw the same frame.

![All twenty-eight wallpapers](previews/wallpaper-matrix.jpg)

Rows are the four archetypes, in the order of the table below. Columns are the
seven themes: hue separates the places, depth separates each theme from its Noir,
and Byblos draws each scene by day.

| file | | mean grey, 0–255 (soft / noir / day) |
|---|---|---|
| `1-colonnade` | pointed arches cut from a dark wall, evening beyond | 36–44 / 29–37 / 147 |
| `2-ridge` | two rolling silhouettes against a horizon | 27–32 / 25–30 / 177 |
| `3-shaft` | one warm beam falling through the dark | 23–25 / 15–17 / — |
| `3-columns` | Byblos only: the Roman colonnade by the sea, its shadows on the paving | — / — / 187 |
| `4-scanline` | a horizon on a CRT, every third row dimmed | 47–52 / 45–50 / 184 |

Each filename starts with its theme's slug (`1-beirut-colonnade.jpg`). Omarchy shows
the current wallpaper from one path and its shell caches by path, so two themes
sharing a filename could leave the previous theme's wallpaper on screen.

The arcade in `1-colonnade` is pointed rather than Roman, each arch two arcs of radius
1.5× the half-span so they meet at a point. By day the view turns around: you stand in
the shaded arcade and look out at the sea.

## Boot and login screen

For users in the `wheel` group, Omarchy recolours the boot splash and the login screen
from whichever theme is applied. There is nothing extra to run.

## Building

`build-pack.sh` regenerates all seven themes and every wallpaper into
`~/.config/omarchy/themes/`.

```sh
./build-pack.sh                  # 3840x2160, all seven
ONLY="tyre byblos" ./build-pack.sh   # just these places; the rest keep their seeds
W=1280 H=720 ./build-pack.sh     # fast preview build
DEST=/tmp/try ./build-pack.sh    # somewhere other than the live themes
ASSETS_ONLY=1 ./build-pack.sh    # colours only, skip wallpapers
```

Palettes are the `p_batroun` / `p_beirut` / `p_tyre` / `p_byblos` functions, depths
`d_soft` / `d_black` / `d_day`. Change a hex, re-run, then `omarchy theme set "Beirut"`.
The shipped `preview.png` in each theme repo is a real desktop screenshot; a rebuild
leaves an existing one alone.

`candidates/` holds two wallpapers that were rendered and not used — a mashrabiya
lattice and a plaster wash — if the set ever wants a fifth.

## Optional: matching file-manager colours

`omarchy theme set` does touch GTK — `omarchy-theme-set-gnome` sets `color-scheme`,
`gtk-theme` and `icon-theme` on every switch — but `gtk-theme` is only ever
`Adwaita` or `Adwaita-dark`, so a theme's *colours* never reach GTK and every dark
theme yields an identical Nautilus. This theme ships an `icons.theme` so at least
the folder icons match its accent, which is the documented mechanism and travels
with the theme.

Carrying the actual colours needs a machine-level template, because there is no
sanctioned way to ship one inside a theme. It applies to **every** installed theme,
stock ones included — which is why it isn't in this repo:

    ~/.config/omarchy/themed/gtk.css.tpl        # the template
    ~/.config/gtk-4.0/gtk.css -> ~/.local/state/omarchy/current/theme/gtk.css

`omarchy-theme-set-templates` globs `~/.config/omarchy/themed/*.tpl`, so adding a
template makes every theme generate a `gtk.css` alongside its `btop.theme`; the
symlink points GTK at whichever theme is active. GTK reads its CSS at startup, so
restart an app to see a change (`nautilus -q`, then reopen). The template is in the
[collection repo](https://github.com/gaius-codius/levantine-sunset).

## Licence

MIT. See [LICENSE](LICENSE).
