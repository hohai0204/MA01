CLASS zcl_getdata_pbcp DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
    INTERFACES if_rap_query_request.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_GETDATA_PBCP IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
    "khai báo ===========================================================
    DATA: lt_results_head TYPE STANDARD TABLE OF  zma_i_zma01e_pbcp,
          lt_results      TYPE STANDARD TABLE OF  zma_i_zma01e_pbcp,
          lt_result_page  TYPE STANDARD TABLE OF zma_i_zma01e_pbcp.
    DATA: lv_headertext TYPE text100,
          lv_pbtype     TYPE zde_typepb.
    TRY.
        DATA(lo_filter) = io_request->get_filter( )->get_as_ranges( ).
        " Filter
        DATA(ro_filter) = io_request->get_filter( ).
        " Conditions
        DATA(lv_conditions) = io_request->get_filter( )->get_as_sql_string( ).

        TRY.
            DATA(rt_ranges) = ro_filter->get_as_ranges( iv_drop_null_comparisons = abap_true ).
          CATCH cx_rap_query_filter_no_range.
            RETURN.
        ENDTRY.
      CATCH cx_rap_query_filter_no_range INTO DATA(lx_error).
        DATA(lv_err) = lx_error->get_text( ).  " Hoặc ghi log, v.v.
    ENDTRY.

    DATA(top)              = io_request->get_paging( )->get_page_size( ).
    DATA(skip)             = io_request->get_paging( )->get_offset( ).
    DATA(requested_fields) = io_request->get_requested_elements( ).

    " Lấy dữ liệu từ bảng

    DATA:
      lr_pbtype      TYPE   if_rap_query_filter=>tt_range_option,
      lr_compcode    TYPE if_rap_query_filter=>tt_range_option,
      lr_fisyear     TYPE if_rap_query_filter=>tt_range_option,
      lr_period      TYPE if_rap_query_filter=>tt_range_option,
      lr_fitype      TYPE if_rap_query_filter=>tt_range_option,
      lr_docdate     TYPE if_rap_query_filter=>tt_range_option,
      lr_postingdate TYPE if_rap_query_filter=>tt_range_option,
      lr_headertext  TYPE if_rap_query_filter=>tt_range_option,
      lr_reves       TYPE if_rap_query_filter=>tt_range_option,
      lr_glgroup     TYPE if_rap_query_filter=>tt_range_option,
      lr_mostatus_gr TYPE if_rap_query_filter=>tt_range_option,
      lr_mostatus    TYPE if_rap_query_filter=>tt_range_option.


    IF rt_ranges IS NOT INITIAL.
      LOOP AT rt_ranges INTO DATA(lw_range).
        CASE lw_range-name.
          WHEN 'PB_TYPE'.
            lr_pbtype = lw_range-range.
          WHEN 'COMPANYCODE'.
            lr_compcode = lw_range-range.
          WHEN 'FISCALYEAR'.
            lr_fisyear = lw_range-range.
          WHEN 'FISCALPERIOD'.
            lr_period = lw_range-range.
          WHEN 'ACCOUNTINGDOCUMENTTYPE'.
            lr_fitype = lw_range-range.
          WHEN 'DOCUMENTDATE'.
            lr_docdate = lw_range-range.
          WHEN 'POSTINGDATE'.
            lr_postingdate = lw_range-range.
          WHEN 'ACCOUNTINGDOCUMENTHEADERTEXT'.
            lr_headertext  = lw_range-range.
          WHEN 'ISREVERSED'.
            lr_reves = lw_range-range.
          WHEN 'GLGROUP'.
            lr_glgroup = lw_range-range.
          WHEN 'MO_STATUS_GR'.
            lr_mostatus_gr = lw_range-range.
          WHEN OTHERS.
            " Do nothing for other fields
        ENDCASE.
      ENDLOOP.
    ENDIF.

    DATA: lv_mostatus     TYPE zde_char50,
          lv_mostatus_key TYPE zde_char50,
          lrs_mostatus    LIKE LINE OF lr_mostatus,
          lv_statusgroup  TYPE zde_char1,
          lv_sttgroup1    TYPE zde_char1,
          lv_sttgroup2    TYPE zde_char1,
          lv_sttgroup3    TYPE zde_char1.
    SELECT *
    FROM  ddcds_customer_domain_value_t( p_domain_name = 'ZDO_MOSTATUS' ) AS mostatus
    WHERE mostatus~value_low IN @lr_mostatus_gr
    OrDER BY mostatus~value_low
    INTO TABLE @DATA(lt_mostatus).

    LOOP AT lt_mostatus INTO DATA(ls_mostatus).
      lv_statusgroup = ls_mostatus-value_low.
      IF lv_mostatus IS INITIAL.
        lv_mostatus = |{ ls_mostatus-text ALPHA = OUT }|.
        lv_mostatus_key = |{ ls_mostatus-value_low ALPHA = OUT }|.
      ELSE.
        lv_mostatus  = |{ lv_mostatus },{ ls_mostatus-text ALPHA = OUT }|.
        lv_mostatus_key = |{ lv_mostatus_key },{ ls_mostatus-value_low ALPHA = OUT }|.
      ENDIF.
      IF ls_mostatus-value_low = '1'.
        lv_sttgroup1 = '1'.
        lrs_mostatus-sign = 'I'.
        lrs_mostatus-option = 'EQ'.
        lrs_mostatus-low = 'TECO'.
        APPEND lrs_mostatus TO lr_mostatus.
        lrs_mostatus-sign = 'I'.
        lrs_mostatus-option = 'EQ'.
        lrs_mostatus-low = 'DLV'.
        APPEND lrs_mostatus TO lr_mostatus.
      ELSEIF ls_mostatus-value_low = '2'.
        lv_sttgroup2 = '2'.
        lrs_mostatus-sign = 'I'.
        lrs_mostatus-option = 'EQ'.
        lrs_mostatus-low = 'TECO'.
        APPEND lrs_mostatus TO lr_mostatus.
        lrs_mostatus-sign = 'I'.
        lrs_mostatus-option = 'EQ'.
        lrs_mostatus-low = 'PDLV'.
        APPEND lrs_mostatus TO lr_mostatus.
      ELSEIF ls_mostatus-value_low = '3'.
        lv_sttgroup3 = '3'.
        lrs_mostatus-sign = 'I'.
        lrs_mostatus-option = 'EQ'.
        lrs_mostatus-low = 'REL'.
        APPEND lrs_mostatus TO lr_mostatus.
      ENDIF.
    ENDLOOP.
    IF lr_mostatus_gr IS INITIAL.
      lv_statusgroup = '0'.
    ENDIF.
    SELECT SINGLE  companycode
