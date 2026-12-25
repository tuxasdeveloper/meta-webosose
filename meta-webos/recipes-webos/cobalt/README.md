# YouTube TV (Cobalt)

YouTube TV as a native webOS app, built from [Cobalt](https://github.com/youtube/cobalt) 27 LTS with the webOS port in [cobalt-webos](https://github.com/tuxasdeveloper/cobalt-webos).

| App list | Account page | Video |
|---|---|---|
| ![webOS app list with YouTube (Cobalt)](https://raw.githubusercontent.com/tuxasdeveloper/cobalt-webos/main/docs/images/app-list.jpg) | ![YouTube TV account page](https://raw.githubusercontent.com/tuxasdeveloper/cobalt-webos/main/docs/images/account.jpg) | ![A video playing full screen](https://raw.githubusercontent.com/tuxasdeveloper/cobalt-webos/main/docs/images/video.jpg) |

Screenshots from a QEMU virtual machine. The video is [Big Buck Bunny](https://peach.blender.org), © Blender Foundation, CC BY 3.0.

## Recipes

| File | What it builds |
|---|---|
| `com.webos.app.youtube.cobalt_1.0.0.bb` | The app: description, icon and launcher |
| `cobalt-starboard_27.lts.30.bb` | The Evergreen loader with the webOS platform |
| `cobalt-evergreen_7.30.2.bb` | The prebuilt Evergreen core (QA build) |
| `cobalt-source.inc` | Fetches the pinned part of the Cobalt source |
| `cobalt-webos.inc` | Fetches the webOS port |

## Build

The app is in `webos-image` for `raspberrypi5` and `qemux86-64` by default:

```sh
bitbake webos-image
```

The first build fetches the Cobalt source from GitHub and Chromium's Git server and keeps it in `DL_DIR`.

## Options

Set these in `webos-local.conf`.

| Setting | Effect |
|---|---|
| `WEBOS_YOUTUBE_COBALT = "0"` | Leave YouTube out of the image |
| `PACKAGECONFIG:remove:pn-cobalt-starboard = "gmp"` | Play through PulseAudio and Cobalt's own decoders, VP9 and Opus only |
| `COBALT_DEVICE_BRAND`, `COBALT_DEVICE_MODEL`, `COBALT_DEVICE_MODEL_YEAR`, `COBALT_DEVICE_INTEGRATOR` | What the app reports to YouTube about the device |
| `COBALT_SOURCE_URI`, `COBALT_SOURCE_SHA256` | Build from your own source bundle instead of fetching |

The app's icon is YouTube's own, downloaded from Google when building. It is Google's trademark, so follow YouTube's brand rules before you ship it.

The core's recipe is marked `CLOSED` because the release archive has no license inventory. Check its redistribution terms before you ship an image with it.
