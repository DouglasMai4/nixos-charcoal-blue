{ config, lib, pkgs, ... }:

let
  hasVendor = vendor: lib.elem vendor config.charcoal.gpu.vendors;
in
{
  options.charcoal.gpu.vendors = lib.mkOption {
    type = lib.types.listOf (lib.types.enum [ "intel" "amd" "nvidia" ]);
    default = [ ];
    example = [ "intel" "nvidia" ];
    description = ''
      GPU vendors present in this machine. Only the drivers they need are
      installed. AMD is fully covered by Mesa and adds no packages.
    '';
  };

  config = lib.mkMerge [
    (lib.mkIf (hasVendor "intel") {
      hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
    })

    (lib.mkIf (hasVendor "nvidia") {
      services.xserver.videoDrivers = [ "nvidia" ];
      hardware.nvidia.open = lib.mkDefault true;
    })
  ];
}