FROM i_companycode AS comcode
WHERE comcode~companycode IN @lr_compcode
INTO @DATA(lv_companycode).

    SELECT SINGLE fiscalperiodstartdate AS mindate
FROM i_fiscalcalyearperiodforcocode AS period_d
WHERE period_d~fiscalperiod IN @lr_period
AND period_d~fiscalyear IN @lr_fisyear
AND period_d~companycode IN @lr_compcode
 INTO @DATA(lv_datemin).

    SELECT SINGLE fiscalperiodenddate AS maxdate
    FROM i_fiscalcalyearperiodforcocode AS period_d
    WHERE period_d~fiscalperiod IN @lr_period
    AND period_d~fiscalyear IN @lr_fisyear
    AND period_d~companycode IN @lr_compcode
     INTO @DATA(lv_datemax).
    SELECT SINGLE  fiscalyear
FROM i_fiscalyearforcompanycode AS fiscalyear
WHERE fiscalyear~companycode IN @lr_compcode
 AND fiscalyear~fiscalyear IN @lr_fisyear
INTO @DATA(lv_fisyear).

    SELECT SINGLE  fiscalperiod
   FROM i_fiscalyearperiodforcmpnycode AS fiscalperiod
   WHERE fiscalperiod~companycode IN @lr_compcode
    AND fiscalperiod~fiscalyear IN @lr_fisyear
      AND fiscalperiod~fiscalperiod IN @lr_period
   INTO @DATA(lv_fisperiod).

    LOOP AT lr_headertext INTO DATA(ls_headertext).
      lv_headertext = ls_headertext-low.
    ENDLOOP.
    READ TABLE lr_pbtype INDEX 1 INTO DATA(ls_pbtype).
    lv_pbtype = ls_pbtype-low.
    DATA: lv_rule TYPE char03.
    SELECT

 glline~companycode,
 glline~fiscalyear,
 glline~fiscalperiod,
* glline~plant,
 glline~glaccount,
 costcenter_variant~zcostcenter AS costcenter,
 costcenter~costcentername AS costcentername,
 @lv_pbtype AS pb_type,
 glline~companycodecurrency AS pb_cuky,
 SUM( glline~amountincompanycodecurrency ) AS pb_amount

      FROM i_glaccountlineitem   AS glline
      INNER JOIN i_glaccountincompanycode  AS accountcompany ON accountcompany~glaccount = glline~glaccount
            AND accountcompany~companycode = glline~companycode AND accountcompany~accountisblockedforposting IS INITIAL
      LEFT JOIN i_costcentertext AS costcenter ON costcenter~costcenter = glline~accountassignment AND costcenter~language = @sy-langu
INNER JOIN ztb_prd_variant AS costcenter_variant ON costcenter_variant~zcostcenter = glline~accountassignment

