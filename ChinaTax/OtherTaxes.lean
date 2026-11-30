import ChinaTax.TaxCore

namespace ChinaTax

structure TaxDescriptor where
  kind : TaxKind
  name : String
  sourceId : String
  status : RuleStatus

def taxKinds : List TaxKind :=
  [ .valueAdded, .consumption, .enterpriseIncome, .individualIncome,
    .resource, .urbanMaintenance, .property, .stamp, .urbanLandUse,
    .landValueAdded, .vehicleVessel, .vehiclePurchase, .deed,
    .farmlandOccupation, .tobacco, .environmental, .customs, .tonnage ]

def taxRegistry : List TaxDescriptor :=
  [ .mk .valueAdded "增值税" "VAT-LAW" .enacted,
    .mk .consumption "消费税" "CONSUMPTION-RULE" .enacted,
    .mk .enterpriseIncome "企业所得税" "CIT-LAW" .enacted,
    .mk .individualIncome "个人所得税" "PIT-LAW" .enacted,
    .mk .resource "资源税" "RESOURCE-RULE" .enacted,
    .mk .urbanMaintenance "城市维护建设税" "UMC-TAX" .enacted,
    .mk .property "房产税" "PROPERTY-TAX" .enacted,
    .mk .stamp "印花税" "STAMP-TAX" .enacted,
    .mk .urbanLandUse "城镇土地使用税" "URBAN-LAND" .enacted,
    .mk .landValueAdded "土地增值税" "LAND-VALUE" .enacted,
    .mk .vehicleVessel "车船税" "VEHICLE-VESSEL" .enacted,
    .mk .vehiclePurchase "车辆购置税" "VEHICLE-PURCHASE" .enacted,
    .mk .deed "契税" "DEED-TAX" .enacted,
    .mk .farmlandOccupation "耕地占用税" "FARMLAND" .enacted,
    .mk .tobacco "烟叶税" "TOBACCO" .enacted,
    .mk .environmental "环境保护税" "ENVIRONMENT" .enacted,
    .mk .customs "关税" "CUSTOMS" .enacted,
    .mk .tonnage "船舶吨税" "TONNAGE" .enacted ]

def consumptionTax (base rate : Amount) : Amount := base * rate
def customsDuty (customsValue rate : Amount) : Amount := customsValue * rate
def stampTax (contractAmount rate : Amount) : Amount := contractAmount * rate
def propertyTax (assessedValue rate : Amount) : Amount := assessedValue * rate
def landValueAddedTax (proceeds deductibleCosts rate : Amount) : Amount :=
  max (proceeds - deductibleCosts) 0 * rate
def deedTax (consideration rate : Amount) : Amount := consideration * rate
def resourceTax (quantity unitRate : Amount) : Amount := quantity * unitRate
def urbanLandUseTax (area unitRate : Amount) : Amount := area * unitRate
def vehicleVesselTax (annualAmount : Amount) : Amount := max annualAmount 0
def vehiclePurchaseTax (price rate : Amount) : Amount := price * rate
def farmlandOccupationTax (area unitRate : Amount) : Amount := area * unitRate
def tobaccoTax (purchaseAmount rate : Amount) : Amount := purchaseAmount * rate
def environmentalTax (pollutantAmount rate : Amount) : Amount :=
  pollutantAmount * rate
def urbanMaintenanceTax (vatBase rate : Amount) : Amount := vatBase * rate
def tonnageTax (tonnage unitRate : Amount) : Amount := tonnage * unitRate

theorem taxKinds_nodup : taxKinds.Nodup := by
  decide

theorem taxKinds_complete (kind : TaxKind) : kind ∈ taxKinds := by
  cases kind <;> simp [taxKinds]

theorem taxRegistry_length : taxRegistry.length = 18 := by
  rfl

end ChinaTax
