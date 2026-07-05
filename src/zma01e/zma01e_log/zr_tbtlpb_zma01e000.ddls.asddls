@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZTBTLPB_ZMA01E000'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_TBTLPB_ZMA01E000
  as select from ZTB_TLPB_ZMA01E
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
  ztylephanbo as Ztylephanbo,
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
