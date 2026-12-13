# Main user identity, read by modules through `config.my.user`.
{ lib, ... }:

{
  options.my.user = {
    name = lib.mkOption {
      type = lib.types.str;
      description = "Unix login";
    };
    gitName = lib.mkOption {
      type = lib.types.str;
      description = "Git commit author name";
    };
    email = lib.mkOption {
      type = lib.types.str;
      description = "Git email (committer + allowed_signers)";
    };
    gitSigning = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Sign commits and tags with the SSH key";
    };
    signingKeyPath = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/home/alb/.ssh/id_ed25519.pub";
      description = "Absolute path to the public SSH signing key, read at build time.";
    };
  };
}
