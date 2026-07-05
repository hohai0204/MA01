@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZTBPRD_VARIANT'
@EndUserText.label: 'Khai báo Cost Center sản xuất'
define root view entity ZR_TBPRD_VARIANT
  as select from ztb_prd_variant as main
  association [0..1] to I_CostCenterText on I_CostCenterText.CostCenter = main.zcostcenter
  and I_CostCenterText.Language = $session.system_language
{
  key zcompany as Zcompany,
  key zplant as Zplant,
  key zcostcenter as Zcostcenter,
  I_CostCenterText.CostCenterName as ZcostName,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at as LastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  local_last_changed_at as LocalLastChangedAt
}
