@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Upload Type MA'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_TYPE_UPL_VH as select 
 from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name : 'ZDO_TYPEUPLOAD')
{
  @UI.lineItem: [{ position: 10 }]
  @EndUserText.label: 'Mã'
  key value_low as TypeCode,
  
  @UI.lineItem: [{ position: 20 }]
  @EndUserText.label: 'Mô tả'
  @Semantics.text: true
  text as TypeText
}
  where language   = $session.system_language
