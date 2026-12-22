#!/usr/bin/env bash
# Builds the Levantine Sunset pack: 4 places, 7 themes.
#   Batroun — the coast, sun into the sea.   Beirut — the lamplit city.
#   Tyre — murex purple on the harbour.      Byblos — limestone by morning, the one light theme.
# ONLY="tyre byblos" builds just those places' themes.
set -euo pipefail
W=${W:-3840} H=${H:-2160}
DEST=${DEST:-$HOME/.config/omarchy/themes}
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

# ---------------------------------------------------------------- palettes ---
# Batroun: ember + gold on indigo.   Beirut: clay + amber on the same indigo.
p_batroun() {
  accent="#E4744A"
  red="#E4744A"; yellow="#E8B25C"; orange="#EF8F52"; green="#A8B36A"
  cyan="#5CB6A8"; blue="#6F93E0"; magenta="#D98BA6"; brown="#6E4A3C"
  b_red="#F08A5F"; b_yellow="#F3C273"; b_green="#BAC57C"
  b_cyan="#71C9BB"; b_blue="#89A9EE"; b_magenta="#E8A0B9"
  b_black="#84798E"
  fg="#EDE3D6"; dark_fg="#6E6478"; light_fg="#C9BFB4"; bright_fg="#FFF8EE"
  border="rgba(e4744aee) rgba(e8b25cee) 45deg"
  burn="#6A3A4E"; glow="#C25F45"; lip="#EFAE66"; emberglow="#7A3A2E"
  icons="Yaru-red"
}
p_beirut() {
  accent="#E8A63F"
  red="#D9744E"; yellow="#E8A63F"; orange="#E28A42"; green="#A3AF62"
  cyan="#88ADA2"; blue="#92A0B9"; magenta="#CD87A2"; brown="#6B4A30"
  b_red="#E88A63"; b_yellow="#F2B855"; b_green="#B5C077"
  b_cyan="#9CBFB4"; b_blue="#A5B3CA"; b_magenta="#DC9BB4"
  b_black="#847A8F"
  fg="#F0E5D3"; dark_fg="#6D6478"; light_fg="#CBBFAB"; bright_fg="#FFF8EA"
  border="rgba(e8a63fee) rgba(d9744eee) 45deg"
  burn="#7A4530"; glow="#D2833A"; lip="#F2CB86"; emberglow="#6E4520"
  icons="Yaru-yellow"
}
p_tyre() {
  accent="#E06A66"
  red="#E06A66"; yellow="#E6AE5C"; orange="#EA8A5A"; green="#A4AE68"
  cyan="#7DB2AA"; blue="#9497DA"; magenta="#D27FB4"; brown="#6E4040"
  b_red="#EE817C"; b_yellow="#F1C075"; b_green="#B6C07C"
  b_cyan="#93C4BC"; b_blue="#A9ABE8"; b_magenta="#E197C6"
  fg="#F0E2DC"; dark_fg="#74606F"; light_fg="#CDBDB8"; bright_fg="#FFF5F2"
  border="rgba(e06a66ee) rgba(d27fb4ee) 45deg"
  burn="#6E2C46"; glow="#C4545E"; lip="#F0A383"; emberglow="#702A3A"
  icons="Yaru-magenta"
  b_black="#8B7786"
}
# Byblos is the light one. The collection's night ground becomes its ink, and
# the warm ramp drops in lightness until each colour reads on limestone.
p_byblos() {
  accent="#B5502C"
  red="#B5452F"; yellow="#966A0E"; orange="#B8601F"; green="#5F7A2C"
  cyan="#2B7B74"; blue="#3F62A6"; magenta="#A0487D"; brown="#7A5034"
  b_red="#BE5237"; b_yellow="#9F7208"; b_green="#65822C"
  b_cyan="#2D857D"; b_blue="#486CB2"; b_magenta="#A95387"
  fg="#2A2231"; dark_fg="#635A66"; light_fg="#4A4150"; bright_fg="#17121C"
  border="rgba(b5502cee) rgba(2b7b74ee) 45deg"
  burn="#EBCFAE"; glow="#F2BC8A"; lip="#FCEBC8"; emberglow="#E0A878"
  icons="Yaru-sage"
  b_black="#706873"
}
# ------------------------------------------------------------------ depths ---
# The ground is place-aware: Batroun leans blue (the sea), Beirut leans plum
# (lamplight on stone). Luminance is identical to the old shared base on every
# key -- only hue moves -- so the depth ladder and all contrast ratios hold.
# "Gentle" separation: the two grounds sit dE2000 4.66 apart, each ~2.3 from
# the old shared #14121A.
# Tyre is Beirut's ground turned ~30 degrees toward red in Lab, chroma x1.25,
# lightness held -- wine-dark rather than plum.
night_sky() { mode="dark"; sky2="#131228"; sky3="#2A2140"; }
d_soft() {
  night_sky
  case $PAL in
    batroun) bg="#11131B"; dbg="#0E1018"; dkbg="#0B0D14"; lbg="#191A27"
             muted="#373649"; sel="#35314B"; sky1="#090A13"; land="#080911";;
    beirut)  bg="#171118"; dbg="#140E16"; dkbg="#110B12"; lbg="#1F1824"
             muted="#3E3446"; sel="#3E3141"; sky1="#0D0811"; land="#0C070F";;
    tyre)    bg="#1C0F15"; dbg="#190C13"; dkbg="#16090F"; lbg="#28151F"
             muted="#4B2F3F"; sel="#492D39"; sky1="#13060E"; land="#11050C";;
  esac
  _m=${muted#\#}; inactive="rgba(${_m,,}aa)"
}
d_black() {
  night_sky
  case $PAL in
    batroun) bg="#080A0E"; dbg="#040509"; dkbg="#000000"; lbg="#10121A"
             muted="#2B2B3B"; sel="#272539"; sky1="#050510"; land="#020307";;
    beirut)  bg="#0C080C"; dbg="#060508"; dkbg="#000000"; lbg="#161017"
             muted="#322938"; sel="#2F2434"; sky1="#08050F"; land="#040307";;
    tyre)    bg="#0F070A"; dbg="#080407"; dkbg="#000000"; lbg="#1B0E14"
             muted="#3D2532"; sel="#3A202D"; sky1="#0F030D"; land="#070206";;
  esac
  _m=${muted#\#}; inactive="rgba(${_m,,}aa)"
}
# Day: limestone ground with a sea-glass cast in the selection. "Lighter"
# backgrounds step darker, as in Omarchy's stock light themes. The sky runs
# from morning blue down to the warm haze at the horizon; land is the sea.
d_day() {
  mode="light"
  case $PAL in
    byblos)  bg="#EFEBE0"; dbg="#E7E2D6"; dkbg="#DDD7C9"; lbg="#E6E1D4"
             muted="#8E8773"; sel="#BBC7BF"; sky1="#8FB4C4"; land="#4F7480"
             sky2="#B9CDD0"; sky3="#DCD9CB"; shade="#8F7F6C";;
  esac
  _m=${muted#\#}; inactive="rgba(${_m,,}aa)"
}

