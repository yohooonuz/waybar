#!/usr/bin/env bash

shopt -s nullglob
files=(
    /usr/share/applications/*.desktop
    /var/lib/flatpak/exports/share/applications/*.desktop
    "$HOME/.local/share/flatpak/exports/share/applications/"*.desktop
    "$HOME/.local/share/applications/"*.desktop
)
shopt -u nullglob

list_apps() {
    awk '
    function get_icon(ic, cat, nm,    s) {
      s = tolower(ic " " nm)

      if (s ~ /firefox/)                            return "ㅤ󰈹ㅤ"
      if (s ~ /brave/)                              return "ㅤ󰶚ㅤ"
      if (s ~ /kitty/)                              return "ㅤㅤ"
      if (s ~ /vscodium|nvim|vim|neovide|micro/)    return "ㅤㅤ"
      if (s ~ /yazi/)                               return "ㅤㅤ"
      if (s ~ /spotify|music/)                      return "ㅤㅤ"
      if (s ~ /btop/)                               return "ㅤㅤ"
      if (s ~ /easyeffects/)                        return "ㅤㅤ"
      if (s ~ /virtual/)                            return "ㅤㅤ"
      if (s ~ /wireshark/)                          return "ㅤㅤ"
      if (s ~ /zenmap/)                             return "ㅤ󰈈ㅤ"
      if (s ~ /ai/)                                 return "ㅤ󰚩ㅤ"
      if (s ~ /git/)                                return "ㅤㅤ"

      cat = tolower(cat)
      if (cat ~ /webbrowser|network/)               return "ㅤㅤ"
      if (cat ~ /development/)                      return "ㅤㅤ"
      if (cat ~ /audiovideo|audio|video/)           return "ㅤㅤ"
      if (cat ~ /audio/)                            return "ㅤ󰗅ㅤ"
      if (cat ~ /video/)                            return "ㅤㅤ"
      if (cat ~ /game/)                             return "ㅤㅤ"
      if (cat ~ /graphics/)                         return "ㅤㅤ"
      if (cat ~ /office/)                           return "ㅤㅤ"
      if (cat ~ /system|settings/)                  return "ㅤㅤ"

      return "ㅤ󰌽ㅤ"
    }

    function flush() {
      if (file == "" || name == "") return
      if (hidden) {
        delete apps[name]
        delete icons[name]
      } else {
        apps[name] = file
        icons[name] = get_icon(icon, cat, name)
      }
    }

    FNR == 1 { flush(); file = FILENAME; name = ""; icon = ""; cat = ""; hidden = 0; in_entry = 0 }
    /^\[/    { in_entry = ($0 == "[Desktop Entry]"); next }
    in_entry && /^Name=/ && name == ""       { name = substr($0, 6) }
    in_entry && /^Icon=/ && icon == ""       { icon = substr($0, 6) }
    in_entry && /^Categories=/ && cat == ""  { cat = substr($0, 12) }
    in_entry && /^(NoDisplay|Hidden)=true/   { hidden = 1 }

    END {
      flush()
      for (n in apps) print n "\t" icons[n] "  " n "\t" apps[n]
    }
  ' "${files[@]}" | sort -f -t $'\t' -k1,1
}

selected=$(list_apps |
    fzf --delimiter=$'\t' \
        --with-nth=2 \
        --prompt="  ~>  " \
        --layout=reverse \
        --border=rounded \
        --margin=4% \
        --color="bg:#1e1e2e,bg+:#24273a,fg:#b4befe,fg+:#b7bdf8" \
        --color="hl:#f38ba8,hl+:#a6e3a1,info:#f9e2af,prompt:#89b4fa" \
        --color="pointer:#89dceb,spinner:#89dceb" \
        --color="border:#cba6f7" |
    cut -f3)

if [ -n "$selected" ]; then
    setsid -f gtk-launch "$(basename "$selected")" >/dev/null 2>&1
fi
