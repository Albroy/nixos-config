pkgs:
{
  name,
  list,
  actions,
  preview ? null,
  runtimeInputs ? [ ],
  tmuxKey ? null,
}:
let
  inherit (pkgs) lib;
  mk =
    part: text:
    pkgs.writeShellApplication {
      name = "${name}-${part}";
      inherit runtimeInputs text;
    };
  listBin = lib.getExe (mk "list" list);
  previewBin = lib.optionalString (preview != null) (lib.getExe (mk "preview" preview));
  actionsDir = pkgs.linkFarm "${name}-actions" (
    lib.mapAttrsToList (key: a: {
      name = key;
      path = lib.getExe (mk "action-${key}" a.run);
    }) actions
  );

  order = [ "enter" ] ++ lib.remove "enter" (lib.attrNames actions);
  exitKeys = lib.filter (k: actions.${k}.exit or false) order;
  loopKeys = lib.filter (k: !(actions.${k}.exit or false)) order;
  header = lib.concatStringsSep "  " (
    map (key: "${key}: ${actions.${key}.desc}") order ++ [ "ctrl-r: refresh" ]
  );

in
assert lib.assertMsg (actions ? enter) "fzfPicker ${name}: actions.enter is required";
pkgs.shellApp {
  inherit name;
  # Picker must be in home.packages
  passthru.tmuxBind = lib.optionalString (
    tmuxKey != null
  ) "bind -T pickers ${tmuxKey} display-popup -E -w 80% -h 70% -T ' ${name} ' ${name}";
  runtimeInputs = [
      pkgs.fzf
      pkgs.coreutils
      pkgs.gnused
    ];
    text = ''
      LIST=${lib.escapeShellArg listBin}
      PREVIEW=${lib.escapeShellArg previewBin}
      ACTIONS=${lib.escapeShellArg actionsDir}
      EXIT_KEYS=${lib.escapeShellArg (lib.concatStringsSep "," exitKeys)}
      LOOP_KEYS=(${lib.escapeShellArgs loopKeys})
      HEADER=${lib.escapeShellArg header}
    ''
    + builtins.readFile ./picker.sh;
}
