// Vehicle Smart Targeting - Garage add-on
// Adds the "Targeting" service to the Garage hub. Garage finds GarageAddon
// subclasses by itself, so there is nothing to register.
module VehicleSmartTargeting.Garage

import Garage.*
import Garage.Services.*
import Garage.UI.*

public class TargetingAddon extends GarageAddon {
  public func Id() -> CName { return n"vst_targeting"; }

  public func Services() -> array<ref<GarageService>> {
    let list: array<ref<GarageService>>;
    ArrayPush(list, new TargetingService());
    return list;
  }

  public func RegisterScreens(screens: ref<ScreenManager>, frame: ref<GarageFrame>) -> Void {
    let screen = new TargetingScreen();
    screen.CreateInstance();
    frame.AddScreen(screen);
    screen.SetScreenManager(screens);
    screens.RegisterScreen(n"vst_targeting", screen);
  }
}

public class TargetingService extends GarageService {
  public func Id() -> CName { return n"vst_targeting"; }
  public func Label() -> String { return UTF8StrUpper(TargetingText("VehicleSmartTargetingGarage-Title")); }
  // Between Quick (30) and Repair (40).
  public func Priority() -> Int32 { return 36; }

  // Only owned vehicles that carry mounted guns have anything to upgrade.
  public func IsVisible(ctx: ref<GarageContext>) -> Bool {
    return ctx.isOwned && TargetingCatalog.HasMountedGuns(ctx.vehicle);
  }

  public func Open(ctx: ref<GarageContext>) -> Void { ctx.screens.ShowScreen(n"vst_targeting"); }
}
