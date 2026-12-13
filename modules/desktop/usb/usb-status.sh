# Waybar JSON: mounted USB partitions (hidden when none).
lsblk -Jpo NAME,PATH,HOTPLUG,MOUNTPOINT,LABEL | jq -c '
  [.blockdevices[] | select(.hotplug == true) | .. | objects
   | select(.mountpoint != null) | "\(.label // .path)  \(.mountpoint)"]
  | if length == 0 then {text: ""}
    else {text: "󰕓 \(length)", tooltip: join("\n"), class: "mounted"} end'
