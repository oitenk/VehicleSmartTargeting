// Vehicle Smart Targeting - Garage add-on
// The Targeting screen: one row per upgrade, each with its own action button.
module VehicleSmartTargeting.Garage

import VehicleSmartTargeting.*
import Garage.*
import Garage.Economy.*
import Garage.Services.*
import Garage.UI.*
import Codeware.UI.*

// What is for sale and what it costs.
public abstract class TargetingCatalog {
  public static func Label(feature: VSTFeature) -> String {
    if Equals(feature, VSTFeature.SmartLock) {
      return UTF8StrUpper(TargetingText("VehicleSmartTargetingGarage-SmartLock"));
    }
    return UTF8StrUpper(TargetingText("VehicleSmartTargetingGarage-GimbalAim"));
  }

  public static func Price(feature: VSTFeature) -> Int32 {
    if Equals(feature, VSTFeature.SmartLock) {
      return 50000;
    }
    return 35000;
  }

  // Labour for putting back an upgrade the vehicle has already paid for.
  public static func RefitFee(feature: VSTFeature) -> Int32 {
    return TargetingCatalog.Price(feature) / 10;
  }

  public static func HasMountedGuns(vehicle: wref<VehicleObject>) -> Bool {
    let record: ref<Vehicle_Record>;
    let package: wref<VehicleDataPackage_Record>;
    if !IsDefined(vehicle) {
      return false;
    }
    record = TweakDBInterface.GetVehicleRecord(vehicle.GetRecordID());
    if !IsDefined(record) {
      return false;
    }
    package = record.VehDataPackage();
    if !IsDefined(package) || !IsDefined(package.DriverCombat()) {
      return false;
    }
    return Equals(package.DriverCombat().Type(), gamedataDriverCombatType.MountedWeapons);
  }
}

public class TargetingScreen extends GarageScreen {
  private let m_vehicleText: wref<inkText>;
  private let m_balanceText: wref<inkText>;
  private let m_smartText: wref<inkText>;
  private let m_gimbalText: wref<inkText>;
  private let m_smartBtn: ref<SimpleButton>;
  private let m_gimbalBtn: ref<SimpleButton>;

  protected cb func OnCreate() {
    super.OnCreate();
    let root = this.GetRootWidget() as inkCanvas;
    this.BuildChrome(root, true, UTF8StrUpper(TargetingText("VehicleSmartTargetingGarage-Title")), "", 0);

    let column = this.BodyColumn(n"vstColumn");
    column.SetChildMargin(new inkMargin(0.0, 12.0, 0.0, 12.0));

    this.m_vehicleText = this.AddText(column, n"vstVehicle", EGarageText.Hero, GarageColors.AccentBlue());
    this.m_balanceText = this.AddText(column, n"vstBalance", EGarageText.Body, GarageColors.AccentBlue());
    this.m_smartText = this.AddText(column, n"vstSmartText", EGarageText.Section, GarageColors.Gold());
    this.m_smartBtn = this.CreateStandardButton(n"vstSmartBtn", this.ButtonText("Install"), 300.0, this.AddButtonHolder(column, n"vstSmartHolder"), n"OnSmartClick");
    this.m_gimbalText = this.AddText(column, n"vstGimbalText", EGarageText.Section, GarageColors.Gold());
    this.m_gimbalBtn = this.CreateStandardButton(n"vstGimbalBtn", this.ButtonText("Install"), 300.0, this.AddButtonHolder(column, n"vstGimbalHolder"), n"OnGimbalClick");
  }

  private func AddText(parent: ref<inkCompoundWidget>, name: CName, role: EGarageText, tint: HDRColor) -> ref<inkText> {
    let text = GarageWidgets.Text(name, role, "", parent);
    text.SetTintColor(tint);
    return text;
  }

  // A centred holder so each button sits under its own line of text.
  private func AddButtonHolder(parent: ref<inkCompoundWidget>, name: CName) -> ref<inkHorizontalPanel> {
    let holder = new inkHorizontalPanel();
    holder.SetName(name);
    holder.SetHAlign(inkEHorizontalAlign.Center);
    holder.Reparent(parent);
    return holder;
  }

  private func ButtonText(name: String) -> String {
    return UTF8StrUpper(TargetingText("VehicleSmartTargetingGarage-" + name));
  }

  // One of the upgrade lines, with the upgrade's name and a price filled in.
  private func LineText(name: String, label: String, price: Int32) -> String {
    let text = TargetingText("VehicleSmartTargetingGarage-" + name);
    return StrReplace(StrReplace(text, "{NAME}", label), "{PRICE}", GarageText.Price(price));
  }

  public func Show() -> Void {
    super.Show();
    this.Populate();
  }

