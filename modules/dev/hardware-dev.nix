{
  flake.modules.nixos.hardware-dev =
    { pkgs, lib, ... }:
    let
      serialRule =
        vendor: product:
        ''SUBSYSTEM=="tty", ATTRS{idVendor}=="${vendor}", ATTRS{idProduct}=="${product}", TAG+="uaccess", GROUP="dialout", MODE="0660"'';
    in
    {
      users.users.sean.extraGroups = [ "dialout" ];

      services.udev.extraRules = lib.concatStringsSep "\n" [
        ''SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ENV{ID_USB_INTERFACES}=="*:ff420?:*", TAG+="uaccess", MODE="0660"''
        (serialRule "10c4" "ea60")
        (serialRule "1a86" "7523")
        (serialRule "0403" "6001")
        (serialRule "303a" "1001")
      ];

      environment.sessionVariables.ARDUINO_BOARD_MANAGER_ADDITIONAL_URLS = "https://espressif.github.io/arduino-esp32/package_esp32_index.json";

      environment.systemPackages = [
        pkgs.android-tools
        pkgs.arduino-cli
        pkgs.arduino-ide
        pkgs.esptool
      ];
    };
}
