# nm-steam-frame-auto-low-latency

NetworkManager dispatcher hook that turns on Valve's
[holo-realtek-firmware-toggles](https://github.com/evlaV/holo/tree/main/holo-realtek-firmware-toggles)
low-latency mode for the Steam Frame Wireless Adapter (USB `28de:2432`) while it is connected, and
turns it off again on disconnect.

- `up`: runs `set-low-latency-mode on` and turns off wpa_supplicant bgscan.
- `pre-down` / `down`: runs `reset`. Low-latency mode turns off `HW_SCAN`, so without the reset the
  adapter could not find the Frame again.

Set `PD_THRESH` at the top of `90-steam-frame-low-latency` to change the static packet detection
threshold. The default is `-75`, as in upstream; `0` keeps the driver's dynamic threshold.

## Install

```sh
git clone --recursive <repo> && cd nm-steam-frame-auto-low-latency
sudo ./install.sh              # sudo ./install.sh --uninstall
```

The upstream tool is a submodule in `vendor/holo`. `patches/` fixes the following:

- The p2p interface is not filtered out ([SteamOS#2983](https://github.com/ValveSoftware/SteamOS/issues/2983)).
- `iw set bitrates` causes a kernel oops when the adapter is not associated
  ([SteamVR-for-Linux#946](https://github.com/ValveSoftware/SteamVR-for-Linux/issues/946)).
- `-i <iface>` is added so the tool acts on a single adapter.
- `reset` now keeps going after a failing step.

## Debug

```sh
journalctl -t steam-frame-low-latency
sudo /usr/local/lib/nm-steam-frame-low-latency/holo-realtek-firmware-toggles -i wlan1 list
sudo /usr/local/lib/nm-steam-frame-low-latency/holo-realtek-firmware-toggles -i wlan1 reset
```
