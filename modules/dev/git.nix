{ config, lib, ... }:

let
  user = config.my.user;
  keyPath = user.signingKeyPath;
  hasKey = keyPath != null && builtins.pathExists keyPath;
in
{
  modules.homeManager.dev =
    { config, ... }:
    lib.mkMerge [
      {
        programs.git = {
          enable = true;
          settings = {
            user.name = user.gitName;
            user.email = user.email;
          };
        };
      }

      (lib.mkIf user.gitSigning {
        assertions = [
          {
            assertion = hasKey;
            message = ''
              my.user.gitSigning = true, but the public key was not found:
                my.user.signingKeyPath = ${toString keyPath}
            '';
          }
        ];

        programs.git.signing = {
          format = "ssh";
          key = keyPath;
          signByDefault = true;
        };

        programs.git.settings = {
          gpg.ssh.allowedSignersFile = "${config.home.homeDirectory}/.ssh/allowed_signers";
          tag.gpgsign = true;
        };

        home.file.".ssh/allowed_signers" = lib.mkIf hasKey {
          text = "${user.email} ${lib.trim (builtins.readFile keyPath)}\n";
        };
      })
    ];
}
