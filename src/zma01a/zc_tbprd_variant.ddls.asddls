@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'Khai báo CostCenter sản xuất'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZTBPRD_VARIANT'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZC_TBPRD_VARIANT
  provider contract transactional_query
  as projection on ZR_TBPRD_VARIANT
  association [1..1] to ZR_TBPRD_VARIANT as _BaseEntity on $projection.Zcompany = _BaseEntity.Zcompany and $projection.Zplant = _BaseEntity.Zplant and $projection.Zcostcenter = _BaseEntity.Zcostcenter
{
  key Zcompany,
  key Zplant,
  key Zcostcenter,
  ZcostName,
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
