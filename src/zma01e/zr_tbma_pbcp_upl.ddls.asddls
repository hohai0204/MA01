@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZTBMA_PBCP_UPL'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_TBMA_PBCP_UPL
  as select from ZTB_MA_PBCP_UPL
{
  key companycode as Companycode,
  key plant as Plant,
  key glaccount as Glaccount,
  key costcenter as Costcenter,
  key manufacturingorder as Manufacturingorder,
  key material as Material,
  key pb_type as PbType,
  key zstt as Zstt,
  key fiscalyear as Fiscalyear,
  key fiscalperiod as Fiscalperiod,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_CurrencyStdVH', 
    entity.element: 'Currency', 
    useForValidation: true
  } ]
  pb_cuky as PbCuky,
  @Semantics.amount.currencyCode: 'PbCuky'
  lsx_amount as LsxAmount,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  last_changed_at as LastChangedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  local_last_changed_by as LocalLastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at as LocalLastChangedAt
}
