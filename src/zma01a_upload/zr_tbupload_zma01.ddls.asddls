@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZTBUPLOAD_ZMA01'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_TBUPLOAD_ZMA01
  as select from ztb_upload_zma01
{
  key uuid as UUID,
  key type_uload as TypeUload,
  end_user as EndUser,
  status as Status,
  attachment as Attachment,
  mimetype as Mimetype,
  filename as Filename,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.localInstanceLastChangedBy: true
  local_last_changed_by as LocalLastChangedBy,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  local_last_changed_at as LocalLastChangedAt,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt
}
where type_uload <> 'GROUP' and type_uload <> 'GL_ACC' 
