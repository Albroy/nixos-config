# Based on screenshot.sh ML4W / hyprwm-contrib (grimblast).

dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
file="$dir/screenshot_$(date +%Y%m%d_%H%M%S).png"
export GRIMBLAST_EDITOR=pinta

menu() {
  local prompt=$1
  shift
  printf '%s\n' "$@" | rofi -dmenu -i -no-show-icons -p "$prompt" || true
}

when=$(menu "Capture" "Immédiat" "Différé")
[[ -n "$when" ]] || exit 0

delay=0
if [[ "$when" == "Différé" ]]; then
  d=$(menu "Délai" "5s" "10s" "20s" "30s" "60s")
  [[ -n "$d" ]] || exit 0
  delay=${d%s}
fi

case "$(menu "Zone" "Tout" "Écran actif" "Sélection")" in
  "Tout") target=screen ;;
  "Écran actif") target=output ;;
  "Sélection") target=area ;;
  *) exit 0 ;;
esac

case "$(menu "Action" "Copier" "Enregistrer" "Copier + enregistrer" "Éditer")" in
  "Copier") action=copy ;;
  "Enregistrer") action=save ;;
  "Copier + enregistrer") action=copysave ;;
  "Éditer") action=edit ;;
  *) exit 0 ;;
esac

while ((delay > 0)); do
  if ((delay > 10)); then
    notify-send -t 1000 "Capture dans ${delay} s"
    sleep $((delay - 10))
    delay=10
  fi
  notify-send -t 900 "Capture dans ${delay} s"
  sleep 1
  delay=$((delay - 1))
done

sleep 0.3
mkdir -p "$dir"
if [[ "$action" == copy ]]; then
  grimblast --notify copy "$target"
else
  grimblast --notify "$action" "$target" "$file"
fi
