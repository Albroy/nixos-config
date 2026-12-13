# Run on AC unplug: pick a profile from the battery level.
capacity=$(cat /sys/class/power_supply/BAT0/capacity)
if [ "$capacity" -ge 40 ]; then
  powerprofilesctl set balanced
else
  powerprofilesctl set power-saver
fi