WHERE glline~ledger = '0L' AND glline~sourceledger = '0L'
AND glline~postingdate >= @lv_datemin
AND glline~postingdate <= @lv_datemax
AND glline~companycode = @lv_companycode
       AND fiscalyear = @lv_fisyear
       AND fiscalperiod = @lv_fisperiod
*AND glline~accountingdocumenttype <> 'CO'
AND ( ( glline~glaccount LIKE '154%'  AND  glline~glaccount NOT LIKE '154%02'  AND  glline~glaccounttype = 'P') OR
 ( glline~glaccount LIKE '621%' OR glline~glaccount LIKE '622%' OR  glline~glaccount LIKE '627%'  ) )

GROUP BY
 glline~companycode,
 glline~fiscalyear,
 glline~fiscalperiod,
* glline~plant,
 glline~glaccount,
 costcenter_variant~zcostcenter ,
 costcenter~costcentername,
 glline~companycodecurrency
ORDER BY  glline~companycode,
 glline~fiscalyear,
 glline~fiscalperiod,
* glline~plant,
 glline~glaccount,
 costcenter_variant~zcostcenter
INTO TABLE @DATA(lt_glacount).
*    DELETE lt_glacount WHERE pb_amount IS INITIAL.

*      INTO CORRESPONDING FIELDS OF TABLE @lt_results.
    DATA: lr_close  TYPE RANGE OF aufnr,
          lr_stdata TYPE RANGE OF aufnr.
    SELECT DISTINCT 'I' AS sign, 'EQ' AS option,  mo_status~manufacturingorder AS low
    FROM i_manufacturingorderstatustext AS mo_status
    WHERE mo_status~statusshortname = 'CLSD' or mo_status~statusshortname = 'DLFL'
    INTO TABLE @lr_close.
    SELECT  DISTINCT 'I' AS sign, 'EQ' AS option,  mo_status~manufacturingorder AS low
    FROM i_manufacturingorderstatustext AS mo_status
    WHERE mo_status~statusshortname IN ( 'TECO', 'DLV', 'REL', 'PDLV' )
    AND mo_status~manufacturingorder NOT IN @lr_close
    AND mo_status~language = @sy-langu
    INTO TABLE @lr_stdata.
    SELECT mo_status~manufacturingorder,mo_status~statusshortname
    FROM i_manufacturingorder AS mo INNER JOIN
    i_manufacturingorderstatus AS mo_st ON mo_st~manufacturingorder = mo~manufacturingorder
        INNER JOIN i_manufacturingorderstatustext AS mo_status
        ON mo_status~manufacturingorder = mo_st~manufacturingorder
        AND mo_status~language = @sy-langu
        AND mo_status~statuscode = mo_st~statuscode

*        inner join I_StatusObjectStatusChange as objectchange on objectchange~StatusObject = concat( 'OR', mo~manufacturingorder )
*         and objectchange~StatusCode =  mo_status~statuscode

        WHERE mo_st~statusisactive IS NOT INITIAL
    AND mo~manufacturingorder IN @lr_stdata
    AND mo_status~statuscode NOT IN ( 'I0215', 'I0361' )
        ORDER BY mo_status~manufacturingorder,mo_status~statuscode
    INTO TABLE @DATA(lt_statuslist).

