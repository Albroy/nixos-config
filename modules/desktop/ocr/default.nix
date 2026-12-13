{
  modules.homeManager.desktop =
    { pkgs, ... }:
    let
      ocr-copy = pkgs.writeShellApplication {
        name = "ocr-copy";
        runtimeInputs = with pkgs; [
          (tesseract.override {
            enableLanguages = [
              "fra"
              "eng"
            ];
          })
          imagemagick
          grim
          slurp
          hyprpicker
          wl-clipboard
          libnotify
          coreutils
        ];
        text = builtins.readFile ./ocr-copy.sh;
      };
    in
    {
      home.packages = [ ocr-copy ];
    };
}
