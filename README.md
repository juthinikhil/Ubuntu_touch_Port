# Ubuntu Touch (`24.04-2.x`, Halium 12) for Google Pixel 3 (`blueline`)

WIP Halium 12 adaptation for Google Pixel 3 (`blueline`) on an **Android 12 (`SP1A.210812.016.C2`)** base with a `lineage-19.1` (`4.9.337+`) AppArmor kernel.

## Current Status

- **Working:** Boot / A/B slot switching, unified UBports recovery, Adreno 630 GLES 3.2 + HWC 2.3 (`1080x2160`), `lomiri-system-compositor` (`--disable-overlays=true`) + `lomiri`, `fts` touchscreen, USB ADB (`usb-moded` + `adbd-debug`), Wi-Fi (`qcacld-3.0` `wlan0` auto-bringup via `wifi-hal-bringup.service`).
- **Workarounds / WIP:**
  - `sensorfwd.service` is masked (`/dev/null`) to prevent 25s `com.nokia.SensorService` D-Bus timeouts while debugging the Halium binder sensor backend.
  - `start-android-container` bind-mounts `/usr/local/bin/vndservicemanager_ok` (not included in repo — see below) over `/android/vendor/bin/vndservicemanager` to bypass stock API-31 SELinux assertions on AppArmor kernels.
- **Untested / Broken:** Audio (`pulseaudio` fails with `snd-soc-sdm845` card mismatch & `org.bluez` startup timeout), Bluetooth, cellular calls/SMS, camera, sensors.

## Kernel Patches (`patches/kernel/`)

Applied on top of `LineageOS/android_kernel_google_msm-4.9` (`lineage-19.1`, commit `b4678afcb`):

- `0001-halium12-add-Ubuntu-Touch-AppArmor-adaptation-for-bl.patch`
- `0002-halium12-enable-autofs4-bluetooth-profiles-syn_cooki.patch`
- `0003-apparmor-fix-clang-Wparentheses-equality-in-domain.c.patch`
- `0004-apparmor-replace-VLAIS-with-SHASH_DESC_ON_STACK-for-.patch`
- `0005-halium12-enable-BT_HCIVHCI-for-bluebinder.patch`
- `0006-halium12-binder-allow-txn_security_ctx-when-SELinux-.patch`

Before building elsewhere, clone `LineageOS/android_kernel_google_msm-4.9` (`lineage-19.1`) into `kernel/`, apply `patches/kernel/*.patch` (`git am`), or point `deviceinfo_kernel_source` in `deviceinfo` to your pushed kernel fork.

## `vndservicemanager` Note

Pixel 3's vendor `/vendor/bin/vndservicemanager` aborts when `selinux_status_open()` fails under AppArmor, blocking `hwcomposer@2.3` (`display.qservice`) and `citadeld`. The clean long-term fix is building AOSP `vndservicemanager` (or a Halium shim) with SELinux checks disabled and installing it to `/usr/local/bin/vndservicemanager_ok` (which `overlay/system/usr/libexec/lxc-android-config/start-android-container` bind-mounts if present).

## Building

```bash
./build.sh
```
