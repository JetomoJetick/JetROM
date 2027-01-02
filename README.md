> [!NOTE]
> **Project Status:** JetROM *Aether* is currently in active testing. Development is temporarily slowed down due to limited free time, but work on the port is ongoing and updates will follow soon. I have one working version on my phone and currently fixing main bugs to make it usable

<h1 align="center">
  <img loading="lazy" src="readme-res/bannerjetrom.png"/>
</h1>
<p align="center">
  <a href="https://github.com/JetomoJetick/JetROM/blob/sixteen-qpr2/LICENSE"><img loading="lazy" src="https://img.shields.io/github/license/JetomoJetick/JetROM?branch=sixteen-qpr2&style=for-the-badge&logo=github"/></a>
  <a href="https://github.com/JetomoJetick/JetROM/commits/sixteen-qpr2"><img loading="lazy" src="https://img.shields.io/github/last-commit/JetomoJetick/JetROM/sixteen-qpr2?style=for-the-badge"/></a>
  <a href="https://github.com/JetomoJetick/JetROM/stargazers"><img loading="lazy" src="https://img.shields.io/github/stars/JetomoJetick/JetROM?style=for-the-badge"/></a>
</p>
<p align="center">JetROM <i>Aether</i> is a work-in-progress custom firmware for Samsung Galaxy devices.</p>

<p align="center">
  <a href="https://github.com/JetomoJetick/JetROM/issues">🚀 Issues</a>
  •
  <a href="https://discord.gg/gh3tZus7WQ">💬 Discord</a>
  •
  <a href="https://github.com/JetomoJetick/JetROM/blob/sixteen-qpr2/CHANGELOG.md">📝 Changelog</a>
  •
  <a href="https://github.com/JetomoJetick/JetROM/blob/sixteen-qpr2/MAINTAINERS">🧑‍💻 Maintainers</a>
</p>

# What is JetROM Aether?
JetROM Aether is a work-in-progress custom firmware for Samsung Galaxy devices.

It is based on the latest and greatest iteration of Samsung's UX and includes additional features and tweaks to ensure the best possible experience out of the box.

It is built on the UN1CA build system, which handles automatic downloading and extraction of the base firmware, applying the required patches, and generating a flashable ZIP package for the target device.

JetROM Aether supports devices powered by the Exynos 9820 SoC (currently Galaxy S10 / `beyond1lte`).

Any form of contribution, suggestion, bug report, or feature request for the project is welcome.

# Features
### Core features:
- Based on the latest stable Galaxy S24+ firmware
- EROFS powered (in future)
- Galaxy S26 wallpapers/sounds included
- Galaxy AI support
  - Audio eraser
  - Browsing assist
  - Call assist
  - Drawing assist
  - Interpreter
  - Note assist
  - Now brief
  - Photo assist
  - Semantic search
  - Transcript assist
  - Writing assist
