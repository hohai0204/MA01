@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZTBHSPB'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_TBHSPB
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_TBHSPB
  association [1..1] to ZR_TBHSPB as _BaseEntity on $projection.ZPLANT = _BaseEntity.ZPLANT and $projection.ZGROUP = _BaseEntity.ZGROUP and $projection.ZMATNR = _BaseEntity.ZMATNR
{
  key Zplant,
  key Zgroup,
  key Zmatnr,
  Zmaktx,
  ZmatnrName,
  Ztype,
  Zmatnr1,
  ZgroupName,
  @Semantics: {
    Amount.Currencycode: 'Zcuky'
  }
  Zhspb,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'Currency', 
      Entity.Name: 'I_CurrencyStdVH', 
      Useforvalidation: true
    } ]
  }
  Zcuky,
  Zbomver,
  @Semantics: {
    Quantity.Unitofmeasure: 'Zdvt'
  }
  Zbomqty,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'UnitOfMeasure', 
      Entity.Name: 'I_UnitOfMeasureStdVH', 
      Useforvalidation: true
    } ]
  }
  Zdvt,
  Zhspbma,
  Zdatema,
  @Semantics: {
    User.Createdby: true
  }
  CreatedBy,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  CreatedAt,
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  LastChangedBy,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LastChangedAt,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LocalLastChangedAt,
  _BaseEntity
}
