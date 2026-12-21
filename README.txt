AUTOVICE - car dealership on the in-game phone + ODOMETER
=========================================================
English version (miles). Version 2026-12-18.

What's new in version 2026-12-18
--------------------------------
- Fixed: the app did not show up on some players' phones. Causes found and fixed:
  - the phone was only turned on by environment variables, and a launcher opened before the install
    did not see them. The DLL now also turns on through mods\larp_phone_web.txt, which the installer writes;
  - the new Americas Launcher uses an extra mods folder (LARP_MODS_DIR, usually %LOCALAPPDATA%\larp\mods)
    that VODKA reads BEFORE mods\. An old larp_phone_web.dll there hid ours. The installer now replaces
    that one too (the old one goes to autovice-backup\);
  - the installer only looked at the VODKA built by the Americas Launcher. It now also finds the release
    downloaded by the launcher, the linked copy and the VODKA launcher's copy, and installs into all of them;
  - when ViceHook was in the launcher's mods folder (for example, installed with Kerosene), the store and
    the plugin used different folders and the purchase never arrived. They now use the same one.
- The phone log (logs\larp-phone-web.log) now says why the app stayed off.
- Checked with VODKA 0.7.7.
- Already have the 2026-12-17 version? Just run INSTALL.cmd over it. Purchases and mileage stay.

What it is
----------
AUTOVice is an app on the game's own phone: a car store with the 172 models the game lets you keep in
a garage.
- New and used cars. Used listings come and go with the game clock, and a good price sells faster.
- Each listing shows the price, the mileage, the engine life and the market average, with a badge
  (Great price, Good price, Fair price, Above market).
- It has search, categories, sorting by price or mileage, and favorites.
- Buying is real: the price comes out of your in-game bank and the car arrives parked in front of you.
  Then you drive it to a garage and the game registers it as yours.

The Odometer comes with it, because the car mileage belongs to it:
- Under the radar it shows "ODO 12,345 mi" and the engine life ("engine 85%"). Vehicles without an
  engine show the trip instead.
- Your own cars keep their mileage between sessions.
- A used car bought on AUTOVice starts at the listing's mileage, and a new one starts at 0.
- Street cars come with used mileage that fits the car.
- Engines wear out. After 60% of their life they lose power. At the game's workshop, a repair gives
  engine life back and an engine upgrade makes it new. The ODO never goes back.
Inside, everything is stored in km (1 mi = 1.609 km). The English version only shows miles.


Requirements
------------
- GTA VI 1.0.2.1 on PC through VODKA (Americas Launcher, VODKA launcher) or larp. The mod's addresses are
  for that version: on another game version the app does not show up (the log says so).
  Checked up to VODKA 0.7.7.
- WebView2 Runtime (included in Windows 11; on Windows 10 install "Microsoft Edge WebView2").
- ViceHook (the plugin base) is included in the package.


Install
-------
1. Close the game.
2. Extract the .rar anywhere.
3. Double-click INSTALL.cmd (in this AUTOVice-English folder).
   - It finds VODKA from the Americas Launcher (built or downloaded release, and a linked copy) and from
     the VODKA launcher by itself, and installs into every one it finds. The list is shown on screen.
   - If it finds none, it asks for the folder with vodka.exe (or larp.exe).
4. At the end it asks whether to download the car photos (see "Photos" below).
5. Start the game from your launcher. You no longer need to reopen the launcher.

What the installer does:
- mods\            larp_phone_web.dll (the phone with the app) and carrega-vicehook.dll (loads ViceHook);
- vicehook\        ViceHook.dll, Concessionaria.asi, Odometro.asi and Odometro\motores.txt;
- concessionaria\  the store page;
- enables the phone through mods\larp_phone_web.txt (apps=concessionaria,...) and also with the user
  variables LARP_PHONE_WEB=1 and LARP_PHONE_APPS (adds "concessionaria" to the list and keeps the other
  apps you already had);
- if the launcher's extra mods folder (LARP_MODS_DIR) has another larp_phone_web.dll, replaces it with
  this one; if it has ViceHook, the plugins go next to it;
- if any of these files already existed and was different, the old one goes to autovice-backup\.
If you already use ViceHook, the installer uses yours and puts the plugins next to it.
It also works together with Corre (drug-dealing mod), which uses the same phone.


Photos
------
The car photos are Rockstar images published on the GTA Wiki, so they are not in the package. Without
them the store shows a drawing of each car.
To get them, run DOWNLOAD-PHOTOS.cmd. It downloads the photos from gta.wiki straight to your PC (about
9 MB, 168 cars) and writes the credits to concessionaria\fotos\CREDITOS.txt. You can run it again any time.


How to buy
----------
1. Take out the phone and open the AUTOVice app.
2. Pick a car and tap Buy > Confirm purchase. The screen shows your bank balance; without enough money
   the button stays off.
3. Be on foot and outdoors. The car appears parked in front of you, and only then is the price taken
   from your bank. If the car doesn't come, nothing is charged.
4. Get in and drive it to Jason's or Lucia's garage or the storage. The game registers it as yours and
   charges the registration fee. If all spots are full the garage won't take it, so free one up first.
