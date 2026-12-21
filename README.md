# Leonida Motors — Car Dealership on the In-Game Phone + Odometer

**English version (miles)** · Version 2026-12-21

> Leonida Motors is an app on the game's own phone: a car store with the 172 models the game lets you keep in a garage.

---

## What's new in this version

- **Car photos are now fetched by `Fetch-Fotos.py`.** The installer copies `Fetch-Fotos.py` and `gtabase-vehicles.json` into `concessionaria\` and runs the script from there (with the game closed). If the photos are already present (`concessionaria\fotos\fotos.js`), it skips. No more `DOWNLOAD-PHOTOS.cmd` or the GTA Wiki prompt.
- **Store logo is now `logo.png`** (replaces `marca.svg`).
- **Fixed: the app did not show up on some players' phones.** Causes found and fixed:
  - The phone was only turned on by environment variables, and a launcher opened before the install did not see them. The DLL now also turns on through `mods\larp_phone_web.txt`, which the installer writes.
  - The new Americas Launcher uses an extra mods folder (`LARP_MODS_DIR`, usually `%LOCALAPPDATA%\larp\mods`) that VODKA reads **before** `mods\`. An old `larp_phone_web.dll` there hid ours. The installer now replaces that one too (the old one goes to `Leonida Motors-backup\`).
  - The installer only looked at the VODKA built by the Americas Launcher. It now also finds the release downloaded by the launcher, the linked copy and the VODKA launcher's copy, and installs into all of them.
  - When ViceHook was in the launcher's mods folder (for example, installed with Kerosene), the store and the plugin used different folders and the purchase never arrived. They now use the same one.
- The phone log (`logs\larp-phone-web.log`) now says why the app stayed off.
- Checked with VODKA 0.7.7.
- **Already have the 2026-12-17 version?** Just run `INSTALL.cmd` over it. Purchases and mileage stay.

---

## What it is

Leonida Motors is an app on the game's own phone: a car store with the 172 models the game lets you keep in a garage.

- **New and used cars.** Used listings come and go with the game clock, and a good price sells faster.
- Each listing shows the **price**, the **mileage**, the **engine life** and the **market average**, with a badge (Great price, Good price, Fair price, Above market).
- It has **search, categories, sorting by price or mileage, and favorites**.
- Buying is real: the price comes out of your in-game bank and the car arrives parked in front of you. Then you drive it to a garage and the game registers it as yours.

The **Odometer** comes with it, because the car mileage belongs to it:

- Under the radar it shows `ODO 12,345 mi` and the engine life (`engine 85%`). Vehicles without an engine show the trip instead.
- Your own cars keep their mileage between sessions.
- A used car bought on Leonida Motors starts at the listing's mileage, and a new one starts at 0.
- Street cars come with used mileage that fits the car.
- Engines wear out. After 60% of their life they lose power. At the game's workshop, a repair gives engine life back and an engine upgrade makes it new. The ODO never goes back.
- Inside, everything is stored in km (1 mi = 1.609 km). The English version only shows miles.

---

## Requirements

- **GTA VI 1.0.2.1 on PC** through VODKA (Americas Launcher, VODKA launcher) or larp. The mod's addresses are for that version: on another game version the app does not show up (the log says so). Checked up to **VODKA 0.7.7**.
- **WebView2 Runtime** (included in Windows 11; on Windows 10 install "Microsoft Edge WebView2").
- **ViceHook** (the plugin base) is included in the package.
- **Python 3** (optional): needed only to fetch the car photos with `Fetch-Fotos.py`. Without it, the store shows drawings instead of photos.

---

## Install

1. Close the game.
2. Extract the `.rar` anywhere.
3. Double-click **`INSTALL.cmd`** (in this `Leonida Motors-English` folder).
   - It finds VODKA from the Americas Launcher (built or downloaded release, and a linked copy) and from the VODKA launcher by itself, and installs into every one it finds. The list is shown on screen.
   - If it finds none, it asks for the folder with `vodka.exe` (or `larp.exe`).
4. At the end it runs `Fetch-Fotos.py` (already copied into `concessionaria\`) to fetch the car photos if they are not there yet. If Python is not installed, it warns and continues — the store just shows drawings.
5. Start the game from your launcher. You no longer need to reopen the launcher.

### What the installer does

- `mods\` — `larp_phone_web.dll` (the phone with the app) and `carrega-vicehook.dll` (loads ViceHook)
- `vicehook\` — `ViceHook.dll`, `Concessionaria.asi`, `Odometro.asi` and `Odometro\motores.txt`
- `concessionaria\` — the store page: `index.html`, `catalogo.js`, `logo.png`, `Fetch-Fotos.py`, `gtabase-vehicles.json`
- Enables the phone through `mods\larp_phone_web.txt` (`apps=concessionaria,...`) and also with the user variables `LARP_PHONE_WEB=1` and `LARP_PHONE_APPS` (adds `concessionaria` to the list and keeps the other apps you already had)
- Runs `concessionaria\Fetch-Fotos.py` once per install to fetch the car photos into `concessionaria\fotos\` (skipped if `fotos\fotos.js` already exists, or if you pass `-SemPerguntas`)
- If the launcher's extra mods folder (`LARP_MODS_DIR`) has another `larp_phone_web.dll`, replaces it with this one; if it has ViceHook, the plugins go next to it
- If any of these files already existed and was different, the old one goes to `Leonida Motors-backup\`

If you already use ViceHook, the installer uses yours and puts the plugins next to it. It also works together with **Corre** (drug-dealing mod), which uses the same phone.

---

## Photos

The car photos are Rockstar images published on the GTA Wiki, so they are **not** in the package. Without them the store shows a drawing of each car.

The installer fetches them automatically: it copies `Fetch-Fotos.py` and `gtabase-vehicles.json` into `concessionaria\` and runs the script from there (it downloads about 9 MB, 168 cars, and writes the credits to `concessionaria\fotos\CREDITOS.txt`). It only runs when `concessionaria\fotos\fotos.js` is missing, so you can re-run it any time by deleting that folder and running the installer again.

To skip the photo download during install, run:

```powershell
instalar.ps1 -Idioma en -SemPerguntas
