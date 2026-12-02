# Embedded / IoT development: programmers, debuggers, serial tools, emulation.
{ pkgs, user, ... }:
{
  home-manager.users.${user}.home.packages = with pkgs; [
    avrdude # AVR programmer
    dfu-util # Device firmware upgrade
    libcoap # CoAP library
    microcad
    minicom # Serial communication
    mosquitto # MQTT broker
    platformio
    probe-rs-tools # Debugging toolkit
    qemu # Machine emulator
    srecord # EEPROM load file tools
  ];
}