# ------------------------------------------------------------- image tools ---
grad() { # out height  "hex:span"... (last stop takes no span)
  local out=$1 h=$2; shift 2
  local -a cols=() wts=(); local s
  for s in "$@"; do cols+=("${s%%:*}"); [[ $s == *:* ]] && wts+=("${s#*:}"); done
  local n=${#cols[@]} total=0 i
  for ((i=0;i<n-1;i++)); do total=$(( total + wts[i] )); done
  local -a parts=()
  for ((i=0;i<n-1;i++)); do
    local sh=$(( h * wts[i] / total )); (( sh < 2 )) && sh=2
    magick -size 16x${sh} gradient:"${cols[i]}-${cols[i+1]}" "$TMP/p$i.miff"; parts+=("$TMP/p$i.miff")
  done
  magick "${parts[@]}" -append -resize "${W}x${h}!" +repage "$out"
}
grain() { magick "$1" \( +clone -fill grey50 -colorize 100 -attenuate 1.0 +noise Gaussian -colorspace Gray \) \
  -compose overlay -define compose:args=${2:-26} -composite "$TMP/gr.png" && mv "$TMP/gr.png" "$1"; }

sky() { # out  — the shared indigo night with this palette's burn low in it
  local skyh=$(( H * 84 / 100 )) landh=$(( H - H * 84 / 100 ))
  grad "$TMP/s.png" "$skyh" "$sky1:30" "$sky2:26" "$sky3:19" "$burn:13" "$glow:8" "$lip:4" "$lip"
  magick -size "${W}x${landh}" xc:"$land" "$TMP/l.png"
  magick "$TMP/s.png" "$TMP/l.png" -append -blur 0x$(( H / 700 )) "$1"
}
ridgepts() { # baseline_frac amp_frac freq phase
  awk -v W=$W -v H=$H -v b=$1 -v a=$2 -v f=$3 -v p=$4 'BEGIN{
    n=160; for(i=0;i<=n;i++){ t=i/n; x=W*t;
      y=H*(b + a*(0.62*sin(6.2831853*f*t+p) + 0.38*sin(6.2831853*f*1.73*t+p*2.3)));
      printf "%.0f,%.0f ", x, y }
    printf "%d,%d %d,%d", W, H, 0, H }'
}
mixw() { # colorA colorB weightB(0-100) -> #rrggbb   (-depth 8 or 16-bit hex breaks the parse)
  printf '#%s' "$(magick -size 1x1 xc:"$1" \( -size 1x1 xc:"$2" \) -compose blend \
    -define compose:args=$3 -composite -depth 8 -format '%[hex:p{0,0}]' info:)"; }

