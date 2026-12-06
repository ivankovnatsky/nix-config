let
  pinnedPaths = [
    "Library/Mobile Documents/iCloud~md~obsidian"
    "Library/Mobile Documents/com~apple~CloudDocs/Data/Infra"
  ];
  pathArgs = builtins.concatStringsSep " " (map (p: ''"$HOME/${p}"'') pinnedPaths);
in
{
  local.launchd.services.xattr-pin-notes = {
    enable = true;
    runAtLoad = true;
    keepAlive = false;
    # Missing folders are skipped so one absent path doesn't fail the job.
    command = "/bin/bash -c 'for p in ${pathArgs}; do if [ -d \"$p\" ]; then /usr/bin/xattr -w \"com.apple.fileprovider.pinned#PX\" 1 \"$p\"; fi; done'";
  };
}
