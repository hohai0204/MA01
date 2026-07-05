@Metadata.allowExtensions: true
@EndUserText: {
  label: 'Update ZMA01'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZTBUPLOAD_ZMA01'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_TBUPLOAD_ZMA01
  provider contract transactional_query
  as projection on ZR_TBUPLOAD_ZMA01
  association [1..1] to ZR_TBUPLOAD_ZMA01 as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.TypeUload = _BaseEntity.TypeUload
{
  key UUID,
  key TypeUload,
  EndUser,
  Status,
      @Semantics.largeObject: { mimeType: 'Mimetype',
                                fileName: 'Filename',
                                contentDispositionPreference: #INLINE }
      Attachment            as Attachment,
      @Semantics.mimeType: true
      Mimetype              as Mimetype,
  Filename,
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
  LocalLastChangedBy,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LocalLastChangedAt,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  LastChangedAt,
  _BaseEntity
}
