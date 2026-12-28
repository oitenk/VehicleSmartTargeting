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

  // The car in V's garage that upgrades are bought for, none if V doesn't own this one.
  // Garage also counts a car as V's when it is another copy of one V owns, or was just
  // claimed. That copy can have a different record from the car V calls, and the core
  // looks upgrades up by the car V calls, so they have to be saved under that one.
  public static func FittedRecord(ctx: ref<GarageContext>) -> TweakDBID {
    if !IsDefined(ctx) || !ctx.isOwned {
      return TDBID.None();
    }
    if GameInstance.GetVehicleSystem(GetGameInstance()).IsVehiclePlayerUnlocked(ctx.vehicleRecord) {
      return ctx.vehicleRecord;
    }
    return ctx.ownedRecord;
  }

  public static func HasMountedGuns(vehicleRecord: TweakDBID) -> Bool {
    let record: ref<Vehicle_Record> = TweakDBInterface.GetVehicleRecord(vehicleRecord);
    let package: wref<VehicleDataPackage_Record>;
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

  // The vehicle in the garage, if it is one that can be fitted; otherwise none.
  private func GetFittableRecord() -> TweakDBID {
    let ctx = GarageApi.Context();
    let record: TweakDBID;
    if !IsDefined(ctx) || !IsDefined(ctx.vehicle) {
      return TDBID.None();
    }
    record = TargetingCatalog.FittedRecord(ctx);
    return TargetingCatalog.HasMountedGuns(record) ? record : TDBID.None();
  }

  // What pressing the button would cost: nothing to remove, the fee to refit, else full price.
  private func CostOf(vehicle: TweakDBID, feature: VSTFeature) -> Int32 {
    let installs = VSTInstallSystem.Get(GetGameInstance());
    if installs.IsInstalled(vehicle, feature) {
      return 0;
    }
    if installs.IsOwned(vehicle, feature) {
      return TargetingCatalog.RefitFee(feature);
    }
    return TargetingCatalog.Price(feature);
  }

  private func Populate() -> Void {
    let vehicle = this.GetFittableRecord();
    let balance = GarageApi.Balance();
    if TDBID.IsValid(vehicle) {
      this.m_vehicleText.SetText(GarageApi.Context().vehicleDisplayName);
    } else {
      this.m_vehicleText.SetText(TargetingText("VehicleSmartTargetingGarage-NoGuns"));
    }
    this.m_balanceText.SetText(StrReplace(TargetingText("VehicleSmartTargetingGarage-Balance"), "{AMOUNT}", GarageText.Price(balance)));
    this.PopulateRow(vehicle, VSTFeature.SmartLock, balance, this.m_smartText, this.m_smartBtn);
    this.PopulateRow(vehicle, VSTFeature.GimbalAim, balance, this.m_gimbalText, this.m_gimbalBtn);
  }

  private func PopulateRow(vehicle: TweakDBID, feature: VSTFeature, balance: Int32, line: wref<inkText>, btn: ref<SimpleButton>) -> Void {
    let label = TargetingCatalog.Label(feature);
    let usable = false;
    let installs: ref<VSTInstallSystem>;
    let cost: Int32;
    let btnRoot: wref<inkWidget>;
    if !TDBID.IsValid(vehicle) {
      line.SetText(this.LineText("ForSale", label, TargetingCatalog.Price(feature)));
      GarageWidgets.SetButtonText(btn, this.ButtonText("Install"));
    } else {
      installs = VSTInstallSystem.Get(GetGameInstance());
      cost = this.CostOf(vehicle, feature);
      if installs.IsInstalled(vehicle, feature) {
        line.SetText(this.LineText("Installed", label, 0));
        GarageWidgets.SetButtonText(btn, this.ButtonText("Remove"));
        usable = true;
      } else {
        if installs.IsOwned(vehicle, feature) {
          line.SetText(this.LineText("RefitFor", label, cost));
          GarageWidgets.SetButtonText(btn, this.ButtonText("Refit"));
        } else {
          line.SetText(this.LineText("ForSale", label, cost));
          GarageWidgets.SetButtonText(btn, this.ButtonText("Install"));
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
    let vehicle = this.GetFittableRecord();
    let installs: ref<VSTInstallSystem>;
    let cost: Int32;
    if !TDBID.IsValid(vehicle) {
      return;
    }
    installs = VSTInstallSystem.Get(GetGameInstance());
    if installs.IsInstalled(vehicle, feature) {
      installs.Remove(vehicle, feature);
    } else {
      cost = this.CostOf(vehicle, feature);
      if IsDefined(GarageApi.Charge(cost, n"vst_targeting")) {
        installs.Install(vehicle, feature);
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
