# dev4fun-overlay
Ikonopistsev personal gentoo overlay

## Usage

```
emerge --ask app-portage/layman
layman -o https://raw.githubusercontent.com/ikonopistsev/dev4fun-overlay/master/overlay-dev4fun.xml -f -a dev4fun
```

## Binary packages

Every package that installs prebuilt upstream binaries (`*-bin`, vendor
drivers) inherits `clamav-scan.eclass`, last in the `inherit` line. It adds
`USE=clamav` (on by default) and scans the unpacked files with `clamscan`
before install; a detection or a failed scan aborts the merge.

Only the one-shot scanner is used, no ClamAV service has to run. Refresh the
signatures by hand before merging: `sudo freshclam`.