# ------------------------------------------------------------- wallpapers ----
# Byblos replaces shaft with columns: the Roman colonnade by the sea. Six columns, two still carrying
# their architrave, the rest broken at different heights. One sun, low on the
# left and a little behind them, so every shaft is lit on its left and every
# shadow falls the same way: right and toward you, as long as its column is tall.
column() { # out width height broken(0/1) seed  -> a column shaft with alpha
  local out=$1 cw=$2 ch=$3 br=$4 sd=$5 t=$(( $2*9/100 )) lo=$(( $2*30/100 ))
  # round shading: a bright band left of centre, falling to shade on the right
  magick \( -size "${lo}x$ch" gradient:"$stone_sh"-"$stone_hi" -rotate 90 -flop -resize "${lo}x$ch!" \) \
         \( -size "$(( cw-lo ))x$ch" gradient:"$stone_hi"-"$stone_dk" -rotate -90 -resize "$(( cw-lo ))x$ch!" \) +append "$TMP/cs.png"
  # fluting and the joints between drums, both faint
  local -a f=(); local i y
  for ((i=1;i<10;i++)); do f+=( -draw "line $(( cw*i/10 )),0 $(( cw*i/10 )),$ch" ); done
  for ((y=ch - ch*22/100 + sd*7; y>0; y-=cw*15/10 + sd*3)); do f+=( -draw "line 0,$y $cw,$((y+1))" ); done
  magick "$TMP/cs.png" \( -size "${cw}x$ch" xc:none -stroke "#3b2e1c" -strokewidth $(( W/1920 )) "${f[@]}" -channel A -evaluate multiply 0.16 +channel \) -composite "$TMP/cs.png"
  # shape: a slight taper, and for a broken one a chipped, sloping top
  local top="$t,0 $(( cw-t )),0"
  (( br )) && top="$t,$(( cw*35/100 )) $(( cw*30/100 )),$(( cw*12/100 )) $(( cw*45/100 )),$(( cw*28/100 )) $(( cw*62/100 )),0 $(( cw*80/100 )),$(( cw*18/100 )) $(( cw-t )),$(( cw*9/100 ))"
  magick -size "${cw}x$ch" xc:black -fill white -draw "polygon $top $(( cw-1 )),$(( ch-1 )) 0,$(( ch-1 ))" -alpha off "$TMP/cm.png"
  magick "$TMP/cs.png" "$TMP/cm.png" -alpha off -compose CopyOpacity -composite "$out"
}
block() { # x1 y1 x2 y2 -> -draw args for a lit stone block: top face, then shaded front
  local h=$(( ($4-$2)/3 ))
  printf -- '-fill\n%s\n-draw\nrectangle %d,%d %d,%d\n-fill\n%s\n-draw\nrectangle %d,%d %d,%d\n' \
    "$stone_hi" "$1" "$2" "$3" "$(( $2+h ))" "$stone_sh" "$1" "$(( $2+h ))" "$3" "$4"
}
columns_wall() { # outfile
  local stone="#E6DAC0" stone_hi="#F4ECDA" stone_sh="#C2B194" stone_dk="#9C8A6E"
  local hz=$(( H*60/100 )) fl=$(( H*80/100 ))
  magick -size "${W}x${hz}" gradient:"$sky1"-"$sky3" "$TMP/a.png"
  magick -size "${W}x$(( fl-hz ))" gradient:"$land"-"$(mixw "$land" "$sky3" 35)" "$TMP/b.png"
  magick -size "${W}x$(( H-fl ))" gradient:"$(mixw "$stone" "$lip" 30)"-"$(mixw "$stone" "$stone_sh" 45)" "$TMP/c.png"
  magick "$TMP/a.png" "$TMP/b.png" "$TMP/c.png" -append "$TMP/w.png"
  local cw=$(( W*32/1000 )) base=$(( H*80/100 ))
  local -a xs=(18 29 41 55 67 80) tops=(23 23 46 33 57 40)
  local i x t len dx dy
  # the paving runs to the sea's edge; a lit coping marks where it drops away
  local -a d=()
  magick "$TMP/w.png" -fill "$stone_hi" -draw "rectangle 0,$(( base-H/160 )) $W,$base" "$TMP/w.png"
  # shadows, all at one angle, drawn as a mask and softened
  local -a sm=()
  local sx=55 sy=14              # shadow run per 100 of column height
  for i in "${!xs[@]}"; do
    x=$(( W*xs[i]/100 )); t=$(( H*tops[i]/100 )); len=$(( base-t ))
    dx=$(( len*sx/100 )); dy=$(( len*sy/100 ))
    sm+=( -draw "polygon $((x-cw/2)),$base $((x+cw/2)),$base $((x+cw/2+dx)),$((base+dy)) $((x-cw/2+dx)),$((base+dy))" )
  done
  # the architrave's shadow joins the two whole columns' shadow ends
  local x0=$(( W*xs[0]/100 - cw )) x1=$(( W*xs[1]/100 + cw )) at=$(( H*23/100 - H*8/100 ))
  len=$(( base-at )); dx=$(( len*sx/100 )); dy=$(( len*sy/100 ))
  sm+=( -draw "polygon $((x0+dx)),$((base+dy-H/80)) $((x1+dx)),$((base+dy-H/80)) $((x1+dx+H/60)),$((base+dy+H/120)) $((x0+dx+H/60)),$((base+dy+H/120))" )
  magick -size "${W}x${H}" xc:black -fill white "${sm[@]}" -blur 0x$(( H/300 )) -alpha off -colorspace Gray "$TMP/sm.png"
  magick "$TMP/w.png" \( -size "${W}x${H}" xc:"$(mixw "$stone_dk" "$sky1" 25)" \) "$TMP/sm.png" -compose over -composite \
    "$TMP/w.png" -compose blend -define compose:args=62 -composite "$TMP/w.png"
  # columns: plinth, shaft, and a capital on the two that stand whole
  for i in "${!xs[@]}"; do
    x=$(( W*xs[i]/100 )); t=$(( H*tops[i]/100 ))
    local whole=0; (( tops[i] == 23 )) && whole=1
    column "$TMP/col$i.png" "$cw" $(( base-H/55-t )) $(( 1-whole )) "$i"
    mapfile -t d < <(block $((x-cw*7/10)) $((base-H/55)) $((x+cw*7/10)) $base)
    if (( whole )); then
      local -a e; mapfile -t e < <(block $((x-cw*8/10)) $((t-H/55)) $((x+cw*8/10)) $t); d+=( "${e[@]}" )
      d+=( -fill "$stone_sh" -draw "ellipse $x,$t $((cw*6/10)),$((H/150)) 0,180" )
    fi
    magick "$TMP/w.png" "$TMP/col$i.png" -geometry +$((x-cw/2))+$t -compose over -composite "${d[@]}" "$TMP/w.png"
  done
  # architrave across the two whole columns
  mapfile -t d < <(block $x0 $(( at )) $x1 $(( H*23/100 - H/55 )))
  magick "$TMP/w.png" "${d[@]}" -fill "#00000022" -draw "rectangle $x0,$(( H*23/100 - H/55 - H/200 )) $x1,$(( H*23/100 - H/55 ))" "$TMP/w1.png"
  grain "$TMP/w1.png" 22; magick "$TMP/w1.png" -quality 88 "$1"
}

