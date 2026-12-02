{ ... }:

{
  xdg.configFile."karabiner/karabiner.json".text = builtins.toJSON {
    global = {
      show_in_menu_bar = false;
    };
    profiles = [
      {
        name = "Default";
        selected = true;
        complex_modifications = {
          rules = [
            {
              description = "Caps Lock to cmd+alt+ctrl and Escape on tap";
              manipulators = [
                {
                  type = "basic";
                  from = {
                    key_code = "caps_lock";
                    modifiers = { optional = [ "any" ]; };
                  };
                  to = [
                    {
                      key_code = "left_command";
                      modifiers = [ "left_control" "left_option" ];
                    }
                  ];
                  to_if_alone = [
                    { key_code = "escape"; }
                  ];
                }
              ];
            }
          ];
        };
      }
    ];
  };
}