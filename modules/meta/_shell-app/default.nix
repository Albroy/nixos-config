pkgs: args:
pkgs.writeShellApplication (
  args
  // {
    text = builtins.readFile ./utils.sh + "\n" + args.text;
  }
)