make_walls() {
  local d=$1; mkdir -p "$d"
  # Retired wallpapers: horizon duplicated scanline's subject and brightness,
  # and ember gave up its slot to shaft. Drop them so a rebuild doesn't leave
  # six backgrounds behind. Named explicitly -- anything else in here is yours.
  rm -f "$d/1-horizon.jpg" "$d/3-ember.jpg"
  # Each wallpaper carries its theme's slug. The shell caches a wallpaper by
  # path, and every theme's current wallpaper lives at the same path under
  # ~/.local/state/omarchy/current/theme, so two themes sharing a filename
  # left the previous theme's image on screen after a switch.
  rm -f "$d/1-colonnade.jpg" "$d/2-ridge.jpg" "$d/3-shaft.jpg" "$d/4-scanline.jpg"
  # 1 — colonnade: pointed arches cut from a dark wall, evening beyond them.
  # The same arcade as the boot mark, at wallpaper scale. Replaces the old
  # horizon, which was the same subject as scanline at the same brightness.
  # sky() still runs: ridge is drawn on top of it.
  sky "$TMP/h.png"
  local n pitch aw top spring rr rise apex cbase i cx
  n=$(( 4 + SEED % 3 ))                 # 4-6 arches, so no two themes match
  cbase=$(( H*90/100 )); top=$(( H*40/100 ))
  if [[ $mode == light ]]; then
    # By day you stand in the shaded arcade and look out: sky, then the sea.
    magick -size "${W}x$(( H*68/100 ))" gradient:"$sky1"-"$sky3" "$TMP/csk.png"
    magick -size "${W}x$(( H*32/100 ))" gradient:"$land"-"$(mixw "$land" "$shade" 40)" "$TMP/clo.png"
    magick "$TMP/csk.png" "$TMP/clo.png" -append -blur 0x$(( H/400 )) "$TMP/cbehind.png"
  else
  magick -size "${W}x$(( H*62/100 ))" gradient:"$sky1"-"$burn" "$TMP/csk.png"
  magick -size "${W}x$(( H*38/100 ))" gradient:"$glow"-"$lip" "$TMP/clo.png"
  magick "$TMP/csk.png" "$TMP/clo.png" -append -blur 0x$(( H/90 )) \
    -channel RGB -evaluate multiply 0.70 +channel "$TMP/cbehind.png"
  fi
  local -a cd=()
  pitch=$(( W / n ))
  for ((i=0;i<n;i++)); do
    aw=$(( pitch*42/100 )); cx=$(( pitch*i + pitch/2 ))
    spring=$(( top + aw/2 )); rr=$(( aw*3/2 )); rise=$(( aw*112/100 ))
    apex=$(( spring - rise ))
    cd+=( -draw "path 'M $((cx-aw)),$cbase L $((cx-aw)),$spring A $rr,$rr 0 0 1 $cx,$apex A $rr,$rr 0 0 1 $((cx+aw)),$spring L $((cx+aw)),$cbase Z'" )
  done
  # A drawn mask keeps an opaque alpha channel and -composite would use THAT
  # instead of the greyscale, putting the overlay everywhere. Strip it.
  magick -size "${W}x${H}" xc:black -fill white -stroke none "${cd[@]}" \
    -blur 0x$(( H/900 )) -alpha off -colorspace Gray "$TMP/cwall.png"
  local wall=$dkbg; [[ $mode == light ]] && wall=$shade
  magick -size "${W}x${H}" xc:"$wall" "$TMP/cbehind.png" "$TMP/cwall.png" -composite "$TMP/w1.png"
  grain "$TMP/w1.png" 24
  magick "$TMP/w1.png" -quality 88 "$d/1-$slug-colonnade.jpg"
  # 2 — ridge: the same horizon behind two rolling silhouettes.
  # SEED shifts the wave phase so the four themes get different landforms.
  local far near p1 p2; far=$(mixw "$land" "$burn" 30); near="$land"
  p1=$(awk -v s=$SEED 'BEGIN{printf "%.3f", 0.9 + s*1.77}')
  p2=$(awk -v s=$SEED 'BEGIN{printf "%.3f", 3.1 + s*2.31}')
  magick "$TMP/h.png" \
    -fill "$far"  -draw "polygon $(ridgepts 0.70 0.055 1.6 $p1)" \
    -fill "$near" -draw "polygon $(ridgepts 0.82 0.045 2.4 $p2)" "$TMP/w2.png"
  grain "$TMP/w2.png" 26; magick "$TMP/w2.png" -quality 88 "$d/2-$slug-ridge.jpg"
  if [[ $PAL == byblos ]]; then
    rm -f "$d/3-$slug-shaft.jpg"
    columns_wall "$d/3-$slug-columns.jpg"
  else
  # 3 — shaft: one warm beam falling through the dark, and the dust it catches.
  # Takes over ember's role as the quiet dark option, and is the only vertical
  # composition in a set that is otherwise all horizontal bands.
  local o x1 x2 x3 x4
  o=$(( (SEED % 4 - 1) * 6 ))           # slides the beam across the frame; wraps after four
  x1=$(( W*(30+o)/100 )); x2=$(( W*(41+o)/100 ))
  x3=$(( W*(63+o)/100 )); x4=$(( W*(48+o)/100 ))
  magick -size "${W}x${H}" xc:black -fill white -stroke none \
    -draw "polygon $x1,0 $x2,0 $x3,$H $x4,$H" -blur 0x$(( W/26 )) \
    -alpha off -colorspace Gray "$TMP/sbeam.png"
  magick -size "${W}x${H}" gradient:"$lip"-"$burn" "$TMP/sbcol.png"
  magick "$TMP/sbcol.png" "$TMP/sbeam.png" -compose multiply -composite \
    -channel RGB -evaluate multiply 0.62 +channel "$TMP/sbeam2.png"
  if [[ $mode == light ]]; then
    # On a light ground the beam vanishes; let it cross a wall in shade instead.
    magick -size "${W}x${H}" gradient:"$(mixw "$shade" "$sky1" 25)"-"$shade" "$TMP/sbase.png"
    magick "$TMP/sbase.png" "$TMP/sbeam2.png" -compose screen -composite \
      "$TMP/sbeam2.png" -compose screen -composite "$TMP/w3.png"
  else
  magick -size "${W}x${H}" xc:"$bg" "$TMP/sbeam2.png" -compose screen -composite \
    -channel RGB -evaluate multiply 0.86 +channel "$TMP/w3.png"
  fi
  grain "$TMP/w3.png" 34
  magick "$TMP/w3.png" -quality 90 "$d/3-$slug-shaft.jpg"
  fi
  # 4 — scanline: the same scene on a CRT. Its own night-heavy sky, darker than
  # horizon's, so the sun and the dimmed rows carry the frame instead of the glow.
  local skyh=$(( H*82/100 )) landh sx sy sr
  landh=$(( H - skyh ))
  local nsky1=$sky1; [[ $mode == light ]] && nsky1=$(mixw "$sky1" "$land" 45)   # deeper blue, so the sun shows
  grad "$TMP/nsk.png" "$skyh" "$nsky1:36" "$sky2:27" "$sky3:19" "$burn:10" "$glow:5" "$lip:3" "$lip"
  magick -size "${W}x${landh}" xc:"$land" "$TMP/nld.png"
  magick "$TMP/nsk.png" "$TMP/nld.png" -append -blur 0x2 "$TMP/sc0.png"
  sx=$(( W * (50 + (SEED % 4 - 1)*7) / 100 )); sy=$(( H*70/100 )); sr=$(( H*55/1000 ))
  local sun=$lip vig=gray60
  if [[ $mode == light ]]; then sy=$(( H*34/100 )); sun="#FFEFC2"; vig=gray82; fi
  magick "$TMP/sc0.png" -fill "$sun" -stroke none -draw "circle $sx,$sy $((sx+sr)),$sy" "$TMP/sc1.png"
  magick "$TMP/sc1.png" \( +clone -blur 0x$((H/28)) \) -compose screen -composite "$TMP/sc2.png"
  magick -size 1x3 xc:white -fill gray62 -draw "point 0,2" "$TMP/scsl.png"
  magick "$TMP/sc2.png" \( -size "${W}x${H}" tile:"$TMP/scsl.png" \) -compose multiply -composite "$TMP/sc3.png"
  magick "$TMP/sc3.png" \( -size "${W}x${H}" radial-gradient:white-$vig -resize 150% \
    -gravity center -extent "${W}x${H}" \) -compose multiply -composite "$TMP/w4.png"
  grain "$TMP/w4.png" 14; magick "$TMP/w4.png" -quality 90 "$d/4-$slug-scanline.jpg"
}

