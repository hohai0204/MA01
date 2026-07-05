@EndUserText.label: 'Custom Entity hệ số phân bổ'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_GETDATA_ZMA01D'
@Metadata.allowExtensions: true
define custom entity ZMA_I_ZMA01_CST
 
{
  key Plant : abap.char(4);
  key ManufacturingOrder : abap.char(20);
  key MaterialGroup : abap.char(10);
  key Material : abap.char(18);
  zstt: abap.numc(3);
  GroupName : abap.char(50);
  MaterialName : abap.char(40);
  SettleRec : abap.char(10);
  SettleRecName : abap.char(50);
  @Semantics.quantity.unitOfMeasure: 'nk_uom'
  nk_quantity : abap.quan(13,3);
  nk_uom : abap.unit(3);
   @Semantics.quantity.unitOfMeasure: 'nk_uom'
  pb_sumquantity : abap.quan(13,3);
  pb_heso : abap.dec(6,3);
  zstatus : abap.char(1);
  zstatsus_desc : abap.char(50);
}
