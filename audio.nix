
{ config, pkgs, ... }:

{
  services.pipewire = {
    enable = true;

    alsa = {
      enable = true;
      support32Bit = true;
    };

    pulse.enable = true;

    wireplumber.enable = true;

    # Persistent virtual Line-In sink and loopback.
    extraConfig.pipewire."99-linein" = {
      "context.objects" = [
        {
          factory = "adapter";
          args = {
            "factory.name" = "support.null-audio-sink";
            "node.name" = "Line-In";
            "node.description" = "Motherboard Line-In";
            "media.class" = "Audio/Sink";
            "audio.position" = [ "FL" "FR" ];
            "monitor.channel-volumes" = true;
            "object.linger" = true;
          };
        }
      ];

      "context.modules" = [
        {
          name = "libpipewire-module-loopback";
          args = {
            "capture.props" = {
              "node.name" = "linein_capture";
              "node.description" = "Motherboard Line-In Capture";

              # Match the hardware source using stable properties.
              "target.object" = "alsa_input.pci-0000_00_1f.3.analog-stereo";

              "stream.capture.sink" = false;
              "node.passive" = false;
            };

            "playback.props" = {
              "node.name" = "linein_virtual_feed";
              "target.object" = "Line-In";
              "node.passive" = false;
            };
          };
        }

        {
          name = "libpipewire-module-loopback";
          args = {
            "capture.props" = {
              "node.name" = "linein_virtual_monitor";
              "target.object" = "Line-In";
              "stream.capture.sink" = true;
              "node.passive" = false;
            };

            "playback.props" = {
              "node.name" = "linein_soundblaster_playback";

              # Sound Blaster playback target.
              "target.object" =
                "alsa_output.usb-Creative_Technology_Ltd_Sound_Blaster_Play__3_00170379-00.analog-stereo";

              "node.passive" = false;
            };
          };
        }
      ];
    };
  };
}
