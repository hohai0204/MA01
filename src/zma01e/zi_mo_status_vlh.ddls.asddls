@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help Order Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
@Search.searchable: true
define view entity ZI_MO_STATUS_VLH as select from 
     DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name : 'ZDO_MOSTATUS')
{
    @UI: {
        hidden: true
    }
@Search.defaultSearchElement: true // ...thì BẮT BUỘC phải có dòng này ở ít nhất 1 field
      @Search.fuzzinessThreshold: 0.8
        key domain_name,
    
    @UI: {
        hidden: true
    }
    key value_position,
    value_low,
    
    @Semantics.text: true
    text
} where language = $session.system_language