  // The vehicle in the garage, if it is one that can be fitted.
  private func GetFittableVehicle() -> wref<VehicleObject> {
    let ctx = GarageApi.Context();
    if !IsDefined(ctx) || !IsDefined(ctx.vehicle) {
      return null;
    }
    if !ctx.isOwned || !TargetingCatalog.HasMountedGuns(ctx.vehicle) {
      return null;
    }
    return ctx.vehicle;
  }

  // What pressing the button would cost: nothing to remove, the fee to refit, else full price.
  private func CostOf(vehicle: wref<VehicleObject>, feature: VSTFeature) -> Int32 {
    let installs = VSTInstallSystem.Get(vehicle.GetGame());
    if installs.IsInstalled(vehicle.GetRecordID(), feature) {
      return 0;
    }
    if installs.IsOwned(vehicle.GetRecordID(), feature) {
      return TargetingCatalog.RefitFee(feature);
    }
    return TargetingCatalog.Price(feature);
  }

  private func Populate() -> Void {
    let vehicle = this.GetFittableVehicle();
    let balance = GarageApi.Balance();
    if IsDefined(vehicle) {
      this.m_vehicleText.SetText(GarageApi.Context().vehicleDisplayName);
    } else {
      this.m_vehicleText.SetText(TargetingText("VehicleSmartTargetingGarage-NoGuns"));
    }
    this.m_balanceText.SetText(StrReplace(TargetingText("VehicleSmartTargetingGarage-Balance"), "{AMOUNT}", GarageText.Price(balance)));
    this.PopulateRow(vehicle, VSTFeature.SmartLock, balance, this.m_smartText, this.m_smartBtn);
    this.PopulateRow(vehicle, VSTFeature.GimbalAim, balance, this.m_gimbalText, this.m_gimbalBtn);
  }

  private func PopulateRow(vehicle: wref<VehicleObject>, feature: VSTFeature, balance: Int32, line: wref<inkText>, btn: ref<SimpleButton>) -> Void {
    let label = TargetingCatalog.Label(feature);
    let usable = false;
    let installs: ref<VSTInstallSystem>;
    let cost: Int32;
    let btnRoot: wref<inkWidget>;
    if !IsDefined(vehicle) {
      line.SetText(this.LineText("ForSale", label, TargetingCatalog.Price(feature)));
      SetButtonText(btn, this.ButtonText("Install"));
    } else {
      installs = VSTInstallSystem.Get(vehicle.GetGame());
      cost = this.CostOf(vehicle, feature);
      if installs.IsInstalled(vehicle.GetRecordID(), feature) {
        line.SetText(this.LineText("Installed", label, 0));
        SetButtonText(btn, this.ButtonText("Remove"));
        usable = true;
      } else {
        if installs.IsOwned(vehicle.GetRecordID(), feature) {
          line.SetText(this.LineText("RefitFor", label, cost));
          SetButtonText(btn, this.ButtonText("Refit"));
        } else {
          line.SetText(this.LineText("ForSale", label, cost));
          SetButtonText(btn, this.ButtonText("Install"));
        }
        usable = balance >= cost;
      }
    }
    btn.SetDisabled(!usable);
    btnRoot = btn.GetRootWidget();
    if IsDefined(btnRoot) {
      btnRoot.SetOpacity(usable ? 1.0 : 0.35);
    }
  }

  // Removes the upgrade if it is fitted; otherwise charges for it and fits it.
  // Garage's Charge takes the eddies, pays them into this garage's cash and
  // tells V why if it fails.
  private func Act(feature: VSTFeature) -> Void {
    let vehicle = this.GetFittableVehicle();
    let installs: ref<VSTInstallSystem>;
    let cost: Int32;
    if !IsDefined(vehicle) {
      return;
    }
    installs = VSTInstallSystem.Get(vehicle.GetGame());
    if installs.IsInstalled(vehicle.GetRecordID(), feature) {
      installs.Remove(vehicle.GetRecordID(), feature);
    } else {
      cost = this.CostOf(vehicle, feature);
      if IsDefined(GarageApi.Charge(cost, n"vst_targeting")) {
        installs.Install(vehicle.GetRecordID(), feature);
        GarageApi.Notify(StrReplace(TargetingText("VehicleSmartTargetingGarage-Fitted"), "{NAME}", TargetingCatalog.Label(feature)), "", cost);
      }
    }
    // Stay on the screen so the other upgrade can be bought in the same visit.
    this.Populate();
  }

  protected cb func OnSmartClick(widget: wref<inkWidget>) -> Bool {
    this.Act(VSTFeature.SmartLock);
    return false;
  }

  protected cb func OnGimbalClick(widget: wref<inkWidget>) -> Bool {
    this.Act(VSTFeature.GimbalAim);
    return false;
  }
}
