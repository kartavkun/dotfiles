{ ... }:

{
  # Games (sdd1, NTFS)
  fileSystems."/mnt/Games" = {
    device = "/dev/disk/by-uuid/57B903F62D5611A1";
    fsType = "ntfs";
    options = [
      "rw"
      "uid=1000"
      "gid=100"
      "umask=0022"
      "nofail"
      "x-gvfs-show"
    ];
  };

  # SuckSomeDick (sda2, NTFS)
  fileSystems."/mnt/SuckSomeDick" = {
    device = "/dev/disk/by-uuid/CA148C0F148BFD27";
    fsType = "ntfs";
    options = [
      "rw"
      "uid=1000"
      "gid=100"
      "umask=0022"
      "nofail"
      "x-gvfs-show"
    ];
  };

  # Junk (sdb2, exFAT)
  fileSystems."/mnt/Junk" = {
    device = "/dev/disk/by-uuid/68E6-8F0E";
    fsType = "exfat";
    options = [
      "rw"
      "uid=1000"
      "gid=100"
      "umask=0022"
      "nofail"
      "x-gvfs-show"
    ];
  };
}
