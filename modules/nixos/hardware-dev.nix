# Hardware tinkering: user access to USB-serial adapters (ESP32, Arduino) and
# Android devices without root, plus the matching tools.
{ pkgs, lib, ... }:
let
  serialRule =
    vendor: product:
    ''SUBSYSTEM=="tty", ATTRS{idVendor}=="${vendor}", ATTRS{idProduct}=="${product}", TAG+="uaccess", GROUP="dialout", MODE="0660"'';
in
{
  users.users.sean.extraGroups = [ "dialout" ];

  services.udev.extraRules = lib.concatStringsSep "\n" [
    # Any Android device exposing an adb/fastboot interface
    ''SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ENV{ID_USB_INTERFACES}=="*:ff420?:*", TAG+="uaccess", MODE="0660"''
    (serialRule "10c4" "ea60") # Silicon Labs CP210x
    (serialRule "1a86" "7523") # WCH CH340
    (serialRule "0403" "6001") # FTDI FT232R
    (serialRule "303a" "1001") # Espressif built-in USB (ESP32-S3/C3)
  ];

  # Lets `arduino-cli core install esp32:esp32` work without editing
  # arduino-cli.yaml first. The core itself stays an imperative download.
  environment.sessionVariables.ARDUINO_BOARD_MANAGER_ADDITIONAL_URLS = "https://espressif.github.io/arduino-esp32/package_esp32_index.json";

  environment.systemPackages = [
    pkgs.android-tools
    pkgs.arduino-cli
    pkgs.arduino-ide
    pkgs.esptool
  ];
}