*select
*statusobject, statuscode
*from I_StatusObjectStatusChange as objectchange
*where objectchange~StatusObject = 'OR000006000287'
*into table @DATA(lt_statuschange).

    DATA: lv_status_combined TYPE string,
          lv_TECO             TYPE string,
          lv_DLV              TYPE string,
          LV_REL              TYPE string.
    TYPES: BEGIN OF lty_status,
             manufacturingorder TYPE aufnr,
             statusshortname    TYPE zde_char_255,
           END OF lty_status.
    DATA: lt_statuslist1 TYPE TABLE OF lty_status,
          ls_statuslist1 TYPE lty_status.
    " Tiến hành gom nhóm theo Manufacturing Order
    LOOP AT lt_statuslist ASSIGNING FIELD-SYMBOL(<lfs_group>)
      GROUP BY ( manufacturingorder = <lfs_group>-manufacturingorder )
      ASSIGNING FIELD-SYMBOL(<lfs_order_group>).

      " 1. Reset lại chuỗi trạng thái trước khi xử lý nhóm mới
      CLEAR lv_status_combined.

      " 2. Vòng lặp thứ nhất: Thu thập và nối toàn bộ trạng thái của Order này
      LOOP AT GROUP <lfs_order_group> ASSIGNING FIELD-SYMBOL(<lfs_row>).
        IF <lfs_row>-statusshortname IS NOT INITIAL.
        if <lfs_row>-statusshortname = 'TECO'.
        lv_TECO = 'TECO'.
        elseif <lfs_row>-statusshortname = 'DLV'.
        lv_DLV = 'DLV'.
        ELSEIF <lfs_row>-statusshortname = 'PDLV'.
        lv_DLV = 'PDLV'.
        elSEIF <lfs_row>-statusshortname = 'REL'.
        LV_REL = 'REL'.
        ELSE.
          IF lv_status_combined IS INITIAL.
            lv_status_combined = <lfs_row>-statusshortname.
          ELSE.
            lv_status_combined = |{ lv_status_combined } { <lfs_row>-statusshortname }|.
          ENDIF.
        ENDIF.
        ENDIF.
      ENDLOOP.

      ls_statuslist1-manufacturingorder = <lfs_order_group>-manufacturingorder.
      ls_statuslist1-statusshortname = lv_status_combined.
      if lv_teco is not INITIAL.
       ls_statuslist1-statusshortname = |{ lv_teco } { lv_dlv } { lv_status_combined }|.
       elSEIF LV_REL IS NOT INITIAL.
       ls_statuslist1-statusshortname = |{ LV_REL } { lv_dlv } { lv_status_combined }|.
      ENDIF.

      APPEND ls_statuslist1 TO lt_statuslist1.
      CLear: lv_dlv, lv_teco, LV_status_combined, ls_statuslist1.
    ENDLOOP.
    SORT lt_statuslist1 BY manufacturingorder.
    DELETE ADJACENT DUPLICATES FROM lt_statuslist1 COMPARING manufacturingorder.

    SELECT DISTINCT
     mo~manufacturingorder,
     mo~productionplant AS plant,
     mo~billofoperationsmaterial AS material,
     materialtext~productname AS materialname,
     wcost~costcenter AS costcenter_lsx,
     costcenter_lsx~costcentername AS costcentername_lsx,
     mo~actualdeliveredquantity AS pb_quantity,
     mo~productionunit AS pb_uom,
     aun~quantitydenominator,
     aun~quantitynumerator,
     i_product~baseunit,
     statuslist~statusshortname AS mo_status
    FROM
    @lt_statuslist1 AS statuslist
    INNER JOIN
    i_manufacturingorder AS mo ON mo~manufacturingorder = statuslist~manufacturingorder
    INNER JOIN i_manufacturingorderstatus AS mo_st ON mo_st~manufacturingorder = mo~manufacturingorder AND mo_st~statusisactive IS NOT INITIAL
    INNER JOIN i_manufacturingorderstatustext AS mo_status ON mo_status~manufacturingorder = mo~manufacturingorder AND mo_status~language = @sy-langu
    AND mo_status~statuscode = mo_st~statuscode
    INNER JOIN i_manufacturingorderoperation AS mo_opera ON mo_opera~manufacturingorder = mo~manufacturingorder
    INNER JOIN i_workcentercostcenter AS wcost ON mo_opera~workcenterinternalid  = wcost~workcenterinternalid
   INNER JOIN      i_product                               ON i_product~product = mo~billofoperationsmaterial
    LEFT JOIN i_producttext AS materialtext ON materialtext~product = mo~billofoperationsmaterial AND materialtext~language = @sy-langu
         LEFT JOIN i_costcentertext AS costcenter_lsx ON costcenter_lsx~costcenter = wcost~costcenter AND costcenter_lsx~language = @sy-langu
LEFT OUTER JOIN i_productunitsofmeasure AS aun       ON  aun~product         =  i_product~product
                                                            AND aun~isactiveentity  IS NOT INITIAL
                                                            AND aun~alternativeunit = 'M3'
