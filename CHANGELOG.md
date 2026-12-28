# Changelog

## 1.3.0

NEW! With D.O.P.E. installed and Manual Gear Shift set to shift with the mouse wheel, the mouse wheel no longer pulls out the mounted weapons, so it is free for changing gear. Alt, 1, 2 and holster work as before. Without that setup nothing changes.

Updated for game version 2.51.

Garage add-on: updated for Garage 2.0.0, which is now the minimum version. The Targeting service now plugs into Garage's own add-on and payment system: what you pay goes into that garage's cash, Garage shows its usual purchase notice, and it tells you if a payment can't go through.

Garage add-on: the Targeting screen uses Garage's standard header and back button, so it matches the other services.

Garage add-on: upgrades are always saved to the car in V's garage, including when you bring in another copy of a car V owns or one you have just claimed. They work once you call that car.

Garage add-on: Cyber Engine Tweaks is no longer needed for the add-on. If you installed it by hand, you can delete the old `bin\x64\plugins\cyber_engine_tweaks\mods\VehicleSmartTargetingGarage` folder. Mod managers remove it for you.

Prices and upgrades are unchanged, and upgrades already bought stay in your save.

## 1.2

NEW! The mod's on-screen text can now be translated. It goes through Codeware's localization system, with English as the fallback for any language that has no translation yet.

Core: the mode messages ("Mounted guns: Smart Lock" and so on) are translatable when Codeware is installed. Codeware stays optional for the core file; without it the messages are in English as before.

Garage add-on: the Targeting service button, the screen, its buttons and the purchase notice are all translatable.

Nothing changes in English, and no settings or saves are affected. The Mod Settings page stays in English. See "Translating" in the README if you would like to add a language.

## 1.1

Fixed the lock-on diamond not appearing for the mounted guns in some load orders. Smart Lock itself was unaffected: targets were still locked and rounds still homed, only the on-screen diamond was missing.

The gun crosshair now reads the locked target directly from the game's targeting system, which makes the diamond more robust across different setups.

Debug logging records a little more detail about lock-on, to help with future reports.

If the diamond was already showing for you, nothing changes. No settings or saves are affected, and the Garage add-on file is unchanged.

## 1.0

Initial release: Smart Lock and Gimbal Aim for mounted vehicle machine guns, with an optional Garage add-on.