- One car at a time: get in the one you bought before buying another.
- Closed the game before getting in? Next time it is delivered again wherever you are.
- The game's bank goes up to $2,000,000. Cars above that show in the store but can't be bought.


Odometer
--------
- The distance is "more realistic": the game map is shrunk, so every meter driven counts as 12
  (fator=12 in odometro.ini).
- Settings in vicehook\Odometro\odometro.ini (created the first time the game starts): text position
  and size, desgaste=0 (the engine only shows the percentage, no power loss), preco_motor_novo, engine
  life per car type. Distances in the files are in km.
- vicehook\Odometro\motores.txt: engine life of each model, in km. Change what you like.
- vicehook\Odometro\odometro.txt: the mileage of each of your cars, in km (edit with the game closed).
- After changing a file, press Insert in the game (reloads the plugins) or restart the game.


Phone
-----
- Cursor: mouse or left stick. Click: left button or A.
- Back: Ctrl (alone) or B. Goes back one screen in the app and, on the first screen, closes the app.
- Close the app at once: Esc or View.


Switching language
------------------
Run INSTALAR.cmd from the AUTOVice-PT-BR folder over it. It switches the store
and the plugins to Portuguese (km). Purchases and car mileage stay, since everything is stored in km.


If something goes wrong
-----------------------
- The app does not show up on the phone: open logs\larp-phone-web.log in the vodka.exe folder.
  - No log at all: the DLL was not loaded. Check that the game runs from one of the folders the
    installer listed and that the launcher does not have mods turned off (LARP_NO_MODS=1).
  - "OFF: LARP_PHONE_WEB is not 1 and there is no larp_phone_web.txt": run INSTALL.cmd again.
  - "is NOT the supported game build": your game is not an unchanged GTA VI 1.0.2.1. The phone only
    works on that version.
  - "phone hooks installed" but no app: open the phone once after the save loads; if it still is not
    there, send the log to whoever gave you the mod.
  - If the game is in a folder the installer did not find, run in PowerShell:
    instalar.ps1 -Idioma en -Pasta "D:\folder\of\vodka.exe"  (and, if the launcher uses
    another mods folder, -ModsExtra "D:\mods\folder").
- "The store is not connected to the game": the Concessionaria plugin isn't running. See
  vicehook\carregador.log, vicehook\ViceHook.log and vicehook\Concessionaria\concessionaria.log
  (the plugin logs are in Portuguese).
- "The game's bank is not recognized yet": wait a few seconds and try again. The plugin checks again
  by itself. If it keeps happening, your game version is not 1.0.2.1.
- Every purchase is written to vicehook\Concessionaria\compras.txt and concessionaria.log.


Uninstall
---------
Double-click UNINSTALL.cmd. It removes the store, both plugins and "concessionaria" from the phone's
app list, and restores the old files the installer saved.
Purchases (vicehook\Concessionaria\) and car mileage (vicehook\Odometro\) are kept. Delete those
folders to reset.

Credits
-------
Concessionaria.asi and Odometro.asi (ViceHook plugins)
- Game bank and wallet: addresses, signatures and the inventory walk come from Kerosene (ACDevkit and
  contributors, MIT; licenses\LICENSE-Kerosene.txt), which credits KillianG/gta6-mod-sdk (MIT) and
  letilav0/VISE (MIT). Bank transaction: as in VIper (viper-community, GPL-3.0) and
  "worldsmith by worldsmithh" (GPL-3.0-or-later).
- Car model keys (MurmurHash3) and model names: Kerosene (MIT).
- List of cars the game lets you keep in a garage: Save Garage (github.com/NotHGM/save-garage, GPL-3.0).
- Engine life (motores.txt): estimated from the real car behind each model (real car list: gtabase.com).
  Store prices: approximate average price of the real car in US dollars.

ViceHook.dll and the ViceHook SDK
- Ethan Aldrich, MIT license (licenses\LICENSE-ViceHook.txt).

larp_phone_web.dll (the phone)
- Fork of github.com/aaddrruuss/larp-phone-mod (GPL-3.0), a port of ReVIctory's phone_yt. Base: commit 4406d43.
  The fork adds the apps (AUTOVice and others), store orders to the plugin, gamepad support in apps and
  reloading the icons when a save loads. License: GPL-3.0 (licenses\LICENSE-GPL-3.0.txt).
  Source: codigo-fonte_source-code\celular\
  Build: cargo build --release --locked --no-default-features --features phone

carrega-vicehook.dll
- Loader made for these mods: loads ViceHook after WorldSmith (if you use it) has hooked the game, so both
  work together. Source: codigo-fonte_source-code\carregador\

Car photos (optional, downloaded by DOWNLOAD-PHOTOS.cmd to your PC)
- GTA VI images, (c) Rockstar Games / Take-Two, published by the GTA Wiki (gta.wiki). Not included in the package.
  The page and uploader of each photo are listed in concessionaria\fotos\CREDITOS.txt in the game folder.

Source code
- Parts of this package come from GPL-3.0 projects, so the source code is included in codigo-fonte_source-code\.
  The plugins build with codigo-fonte_source-code\plugin\compilar.bat (Visual Studio Build Tools with C++).
  The source code comments are in Portuguese.

GTA VI and everything from the game belong to Rockstar Games / Take-Two. This mod is not official.
