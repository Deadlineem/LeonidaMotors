# Leonida Motors — Car Dealership on the In-Game Phone + Odometer

**English version (miles)** · Version 2026-12-21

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

- VODKA (Americas Launcher, VODKA launcher) or larp. The mod's addresses are for that version: on another game version the app does not show up (the log says so). Checked up to **VODKA 0.7.7**.
- **WebView2 Runtime** (included in Windows 11; on Windows 10 install "Microsoft Edge WebView2").
- **ViceHook** (the plugin base) is included in the package.
- **Python 3** (optional): needed only to fetch the car photos with `Fetch-Fotos.py`. Without it, the store shows drawings instead of photos.

---
## Download

1. Download the project by clicking the `Code` button and clicking `Download ZIP`

## Install

1. Close the game
2. Extract the `.zip` anywhere.
3. Double-click **`INSTALL.cmd`** (in the `AUTOVice-English` folder).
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

## Photos / Screenshots

The car photos are Rockstar images published on the GTA Wiki, so they are **not** in the package. Without them the store shows a drawing of each car.

The installer fetches them automatically: it copies `Fetch-Fotos.py` and `gtabase-vehicles.json` into `concessionaria\` and runs the script from there (it downloads about 9 MB, 172 vehicle images, and writes the credits to `concessionaria\fotos\CREDITOS.txt`). You can re-run it any time by deleting the `fotos` folder and running the installer again.

<img width="1216" height="1876" alt="LeonidaMotors-1" src="https://github.com/user-attachments/assets/d905fcd6-694f-4063-8b50-be820e2080c7" />



