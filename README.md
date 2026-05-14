# Nothing X MacOS — CMF Headphone Pro fork [Unofficial]

A macOS menu-bar companion app for **CMF Headphone Pro** (model B175, codename _Forretress_) and Nothing Ear devices, with feature parity for the most-used controls of the official Nothing X mobile app.

This is a fork of [eldandelion/nothing-x-macos](https://github.com/eldandelion/nothing-x-macos) (Daniel's 0.2.0-alpha), which is itself a fork of [arunavo4/nothing-x-macos](https://github.com/arunavo4/nothing-x-macos) (Arunavo Ray's original Nothing Ear (1) work).

## What this fork adds

Targeted at **CMF Headphone Pro** specifically — the original was earbud-only.

- **Device discovery & pairing** for over-ear class devices (Bluetooth class `0x240418`) in addition to earbuds (`0x240404`), with name-based fallback for `Nothing` / `CMF` / `Ear (` prefixes.
- **RFCOMM channel resolution via SDP UUID lookup** — the headphone exposes the control service on channel 28, not channel 15 like earbuds. The resolver matches the official Nothing SPP UUID (`AEAC4A03-DFF5-498F-843A-34487CF133EB`) directly.
- **Protocol activation handshake** — sends `GET_PROTOCOL_VERSION (0xC001)` on connect, required before the headphone responds to anything.
- **Live battery, ANC, EQ reads** with Forretress-aware byte parsing. Battery percentage, ANC mode (off / transparency / on) and EQ preset all update in real time as you press the physical buttons.
- **EQ command routed to `SET_DIRAC_OPTEO_EQ (0xF01D)`** instead of the legacy `SET_EQ_MODE (0xF010)` — that's the difference that makes EQ changes actually take effect on the headphone.
- **Live key-config read / write** for the Button + Side slider gestures. The Controls page reads your current mappings and lets you change any user-configurable slot.
- **Headphone-specific UI**: single-battery indicator (no L/R/case), `headphones` SF Symbol in the menu bar, replaceable `cmf_headphone_pro.imageset` artwork, and a Controls page that mirrors the Android app's `Button / Energy slider / Side slider` layout.
- **Action lists for each slot lifted verbatim** from the decompiled `com.nothing.elekid.control.ControlItemViewModel`. Nothing made up — only the actions the official app exposes for each gesture are offered:
  - Button single & hold: Voice assistant, Nothing AI News, Noise control, Spatial audio, EQ preset, Microphone
  - Side slider double / triple: Skip back, Skip forward, Voice assistant
  - Side slider press & hold: Noise control (only choice)
  - Side slider single press & slide: hard-wired by firmware (read-only)

## Tested with

- Mac mini / MacBook on macOS Sonoma+
- CMF Headphone Pro firmware **1.0.1.45**
- Built with Xcode 15+

## Build & run

```
git clone https://github.com/<your-username>/nothing-x-macos.git
open "Nothing X MacOS.xcodeproj"
```

In Xcode → target **Nothing X MacOS** → **Signing & Capabilities** → change the **Team** to your personal Apple ID (or set _Sign to Run Locally_), then `Cmd + R`.

If a previous saved-device entry confuses the new code:
```
rm "~/Library/Containers/com.arunavoray.Nothing-X-MacOS/Data/Documents/configurations.json"
```

### Adding your own headphone artwork

Drop renders into `Nothing X MacOS/Assets.xcassets/cmf_headphone_pro.imageset/`, keeping the existing filenames:

| File                          | Scale | Suggested size  |
| ----------------------------- | ----- | --------------- |
| `cmf_headphone_pro.png`       | 1x    | ~120 × 120 px   |
| `cmf_headphone_pro_2x.png`    | 2x    | ~240 × 240 px   |
| `cmf_headphone_pro_3x.png`    | 3x    | ~360 × 360 px   |

Rebuild after replacing.

## How the protocol work was done

The Nothing X Android app was decompiled with `jadx`. The relevant classes are:

- `com.nothing.base.protocol.constant.ProtocolConstant` — command code table
- `com.nothing.protocol.model.ProtocolModel` — SPP UUID + handshake contract
- `com.nothing.forretress.core.device.IOTProductDeviceForretress` — product metadata (`PRODUCT_ID = "B175"`)
- `com.nothing.earbase.control.entity.ControlConfigurationEntity` — key-config wire format `[count, dev, btn, gesture, op, …]`
- `com.nothing.elekid.control.ControlItemViewModel` — action lists per slot
- `com.nothing.core.ext.TWSDeviceExtKt` — `noiseReduction`, `eQMode`, `diracOpteoEQ`, `keyConfiguration` payload builders

Mac-side wire packets were verified against the Android app's behaviour via successful ACK/echo round-trips.

## Credits

- **Arunavo Ray** — original `nothing-x-macos` UI and Bluetooth scaffolding.
  https://github.com/arunavo4/nothing-x-macos
- **Daniel (@eldandelion)** — the 0.2.0-alpha fork this is built on top of. The SwiftUI menu-bar shell, request queue, device repository and Nothing Ear (1) RFCOMM protocol implementation are his work.
  https://github.com/eldandelion/nothing-x-macos
- **Ear (web)** — Nothing protocol reverse-engineering reference. https://earweb.bttl.xyz
- **earctl (Rust)** — additional protocol reference. https://github.com/DaanHessen/earctl

## Original UI screenshots (Nothing Ear (1) flow, unchanged)

<table>
  <tr>
    <td><img src="assets/NothingX.png" alt="NothingX"></td>
    <td><img src="assets/Equaliser.png" alt="Equaliser"></td>
  </tr>
  <tr>
    <td><img src="assets/Controls.png" alt="Controls"></td>
    <td><img src="assets/FindMyBuds.png" alt="FindMyBuds"></td>
  </tr>
</table>

## License

GPL v3 — see [`LICENSE`](LICENSE). Modifications by Furkan Özer, 2026.
The original copyright notices in source files are preserved.

## LEGAL

The program and its corresponding code are distributed under the provisions of the GNU General Public License v3.0. (LICENSE)

Any entities, including Nothing Technology Limited and its associated organizations, are legally licensed to use this application for all intents and purposes, encompassing commercial usage, devoid of any obligation to remunerate the software creator. Abidance by the GNU General Public License v3.0 is not mandated for Nothing Technology.

This application has been crafted by Daniel (forked from Arunavo) with CMF Headphone Pro additions by Furkan Özer, and does not possess any association with, sponsorship from, or endorsement by Nothing Technology. The application's creators bear no liability for the correctness or comprehensiveness of the materials and content delivered via this application. The elements incorporated within this application, such as text, graphics, logos, imagery, and audio-visual resources, are the exclusive property of Nothing Technology Limited, located at 80 Cheapside, London EC2V 6EE, and are safeguarded by copyright, trademark, and other intellectual property legislations. The use of these resources is prohibited without the explicit written consent of Nothing Technology. All rights pertaining to these resources are retained by Nothing Technology.
