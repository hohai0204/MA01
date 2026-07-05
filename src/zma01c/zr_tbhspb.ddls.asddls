@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZTBHSPB'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_TBHSPB
  as select from ZTB_HSPB
{
  key zplant as Zplant,
  key zgroup as Zgroup,
  key zmatnr as Zmatnr,
  zmaktx as Zmaktx,
  zmatnr_name as ZmatnrName,
  ztype as Ztype,
  zmatnr1 as Zmatnr1,
  zgroup_name as ZgroupName,
  @Semantics.amount.currencyCode: 'Zcuky'
  zhspb as Zhspb,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_CurrencyStdVH', 
    entity.element: 'Currency', 
    useForValidation: true
  } ]
  zcuky as Zcuky,
  zbomver as Zbomver,
  @Semantics.quantity.unitOfMeasure: 'Zdvt'
  zbomqty as Zbomqty,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_UnitOfMeasureStdVH', 
    entity.element: 'UnitOfMeasure', 
    useForValidation: true
  } ]
  zdvt as Zdvt,
  zhspbma as Zhspbma,
  zdatema as Zdatema,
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