# ---- unlock.png: the Plymouth boot logo. 800x188 to match every stock theme.
# omarchy-plymouth-set takes one static PNG plus two hex colours -- there is no
# animation slot, so this is a still mark: a sun half-risen on the horizon.
unlock_mark() { # outfile — the OMARCHY wordmark beneath a pointed arcade
  local out=$1 W2=800 H2=188 CX=400 base=116 sc=74
  local -a args=(); local i=0 spec x w top spring rr rise apex col
  # Every stock theme's unlock.png is the OMARCHY wordmark recoloured, so the
  # name belongs here. The arcade carries the theme; the wordmark stays quiet
  # underneath it, lowercase and widely tracked.
  #
  # Built on OPAQUE black: alpha comes from luminance at the end, so a filled
  # silhouette would vanish. Outlines catching light are the only thing that works.
  for spec in "-290 42 92" "-174 48 104" "-58 54 116" "58 54 116" "174 48 104" "290 42 92"; do
    set -- $spec
    x=$(( CX + $1 )); w=$(( $2 * sc / 100 )); top=$(( base - $3 * sc / 100 ))
    spring=$(( top + w ))
    # radius 1.5x the half-span makes the arcs meet at a point rather than
    # closing into a Roman semicircle
    rr=$(( w * 3 / 2 )); rise=$(( w * 112 / 100 )); apex=$(( spring - rise ))
    case $i in 0|5) col="$burn";; 1|4) col="$glow";; *) col="$lip";; esac
    args+=( -stroke "$col" -strokewidth 2 -draw "path 'M $((x-w)),$base L $((x-w)),$spring A $rr,$rr 0 0 1 $x,$apex A $rr,$rr 0 0 1 $((x+w)),$spring L $((x+w)),$base'" )
    i=$(( i + 1 ))
  done
  magick -size ${W2}x${H2} xc:black -fill none "${args[@]}" \
    -stroke "$accent" -strokewidth 2 -draw "line 96,$base 704,$base" \
    -stroke none -fill "$lip" -font Adwaita-Sans -pointsize 30 -kerning 13 \
    -gravity north -annotate +6+136 "omarchy" "$TMP/am0.png"
  magick "$TMP/am0.png" \( +clone -blur 0x9 \) -compose screen -composite \
    \( +clone -blur 0x22 \) -compose screen -composite "$TMP/am1.png"
  magick "$TMP/am1.png" \( +clone -colorspace Gray \) \
    -alpha off -compose CopyOpacity -composite "$out"
}

