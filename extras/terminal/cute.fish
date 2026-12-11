# cuteshell: cutecore prompt + greeting, only while cuteshell themes the apps (scheme.json "source": "cuteshell")
string match -q '*"source": "cuteshell"*' < ~/.local/state/caelestia/scheme.json 2>/dev/null; or return

set -gx STARSHIP_CONFIG (status dirname)/starship.toml

# picks the biggest layout the window fits (a 4x4 tile is ~37x8), so the prompt stays on screen
function fish_greeting
    set -l faces '(っ◕‿◕)っ' '(˶ᵔ ᵕ ᵔ˶)' 'ʕ•ᴥ•ʔ' '(=^･ω･^=)' '(づ｡◕‿‿◕｡)づ' '₍ᐢ. .ᐢ₎'
    set -l face (random choice $faces)
    set -l dir (status dirname)
    if test $COLUMNS -ge 85 -a $LINES -ge 19; and command -q fastfetch
        fastfetch --config ~/.config/fastfetch/config.jsonc --logo-type file --logo $dir/bunny.txt --logo-color-1 magenta --key-padding-left 5
        set_color --bold brmagenta; echo "  ♡ hi $USER! $face ♡  "(date '+%A, %B %-d'); set_color normal
    else if test $COLUMNS -ge 32 -a $LINES -ge 19
        set_color magenta; cat $dir/bunny.txt
        set_color --bold brmagenta; echo "  ♡ hi $USER! $face ♡"; set_color normal
    else if test $COLUMNS -ge 30 -a $LINES -ge 8
        set -l side '' "hi $USER! ♡" $face (date '+%a, %b %-d' | string lower) '𖦹 ׂ 𓈒🐇 ೀ' ''
        for i in (seq 6)
            set_color magenta; printf '%-13s  ' (sed -n "$i p" $dir/bunny-mini.txt)
            set_color --bold brmagenta; echo $side[$i]
        end
        set_color normal
    else
        set_color --bold brmagenta; echo "♡ hi $USER! $face"; set_color normal
    end
end
