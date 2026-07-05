@EndUserText.label: 'Custom Entity Phân bổ chi phí'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_GETDATA_PBCP'
@Metadata.allowExtensions: true
define root custom entity ZMA_I_ZMA01E_PBCP
{
  key companyCode                  : abap.char(4);
  key Plant                        : abap.char(4);
  key GLAccount                    : abap.char(10);
  key CostCenter                   : abap.char(10);
  key ManufacturingOrder           : aufnr;
  key Material                     : matnr;
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_PB_TYPE_VLH', element: 'value_low' },
                                          distinctValues: true,

                                           label  : 'Loại phân bổ - Value Help', useForValidation: true
                                          } ]
      @Consumption.filter.selectionType: #SINGLE
      @Consumption.filter.mandatory: true
  key PB_Type                      : zde_typepb;
  key zstt                         : abap.numc(3);
      @Consumption.filter.selectionType: #RANGE
  key DocumentDate                 : bldat;
      @Consumption.filter.selectionType: #RANGE
  key PostingDate                  : budat;
  key AccountingDocumentHeaderText : bktxt;
  key AccountingDocumentType       : blart;
  key datemin                      : bldat;
  key datemax                      : bldat;
  key FiscalYear                   : fis_gjahr_no_conv;
  key FiscalPeriod                 : fins_fiscalperiod;
  key GLGroup_op : abap.char(12);
  key MOSTATUSKEY : abap.char(20);
    GLGroup : abap.char(4);
          @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_MO_STATUS_VLH', element: 'value_low' },
                                          distinctValues: true,

                                           label  : 'Order Status - Value Help', useForValidation: true
                                          } ]
//      @Consumption.filter.selectionType: #INTERVAL
    mo_status_gr : zde_mostatus;
    MO_Status :abap.char(255);
      CostCenterName               : abap.char(50);
      MaterialName                 : abap.char(40);
      COstcenter_LSX               : abap.char(10);
      COstcenterName_LSX           : abap.char(50);
      PB_GLAccount                 : abap.char(10);
      @Semantics.amount.currencyCode:'pb_cuky'
      pb_Amount                    : abap.curr(15,2);
      pb_cuky                      : abap.cuky(5);
      @Semantics.quantity.unitOfMeasure: 'pb_uom'
      pb_quantity                  : abap.quan(13,3);
      pb_uom                       : abap.unit(3);
      @Semantics.quantity.unitOfMeasure: 'pb_bun'
      pb_quantity_bun                  : abap.quan(13,3);
      pb_bun                       : abap.unit(3);
      @Semantics.quantity.unitOfMeasure: 'pb_bun'
      pb_sumquantity               : abap.quan(13,3);
      pb_heso                      : abap.dec(6,3);
      @Semantics.amount.currencyCode:'pb_cuky'
      LSX_Amount                   : abap.curr(15,2);
      JournalEntry                 : abap.char(20);
      JournalEntryReversed         : abap.char(20);
      zstatus                      : abap.char(1);
      zstatsus_desc                : abap.char(50);
}