# ------------------------------------------------------------ colors.toml ----
make_colors() {
  cat > "$1" <<TOML
# $2 — from the Levantine Sunset collection.
# $3 on a $4 base.
mode = "$mode"

accent = "$accent"
selection = "$sel"
muted = "$muted"

background = "$bg"
dark_background = "$dbg"
darker_background = "$dkbg"
lighter_background = "$lbg"

foreground = "$fg"
dark_foreground = "$dark_fg"
light_foreground = "$light_fg"
bright_foreground = "$bright_fg"

hyprland_active_border = "$border"
hyprland_inactive_border = "$inactive"

red = "$red"
yellow = "$yellow"
orange = "$orange"
green = "$green"
cyan = "$cyan"
blue = "$blue"
magenta = "$magenta"
brown = "$brown"

bright_red = "$b_red"
bright_yellow = "$b_yellow"
bright_green = "$b_green"
bright_cyan = "$b_cyan"
bright_blue = "$b_blue"
bright_magenta = "$b_magenta"
TOML
}

# ------------------------------------------------------------- terminals ----
# Omarchy's terminal templates use `muted` for bright black, the colour most
# shells and editors draw comments in. Here that is 1.4-1.6:1 on the dark
# grounds and 3:1 on Byblos --
# muted is a border and hover colour, and has to stay faint for those. A theme
# that ships its own config wins over the template, so the four terminals get
# their own, with a bright black of their own: dark_fg lifted in Lab to 4.5:1
# on the soft ground (hue and chroma held), and the same value at both depths.
# Byblos sets its own, also 4.5:1, between its muted and its dark_fg.
# Everything that isn't a colour is copied from Omarchy's templates.
make_terms() { # dir
  local d=$1 s=${bg#\#}
  cat > "$d/ghostty.conf" <<CONF
background = $bg
foreground = $fg
cursor-color = $accent
cursor-text = $bg
selection-background = $sel
selection-foreground = $fg
bold-color = bright

palette = 0=$muted
palette = 1=$red
palette = 2=$green
palette = 3=$yellow
palette = 4=$blue
palette = 5=$magenta
palette = 6=$cyan
palette = 7=$light_fg
palette = 8=$b_black
palette = 9=$b_red
palette = 10=$b_green
palette = 11=$b_yellow
palette = 12=$b_blue
palette = 13=$b_magenta
palette = 14=$b_cyan
palette = 15=$bright_fg
CONF
  cat > "$d/kitty.conf" <<CONF
foreground $fg
background $bg
selection_foreground $fg
selection_background $sel

cursor $accent
cursor_text_color $bg

# Lets a reload change the background opacity, as Glassy windows do, since
# kitty only allows that when this is on from launch.
dynamic_background_opacity yes

active_border_color $accent
active_tab_background $accent

color0 $muted
color1 $red
color2 $green
color3 $yellow
color4 $blue
color5 $magenta
color6 $cyan
color7 $light_fg
color8 $b_black
color9 $b_red
color10 $b_green
color11 $b_yellow
color12 $b_blue
color13 $b_magenta
color14 $b_cyan
color15 $bright_fg
CONF
  cat > "$d/alacritty.toml" <<CONF
[colors]
draw_bold_text_with_bright_colors = true

[colors.primary]
background = "$bg"
foreground = "$fg"

[colors.cursor]
text = "$bg"
cursor = "$accent"

[colors.vi_mode_cursor]
text = "$bg"
cursor = "$accent"

[colors.search.matches]
foreground = "$bg"
background = "$yellow"

[colors.search.focused_match]
foreground = "$bg"
background = "$red"

[colors.footer_bar]
foreground = "$bg"
background = "$fg"

[colors.selection]
text = "$fg"
background = "$sel"

[colors.normal]
black = "$muted"
red = "$red"
green = "$green"
yellow = "$yellow"
blue = "$blue"
magenta = "$magenta"
cyan = "$cyan"
white = "$light_fg"

[colors.bright]
black = "$b_black"
red = "$b_red"
green = "$b_green"
yellow = "$b_yellow"
blue = "$b_blue"
magenta = "$b_magenta"
cyan = "$b_cyan"
white = "$bright_fg"
CONF
  cat > "$d/foot.ini" <<CONF
[main]
bold-text-in-bright=palette-based

[colors-dark]
foreground=${fg#\#}
background=$s
# Blur only applies while the background is see-through, as with Glassy windows,
# and foot reads it only at launch, so it is on from the start.
blur=yes
selection-foreground=${fg#\#}
selection-background=${sel#\#}

cursor=$s ${accent#\#}

regular0=${muted#\#}
regular1=${red#\#}
regular2=${green#\#}
regular3=${yellow#\#}
regular4=${blue#\#}
regular5=${magenta#\#}
regular6=${cyan#\#}
regular7=${light_fg#\#}

bright0=${b_black#\#}
bright1=${b_red#\#}
bright2=${b_green#\#}
bright3=${b_yellow#\#}
bright4=${b_blue#\#}
bright5=${b_magenta#\#}
bright6=${b_cyan#\#}
bright7=${bright_fg#\#}
CONF
}

# ---------------------------------------------------------------- preview ----
make_preview() { # dir title
  local d=$1 sw=$(( 1200 / 8 ))
  magick "$d/1-$slug-colonnade.jpg" -resize 1200x -gravity north -crop 1200x620+0+0 +repage "$TMP/pv.png"
  local strip=()
  for c in "$accent" "$red" "$yellow" "$green" "$cyan" "$blue" "$magenta" "$fg"; do
    magick -size ${sw}x80 xc:"$c" "$TMP/sw_${#strip[@]}.png"; strip+=("$TMP/sw_${#strip[@]}.png")
  done
  magick "${strip[@]}" +append "$TMP/ramp.png"
  magick "$TMP/pv.png" "$TMP/ramp.png" -append -quality 92 "$d/preview.png"
}

# ------------------------------------------------------------------ build ----
# place/depth, in build order. SEED follows this order, so new themes go on
# the end: the existing four keep their seeds and their landforms.
THEMES="batroun/soft batroun/black beirut/soft beirut/black tyre/soft tyre/black byblos/day"
SEED=0
for combo in $THEMES; do
    PAL=${combo%/*} DEPTH=${combo#*/}
    if [[ -n ${ONLY:-} && " $ONLY " != *" $PAL "* ]]; then SEED=$(( SEED + 1 )); continue; fi
    p_$PAL; d_$DEPTH
    case $DEPTH in soft|day) slug="$PAL";; *) slug="$PAL-noir";; esac
    dir="$DEST/$slug"; mkdir -p "$dir/backgrounds"
    case "$PAL/$DEPTH" in
      batroun/soft)  disp="Batroun";      acc="ember and gold"; bse="soft indigo";;
      batroun/black) disp="Batroun Noir"; acc="ember and gold"; bse="near-black indigo";;
      beirut/soft)   disp="Beirut";       acc="clay and amber"; bse="soft indigo";;
      beirut/black)  disp="Beirut Noir";  acc="clay and amber"; bse="near-black indigo";;
      tyre/soft)     disp="Tyre";         acc="murex rose and ember"; bse="wine-dark";;
      tyre/black)    disp="Tyre Noir";    acc="murex rose and ember"; bse="near-black wine";;
      byblos/day)    disp="Byblos";       acc="terracotta and sea-glass"; bse="limestone";;
    esac
    echo ">> $disp  ($slug)  [seed $SEED]"
    make_colors "$dir/colors.toml" "$disp" "$acc" "$bse"
    # omarchy-theme-set-gnome reads this and sets gsettings icon-theme;
    # without it every theme falls back to Yaru-blue.
    printf '%s\n' "$icons" > "$dir/icons.theme"
    make_terms "$dir"
    [[ ${ASSETS_ONLY:-0} == 1 ]] || make_walls "$dir/backgrounds"
    unlock_mark "$dir/unlock.png"
    # Generated with Omarchy's own tool so it matches the stock convention
    # exactly; same bg/text keys omarchy-plymouth-set-by-theme reads.
    # omarchy-plymouth-preview writes the file and then blocks on `imv` to
    # display it — it is an interactive tool. Shadow imv with a no-op so it
    # returns immediately in a batch build.
    mkdir -p "$TMP/shim"
    printf '#!/bin/sh\nexit 0\n' > "$TMP/shim/imv"; chmod +x "$TMP/shim/imv"
    PATH="$TMP/shim:$PATH" omarchy-plymouth-preview "$bg" "$fg" \
      "$dir/unlock.png" "$dir/preview-unlock.png" >/dev/null 2>&1 || \
      echo "     (plymouth preview unavailable — preview-unlock.png skipped)"
    # The shipped preview.png is a real 1800x1012 desktop screenshot, not a
    # generated crop -- a rebuild must not clobber it. make_preview only fills
    # in when there is nothing there, or when explicitly asked.
    if [[ ${GEN_PREVIEW:-0} == 1 || ! -f "$dir/preview.png" ]]; then
      make_preview "$dir/backgrounds"
      mv "$dir/backgrounds/preview.png" "$dir/preview.png"
    fi
    SEED=$(( SEED + 1 ))
done

# The theme picker caches previews in two layers and invalidates BOTH on
# directory mtimes alone -- omarchy-theme-switcher's symlink cache and
# omarchy-menu-images' rows/thumbnail cache. Overwriting preview.png in place
# never changes a directory's mtime, so the picker keeps serving the thumbnail
# it built the first time it saw the theme. Drop the caches; they rebuild on
# next open, and --lazy-thumbnails shows the full image meanwhile.
cache=${XDG_CACHE_HOME:-$HOME/.cache}/omarchy
rm -rf "$cache/theme-selector" "$cache/image-selector"

echo "done."