left join I_materialdocumentitem_2 AS mditem on mditem~OrderID = mo~manufacturingorder
    WHERE
    mo~companycode = @lv_companycode
    AND mo_status~statusshortname IN ( 'DLV', 'TECO' , 'REL', 'PDLV' )
    AND  mo_status~statusshortname IN @lr_mostatus
    AND (
       ( mo~mfgorderactualcompletiondate >= @lv_datemin
    AND mo~mfgorderactualcompletiondate <= @lv_datemax
    AND mo_status~statusshortname = 'TECO'
    and mditem~POstingDate >= @lv_datemin and mditem~PostingDate <= @lv_datemax )
      OR ( mo~mfgorderitemactualdeliverydate >= @lv_datemin
    AND mo~mfgorderitemactualdeliverydate <= @lv_datemax
    AND ( mo_status~statusshortname = 'DLV'  OR mo_status~statusshortname = 'PDLV' )
    and mditem~POstingDate >= @lv_datemin and mditem~PostingDate <= @lv_datemax
    )
    OR ( mo_status~statusshortname = 'REL'  and mo~MfgOrderActualReleaseDate <= @lv_datemax and mo~MfgOrderActualReleaseDate >= @lv_datemin )
     )
     AND mo_status~manufacturingorder NOT IN @lr_close
     AND (
        ( ( statuslist~statusshortname LIKE '%TECO%' AND statuslist~statusshortname LIKE 'TECO DLV%' )
          AND @lv_sttgroup1 = '1' )
     OR ( ( statuslist~statusshortname LIKE '%TECO%' AND statuslist~statusshortname LIKE '%PDLV%' )
     AND @lv_sttgroup2 = '2' )
     OR ( ( statuslist~statusshortname LIKE '%REL%' ) AND @lv_sttgroup3 = '3' )
     OR ( @lv_statusgroup = '0' AND
           ( statuslist~statusshortname LIKE 'TECO DLV%' OR statuslist~statusshortname LIKE 'TECO PLV%' OR statuslist~statusshortname LIKE 'REL%' )
           )
     )
    AND ( ( mo~actualdeliveredquantity IS NOT INITIAL and @lv_pbtype IN ( '1', '2' ) ) or @lv_pbtype = '3' )
     ORDER BY
      mo~manufacturingorder
    INTO TABLE @DATA(lt_lsx).
    DELETE ADJACENT DUPLICATES FROM lt_lsx COMPARING manufacturingorder.

    SELECT costcenter_lsx, SUM( pb_quantity  ) AS sumquantity
    FROM @lt_lsx AS datalsx
    GROUP BY  costcenter_lsx
    ORDER BY  costcenter_lsx
    INTO TABLE @DATA(lt_sumlsx).

    SELECT pb_type, doc~companycode, doc~fiscalyear, doc~fiscalperiod, glaccount, costcenter, manufacturingorder,
     belnr, fidoc~reversedocument AS belnr_r
    FROM ztb_pbcp_lsx_doc AS doc
LEFT JOIN i_journalentry AS fidoc ON fidoc~accountingdocument = doc~belnr
AND fidoc~companycode = doc~companycode
AND fidoc~fiscalyear = doc~gjahr
    WHERE doc~companycode = @lv_companycode
    AND doc~fiscalyear      =    @lv_fisyear
    AND doc~fiscalperiod =  @lv_fisperiod
    and pb_type = @lv_pbtype
    ORDER BY
    pb_type, doc~companycode, doc~fiscalyear, doc~fiscalperiod, glaccount, costcenter, manufacturingorder, belnr, belnr_r
    INTO TABLE @DATA(lt_doc).


    SELECT *
    FROM ztb_pbcp_lsx_log AS doc
    WHERE doc~companycode = @lv_companycode
    AND doc~fiscalyear      =    @lv_fisyear
    AND doc~fiscalperiod =  @lv_fisperiod
    and doc~pb_type = @lv_pbtype
    ORDER BY
    pb_type, doc~companycode, doc~fiscalyear, doc~fiscalperiod, glaccount, costcenter, manufacturingorder, belnr, belnr_r
    INTO TABLE @DATA(lt_logitem).

*    IF lv_pbtype = '3'.
      SELECT glaccount, costcenter, manufacturingorder, ztylephanbo
      FROM ztb_tlpb_zma01e
      WHERE created_by = @sy-uname
      ORDER BY glaccount, costcenter, manufacturingorder
      INTO TABLE @DATA(lt_tyle).
      SELECT pb_type, log~companycode, log~fiscalyear, log~fiscalperiod, log~glaccount, log~costcenter, log~manufacturingorder,belnr,
      fidoc~reversedocument AS belnr_r, pb_heso
      FROM ztb_pbcp_lsx_log AS log
      LEFT JOIN i_journalentry AS fidoc ON fidoc~accountingdocument = log~belnr
AND fidoc~companycode = log~companycode
AND fidoc~fiscalyear = log~gjahr

      WHERE log~companycode = @lv_companycode
      AND log~fiscalyear      =    @lv_fisyear
      AND log~fiscalperiod =  @lv_fisperiod
      and pb_type = @lv_pbtype
      ORDER BY
      pb_type, log~companycode, log~fiscalyear, log~fiscalperiod, log~glaccount, log~costcenter, log~manufacturingorder,belnr, belnr_r
      INTO TABLE @DATA(lt_log).
*
*    ELSE
    IF lv_pbtype = '3'.
      SELECT fiscalyear, fiscalperiod,  zstt, glaccount, costcenter, manufacturingorder, lsx_amount
           FROM ztb_ma_pbcp_upl

           WHERE
*          created_by = @sy-uname AND
           companycode = @lv_companycode
           AND fiscalyear      =    @lv_fisyear
           AND fiscalperiod =  @lv_fisperiod
           ORDER BY fiscalyear, fiscalperiod,glaccount, costcenter, manufacturingorder
           INTO TABLE @DATA(lt_amountupl).

      SELECT pb_type, log~companycode, log~fiscalyear, log~fiscalperiod, log~glaccount, costcenter, manufacturingorder,belnr,
      fidoc~reversedocument AS belnr_r, lsx_amount
      FROM ztb_pbcp_lsx_log AS log
        LEFT JOIN i_journalentry AS fidoc ON fidoc~accountingdocument = log~belnr
