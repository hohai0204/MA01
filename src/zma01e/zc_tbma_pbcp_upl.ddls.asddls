@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZTBMA_PBCP_UPL'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_TBMA_PBCP_UPL
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_TBMA_PBCP_UPL
  association [1..1] to ZR_TBMA_PBCP_UPL as _BaseEntity on $projection.COMPANYCODE = _BaseEntity.COMPANYCODE and $projection.PLANT = _BaseEntity.PLANT and $projection.GLACCOUNT = _BaseEntity.GLACCOUNT and $projection.COSTCENTER = _BaseEntity.COSTCENTER and $projection.MANUFACTURINGORDER = _BaseEntity.MANUFACTURINGORDER and $projection.MATERIAL = _BaseEntity.MATERIAL and $projection.PBTYPE = _BaseEntity.PBTYPE and $projection.ZSTT = _BaseEntity.ZSTT and $projection.FISCALYEAR = _BaseEntity.FISCALYEAR and $projection.FISCALPERIOD = _BaseEntity.FISCALPERIOD
{
  key Companycode,
  key Plant,
  key Glaccount,
  key Costcenter,
  key Manufacturingorder,
  key Material,
  key PbType,
  key Zstt,
  key Fiscalyear,
  key Fiscalperiod,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'Currency', 
      Entity.Name: 'I_CurrencyStdVH', 
      Useforvalidation: true
    } ]
  }
  PbCuky,
  @Semantics: {
    Amount.Currencycode: 'PbCuky'
  }
  LsxAmount,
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
    User.Localinstancelastchangedby: true
  }
  LocalLastChangedBy,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  LocalLastChangedAt,
  _BaseEntity
}
