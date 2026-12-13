# Based on https://github.com/anshifmonz

lang="${OCR_LANG:-fra+eng}"

hyprpicker -r -z &
picker=$!
trap 'kill "$picker" 2>/dev/null || true' EXIT
sleep 0.1

region=$(timeout 15 slurp -b "#00000080" -c "#888888ff" -w 1) || exit 0
kill "$picker" 2>/dev/null || true

text=$(grim -g "$region" - \
  | magick - -colorspace Gray -normalize -contrast-stretch 2% -sharpen 0x1.0 -resize 200% png:- \
  | tesseract - stdout -l "$lang" --psm 6 2>/dev/null)

if [[ -z "${text//[[:space:]]/}" ]]; then
  notify-send -t 2000 "OCR" "Aucun texte reconnu"
  exit 0
fi

printf '%s' "$text" | wl-copy
notify-send -t 2000 "OCR : texte copié" "$(printf '%s' "$text" | head -c 120)"
