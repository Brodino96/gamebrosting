{
  facterReportPath,
  lib,
  pkgs,
  ...
}: let
  report =
    if builtins.pathExists facterReportPath
    then builtins.fromJSON (builtins.readFile facterReportPath)
    else {};
  cpus = report.hardware.cpu or [];
  firstCpu =
    if cpus != []
    then builtins.head cpus
    else {};
  cpuFeatures = firstCpu.features or [];
  hasCpuFeature = feature: builtins.elem feature cpuFeatures;
  cpuFamily = firstCpu.family or 0;
  cpuModel = firstCpu.model or 0;
  isZen4Plus =
    (firstCpu.vendor_name or "")
    == "AuthenticAMD"
    && ((cpuFamily == 25 && cpuModel >= 96) || cpuFamily >= 26);
  detectedArch =
    if isZen4Plus
    then "zen4"
    else if hasCpuFeature "avx512f" && hasCpuFeature "avx512bw" && hasCpuFeature "avx512vl"
    then "x86_64-v4"
    else if hasCpuFeature "avx2" && hasCpuFeature "fma" && hasCpuFeature "bmi1" && hasCpuFeature "bmi2"
    then "x86_64-v3"
    else if hasCpuFeature "sse4_2" && hasCpuFeature "popcnt" && hasCpuFeature "ssse3"
    then "x86_64-v2"
    else null;
  kernelAttr = "linuxPackages-cachyos-latest-lto${lib.optionalString (detectedArch != null) "-${detectedArch}"}";
in {
  boot.kernelPackages =
    if lib.hasAttr kernelAttr pkgs.cachyosKernels
    then pkgs.cachyosKernels.${kernelAttr}
    else pkgs.cachyosKernels.linuxPackages-cachyos-latest;

  warnings = lib.optional (!(builtins.pathExists facterReportPath)) ''
    GameBrosting: hosts/gamebrosting/facter.json is missing.
    CachyOS kernel selection will use the generic latest package until hardware facts are generated.
  '';
}