AND fidoc~companycode = log~companycode
AND fidoc~fiscalyear = log~gjahr
      WHERE log~companycode = @lv_companycode
      AND log~fiscalyear      =    @lv_fisyear
      AND log~fiscalperiod =  @lv_fisperiod
      and pb_type = @lv_pbtype
      ORDER BY
      pb_type, log~companycode, log~fiscalyear, log~fiscalperiod, glaccount, costcenter, manufacturingorder,belnr, belnr_r
      INTO TABLE @DATA(lt_logup).
    ENDIF.

    DATA: lv_stt TYPE int8.
    DATA: ls_result LIKE LINE OF lt_results.

    "==========================================logic phase 2=====================================
    TYPES: BEGIN OF lty_sumglcost,
             costcenter  TYPE  kostl,
             glaccount   TYPE  saknr,
             sumquantity TYPE zde_quantity,
           END OF lty_sumglcost.
    DATA: lt_sumglsx TYPE TABLE OF lty_sumglcost,
          ls_sumglsx TYPE lty_sumglcost.
    SORT lt_glacount BY glaccount.
    LOOP AT lt_glacount INTO DATA(ls_glaccount).
      LOOP AT lt_lsx INTO DATA(ls_lsx) WHERE costcenter_lsx = ls_glaccount-costcenter.
        ls_result = CORRESPONDING #( ls_lsx ).

        ls_result-companycode = ls_glaccount-companycode.
        ls_result-fiscalyear = ls_glaccount-fiscalyear.
        ls_result-fiscalperiod = ls_glaccount-fiscalperiod.
        ls_result-documentdate = lv_datemax.
        ls_result-postingdate = lv_datemax.
        ls_result-accountingdocumenttype = 'PB'.
        ls_result-datemin = lv_datemin.
        ls_result-datemax = lv_datemax.
        ls_result-glaccount = ls_glaccount-glaccount.
        ls_result-pb_glaccount = ls_result-glaccount.
        ls_result-glgroup = |{ ls_result-glaccount(3) }*|.
        ls_result-costcenter = ls_glaccount-costcenter.
        ls_result-costcentername = ls_glaccount-costcentername.
        ls_result-pb_type = ls_glaccount-pb_type.
        ls_result-pb_cuky = ls_glaccount-pb_cuky.
        ls_result-pb_amount  = ls_glaccount-pb_amount.
        ls_result-mostatuskey = lv_mostatus_key.
        READ TABLE lt_doc INTO DATA(ls_doc) WITH KEY companycode = ls_result-companycode
                                                     fiscalyear  = ls_result-fiscalyear
                                                     fiscalperiod = ls_result-fiscalperiod BINARY SEARCH.
        IF sy-subrc = 0.
          ls_result-journalentry =    ls_doc-belnr.
          ls_result-journalentryreversed      =    ls_doc-belnr_r.
        ENDIF.
*        READ TABLE lt_sumlsx INTO DATA(ls_sumlsx) WITH KEY costcenter_lsx = ls_glaccount-costcenter BINARY SEARCH.
*        IF sy-subrc = 0.
*
*          ls_result-pb_sumquantity = ls_sumlsx-sumquantity.
*        ENDIF.
        ls_result-pb_bun = ls_lsx-pb_uom.

        IF lv_pbtype = '1'.
*          IF ls_result-pb_sumquantity IS NOT INITIAL.
*            ls_result-pb_heso = round( val = ls_result-pb_quantity / ls_sumlsx-sumquantity dec = 3 ).
*            ls_result-lsx_amount = ls_result-pb_amount * ( ls_result-pb_quantity / ls_sumlsx-sumquantity ).
*          ENDIF.

          ls_sumglsx-glaccount = ls_result-glaccount.
          ls_sumglsx-costcenter = ls_result-costcenter.
          ls_sumglsx-sumquantity += ls_lsx-pb_quantity.
