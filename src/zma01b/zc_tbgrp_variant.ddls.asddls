@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZTBGRP_VARIANT'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_TBGRP_VARIANT
  provider contract transactional_query
  as projection on ZR_TBGRP_VARIANT
  association [1..1] to ZR_TBGRP_VARIANT as _BaseEntity on $projection.Zplant = _BaseEntity.Zplant and $projection.Zgroup = _BaseEntity.Zgroup and $projection.ZgroupName = _BaseEntity.ZgroupName and $projection.Zmatnr = _BaseEntity.Zmatnr and $projection.Zsdate = _BaseEntity.Zsdate and $projection.Zedate = _BaseEntity.Zedate
{
  key Zplant,
  key Zgroup,
  key ZgroupName,
  key Zmatnr,
  key Zsdate,
  key Zedate,
  ZmatnrName,
  Ztype,
  znum, zalpha,
  @Semantics: {
    user.createdBy: true
  }
  CreatedBy,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  CreatedAt,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  LastChangedBy,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LastChangedAt,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  LocalLastChangedAt,
  _BaseEntity
}
