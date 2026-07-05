@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZTBGRP_VARIANT'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_TBGRP_VARIANT
  as select from ztb_grp_variant
  association [0..1] to I_ProductText on I_ProductText.Product = $projection.Zmatnr and I_ProductText.Language = $session.system_language
{
  key zplant as Zplant,
  key zgroup as Zgroup,
  key zgroup_name as ZgroupName,
  key zmatnr as Zmatnr,
  key zsdate as Zsdate,
  key zedate as Zedate,
  I_ProductText.ProductName as ZmatnrName,
  ztype as Ztype,
  znum, zalpha,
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