*        ELSEIF lv_pbtype = '2'.

        ELSEIF lv_pbtype = '2'.
          ls_result-pb_bun = ls_lsx-baseunit.

          ls_sumglsx-glaccount = ls_result-glaccount.
          ls_sumglsx-costcenter = ls_result-costcenter.
          IF ls_lsx-quantitydenominator IS NOT INITIAL.
            ls_result-pb_quantity_bun = ( ls_lsx-pb_quantity / ls_lsx-quantitydenominator * ls_lsx-quantitynumerator ).
            ls_sumglsx-sumquantity += ( ls_lsx-pb_quantity / ls_lsx-quantitydenominator * ls_lsx-quantitynumerator ) .
          ELSE.
            ls_sumglsx-sumquantity +=  ls_lsx-pb_quantity  .
            ls_result-pb_quantity_bun = ls_lsx-pb_quantity .
          ENDIF.

        ELSEIF lv_pbtype = '3'.
          READ TABLE lt_logup INTO DATA(ls_logup) WITH KEY companycode = ls_result-companycode
                                                       fiscalyear  = ls_result-fiscalyear
                                                       fiscalperiod = ls_result-fiscalperiod
                                                       glaccount = ls_result-glaccount
                                                       costcenter = ls_result-costcenter
                                                       manufacturingorder = ls_result-manufacturingorder
                                                       belnr = ls_result-journalentry
                                                       belnr_r = ls_result-journalentryreversed
                                                       BINARY SEARCH.
          IF sy-subrc = 0.
            ls_result-lsx_amount = ls_logup-lsx_amount.
          ELSE.
            READ TABLE lt_amountupl INTO DATA(ls_amtupl) WITH KEY fiscalyear = ls_result-fiscalyear
                                                                  fiscalperiod = ls_result-fiscalperiod
                                                                  glaccount = ls_result-glaccount
                                                                  costcenter = ls_result-costcenter
                                                                  manufacturingorder = ls_result-manufacturingorder
                                                                   BINARY SEARCH.

            IF sy-subrc = 0.
              ls_result-lsx_amount = ls_amtupl-lsx_amount.
            ENDIF.
          ENDIF.

        ELSE.
          READ TABLE lt_log INTO DATA(ls_log) WITH KEY companycode = ls_result-companycode
                                                       fiscalyear  = ls_result-fiscalyear
                                                       fiscalperiod = ls_result-fiscalperiod
                                                       glaccount = ls_result-glaccount
                                                       costcenter = ls_result-costcenter
                                                       manufacturingorder = ls_result-manufacturingorder
                                                       belnr = ls_result-journalentry
                                                       belnr_r = ls_result-journalentryreversed
                                                       BINARY SEARCH.
          IF sy-subrc = 0.
            ls_result-pb_heso = ls_log-pb_heso.
            ls_result-lsx_amount = ls_result-pb_amount * ls_result-pb_heso.
          ELSE.
            READ TABLE lt_tyle INTO DATA(ls_tyle) WITH KEY glaccount = ls_result-glaccount
                                                           costcenter = ls_result-costcenter
                                                           manufacturingorder = ls_result-manufacturingorder BINARY SEARCH.

            IF sy-subrc = 0.
              ls_result-pb_heso = ls_tyle-ztylephanbo.
              ls_result-lsx_amount = ls_result-pb_amount * ls_result-pb_heso.
            ENDIF.
          ENDIF.
        ENDIF.

        READ TABLE lt_logitem INTO DATA(ls_logitem) WITH KEY companycode = ls_result-companycode
                                                       fiscalyear  = ls_result-fiscalyear
                                                       fiscalperiod = ls_result-fiscalperiod
                                                       glaccount = ls_result-glaccount
                                                       costcenter = ls_result-costcenter
                                                       manufacturingorder = ls_result-manufacturingorder
                                                       belnr = ls_result-journalentry
                                                       BINARY SEARCH.
        IF sy-subrc = 0.
          IF  ls_result-journalentryreversed IS INITIAL AND ls_result-journalentry IS NOT INITIAL.
            ls_result-pb_amount = ls_logitem-pb_amount.
            ls_result-lsx_amount = ls_logitem-lsx_amount.

          ENDIF.
        ENDIF.
        APPEND ls_result TO lt_results.
        CLEAR: ls_result.
      ENDLOOP.
      APPEND ls_sumglsx TO lt_sumglsx.
      CLEAR: ls_sumglsx.
    ENDLOOP.
    SORT lt_sumglsx BY glaccount costcenter .
    IF lr_glgroup  IS NOT INITIAL.
      DELETE lt_results  WHERE glgroup NOT IN lr_glgroup .
    ENDIF.
     DELETE lt_results  WHERE pb_Amount is inITIAL.
    SORT lt_results BY companycode glaccount costcenter manufacturingorder.
    DATA(lt_checkend) = lt_results.
    SORT lt_checkend BY companycode  glaccount costcenter ASCENDING manufacturingorder DESCENDING.
    DELETE ADJACENT DUPLICATES FROM lt_checkend COMPARING companycode glaccount costcenter.


    DATA: lv_sumamount    TYPE zde_amount,
          lv_sumanoumtend TYPE zde_amount.
    LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<lfs_results>).

      lv_stt  += 1.
      <lfs_results>-zstt = lv_stt.
      READ TABLE lt_sumglsx INTO DATA(ls_sumlsx) WITH KEY  glaccount = <lfs_results>-glaccount
                                                           costcenter = <lfs_results>-costcenter BINARY SEARCH.
      IF sy-subrc = 0.

        <lfs_results>-pb_sumquantity = ls_sumlsx-sumquantity.
      ENDIF.
      IF lv_pbtype = '1' .

        IF <lfs_results>-pb_sumquantity IS NOT INITIAL.
          <lfs_results>-pb_heso = round( val = <lfs_results>-pb_quantity / ls_sumlsx-sumquantity dec = 3 ).
          <lfs_results>-lsx_amount = <lfs_results>-pb_amount * ( <lfs_results>-pb_quantity / ls_sumlsx-sumquantity ).
        ENDIF.

      ELSEIF lv_pbtype = '2' .


        IF <lfs_results>-pb_sumquantity IS NOT INITIAL.
          <lfs_results>-pb_heso = round( val = <lfs_results>-pb_quantity_bun / ls_sumlsx-sumquantity dec = 3 ).
          <lfs_results>-lsx_amount = <lfs_results>-pb_amount * ( <lfs_results>-pb_quantity_bun / ls_sumlsx-sumquantity ).
        ENDIF.
      ENDIF.
      if lv_pbtype <> '3'.
      lv_sumamount += <lfs_results>-lsx_amount.
      lv_sumanoumtend += <lfs_results>-lsx_amount.
      READ TABLE lt_checkend INTO DATA(ls_checkend) WITH KEY companycode = <lfs_results>-companycode
                                                           glaccount = <lfs_results>-glaccount
                                                           costcenter = <lfs_results>-costcenter
                                                           manufacturingorder = <lfs_results>-manufacturingorder BINARY SEARCH.
      IF sy-subrc = 0.
        IF lv_sumanoumtend <> <lfs_results>-pb_amount.
          lv_sumamount = lv_sumamount - <lfs_results>-lsx_amount.
          <lfs_results>-lsx_amount = <lfs_results>-pb_amount - lv_sumamount.
        ENDIF.
        CLEAR: lv_sumamount, lv_sumanoumtend.
      ENDIF.
      ENDIF.
    ENDLOOP.


    CLEAR: lv_stt.
    TRY.
        "export data entity======================================================
        IF lt_results IS NOT INITIAL.


          " Request Sorting
          DATA: lv_sort_string TYPE string.
          DATA(sort_elements) = io_request->get_sort_elements( ).
          IF sort_elements IS NOT INITIAL.
            DATA(lt_sort_criteria) = VALUE string_table( FOR sort_element IN sort_elements
                                                       ( sort_element-element_name && COND #( WHEN sort_element-descending = abap_true
                                                                                              THEN ' descending'
                                                                                              ELSE ' ascending' ) ) ).

            IF lt_sort_criteria IS INITIAL.
              lv_sort_string = 'primary key'.
            ELSE.
              lv_sort_string = concat_lines_of( table = lt_sort_criteria sep = `, ` ).
            ENDIF.

          ENDIF.
          IF lv_sort_string IS NOT INITIAL.
            SELECT * FROM @lt_results AS data  ORDER BY (lv_sort_string) INTO  TABLE @lt_results.
          ELSE.
            SELECT * FROM @lt_results AS data ORDER BY companycode, plant, glaccount, costcenter INTO  TABLE @lt_results.
          ENDIF.


          IF top < 0.
            top = 1.
          ENDIF.

          IF lines( lt_results ) > 1.
            LOOP AT lt_results INTO DATA(ls_row) FROM skip + 1 TO skip + top.
              APPEND ls_row TO lt_result_page.
            ENDLOOP.
          ELSE.
            lt_result_page = lt_results.
          ENDIF.




        ENDIF.

        io_response->set_data( lt_result_page ).
        IF io_request->is_total_numb_of_rec_requested( ).

          io_response->set_total_number_of_records( lines( lt_results ) ).
        ENDIF.


      CATCH cx_root INTO DATA(lv_erorr).
        IF io_request->is_total_numb_of_rec_requested( ).
          io_response->set_data( lt_result_page ).
          io_response->set_total_number_of_records( 0 ).
        ENDIF.
    ENDTRY.
  ENDMETHOD.


  METHOD   if_rap_query_request~get_aggregation.
  ENDMETHOD.


  METHOD   if_rap_query_request~get_entity_id.
  ENDMETHOD.


  METHOD   if_rap_query_request~get_filter.
  ENDMETHOD.


  METHOD   if_rap_query_request~get_paging.
  ENDMETHOD.


  METHOD   if_rap_query_request~get_parameters.
  ENDMETHOD.


  METHOD   if_rap_query_request~get_requested_elements.
  ENDMETHOD.


  METHOD   if_rap_query_request~get_search_expression.
  ENDMETHOD.


  METHOD   if_rap_query_request~get_sort_elements.
  ENDMETHOD.


  METHOD   if_rap_query_request~is_data_requested.
  ENDMETHOD.


  METHOD   if_rap_query_request~is_total_numb_of_rec_requested.
  ENDMETHOD.
ENDCLASS.