- High end animations
- Native/live blur support
- AOD clock transition support
- Adaptive color tone support
- Adaptive refresh rate support (HFR WIP — not supported on Galaxy S10 hardware)
- Extra brightness support
- Picture remaster support
- Object, shadow and reflection eraser support
- Image clipper support
- Multi user support
- Samsung DeX support*
- Camera privacy toggle support
- Debloated from useless system services/additional apps
- Dual Messenger available for all apps
- Custom FlipFont fonts support
- Outdoor mode support
- Auto PIN confirm with 4 digits
- [BluetoothLibraryPatcher](https://github.com/3arthur6/BluetoothLibraryPatcher) integrated
- [KnoxPatch](https://github.com/salvogiangri/KnoxPatch) integrated
- Extra CSC features enabled (Call recording, Hiya, Network speed in status bar, AltZLife)

\* DeX via HDMI not available for devices without USB-C DP support

### JetROM-exclusive features:
- Integrated OTA updates app (beta)
- Completely upstreamed kernels*
- FullAOD switch (faster AOD burn-in warning)
- Undervoltage settings
- Working ported NPU through stock S10 compiler (WIP)

\* Exynos9820

### UN1CA-exclusive features:
- Native/live blur toggle
- One UI Home animations option
- Vulkan renderer toggle
- Key attestation spoof ([TrickyStore](https://github.com/5ec1cff/TrickyStore)) options*
- Play Integrity Fix integrated
- Ability to hide installed apps ([Hide My Applist](https://github.com/Dr-TSNG/Hide-My-Applist))
- Ability to hide developer options
- Allow app downgrade toggle
- Allow installing apps with old targetSdk toggle
- Allow secure screenshot toggle
- Screenshot/screen recording detection toggle
- Unlimited backup storage on Google Photos
- Games FPS unlock toggle

\* Requires a valid keybox

# Licensing
This project is licensed under the terms of the [GNU General Public License v3.0](LICENSE). External dependencies might be distributed under a different license, such as:
- [android-tools](https://github.com/nmeum/android-tools), licensed under the [Apache License 2.0](https://github.com/nmeum/android-tools/blob/master/LICENSE)
- [apktool](https://github.com/iBotPeaches/Apktool), licensed under the [Apache License 2.0](https://github.com/iBotPeaches/Apktool/blob/master/LICENSE.md)
- [erofs-utils](https://github.com/sekaiacg/erofs-utils/), dual license ([GPL-2.0](https://github.com/sekaiacg/erofs-utils/blob/dev/LICENSES/GPL-2.0), [Apache-2.0](https://github.com/sekaiacg/erofs-utils/blob/dev/LICENSES/Apache-2.0))
- [img2sdat](https://github.com/xpirt/img2sdat), licensed under the [MIT License](https://github.com/xpirt/img2sdat/blob/master/LICENSE)
- [platform_build](https://android.googlesource.com/platform/build/) (ext4_utils, f2fs_utils, signapk), licensed under the [Apache License 2.0](https://source.android.com/docs/setup/about/licenses)

# Disclaimer

```cpp
#include <std_disclaimer.h>

/*
* Your warranty is now void.
*
* I am not responsible for bricked devices, dead SD cards,
* thermonuclear war, or you getting fired because the alarm app failed. Please
* do some research if you have any concerns about doing this to your device
* YOU are choosing to make these modifications, and if
* you point the finger at me for messing up your device, I will laugh at you.
*
* I am also not responsible for you getting in trouble for using any of the
* features in this ROM, including but not limited to Call Recording, secure
* flag removal etc.
*/
```

# Contributors (JetROM)
<a href="https://github.com/JetomoJetick/JetROM/graphs/contributors"><img loading="lazy" src="https://contrib.rocks/image?repo=JetomoJetick/JetROM&v=2"/></a>
# Contributors (ArtisanROM)
<a href="https://github.com/ArtisanROM/ArtisanROM/graphs/contributors"><img loading="lazy" src="https://contrib.rocks/image?repo=ArtisanROM/ArtisanROM"/></a>

# Credits:
* **[JetomoJetick](https://github.com/JetomoJetick)** for maintaining JetROM, porting Exynos 9820 `target`/`platform` configs, and redesigning the banner.
* **[ArtisanROM](https://github.com/ArtisanROM)** for the base Exynos 9820 device/platform work and patches.
- **[salvogiangri](https://github.com/salvogiangri)** for the UN1CA build system, OneUI patches, and general help and support while developing.
- **[ExtremeXT](https://github.com/ExtremeXT)** for helping me fix bugs and giving me support.
- **[GhasemzadehFard-Dev](https://github.com/GhasemzadehFard-Dev)** for helping fix many bugs I was not able to fix.
- **[Mesazane](https://github.com/Mesazane)** for testing and helping with the updaters design, and for updating and fixing KernelSU-Next on the Kernels.
- **[ricci205GTI](https://github.com/ricci205GTI)** for fixing motion photo and help with the x1s.
- **[immohammeeed](https://github.com/immohammeeed)** for creating the website for this project.
- **[3q5i](https://github.com/3q5i)** for support and ideas for the ROM.
- **[irvinhaha](https://github.com/irvinhaha)** for designing many banners and logos
- **[CiprianDinca](https://github.com/CiprianDinca9)** for custom ExtremeROM ringtones
- **[Dupazlasu/Milxnaq](https://github.com/milxnaq)** for fixing bluetooth on the S10x and much more
- More that I can't remember right now and will have to be added in the future

## Original UN1CA credits:
A special thanks goes to the following for their invaluable contributions in no particular order:
- **[ShaDisNX255](https://github.com/ShaDisNX255)** for his help, time and for his [NcX ROM](https://github.com/ShaDisNX255/NcX_Stock) which inspired this project
- **[DavidArsene](https://github.com/DavidArsene)** for his help and time
- **[paulowesll](https://github.com/paulowesll)** for his help and support
- **[Simon1511](https://github.com/Simon1511)** for his support and some of the device-specific patches
- **[ananjaser1211](https://github.com/ananjaser1211)** for troubleshooting and his time
- **[Fede2782](https://github.com/Fede2782)** for his contributions and help with Exynos/MTK support
- **[iDrinkCoffee](https://github.com/iDrinkCoffee-TG)** and **[RisenID](https://github.com/RisenID)** for their support
- **[LineageOS Team](https://www.lineageos.org/)** for their original [OTA updater implementation](https://github.com/LineageOS/android_packages_apps_Updater)
- *All the UN1CA project forks, contributors, testers and users ❤️*

# ArtisanROM Archive
- [ArtisanROM Archive Org](https://github.com/ArtisanROM-archive)
- [Old Sixteen branch](https://github.com/ArtisanROM-archive/ArtisanROM_old)

> [!NOTE]
> Project JetROM was made with the help of AI!!
