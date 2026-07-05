CLASS zcl_readdata_pbcp DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS read_data
      IMPORTING iv_para TYPE zma_i_zma01e_pbcp
      EXPORTING lt_data TYPE ANY TABLE.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_READDATA_PBCP IMPLEMENTATION.


  METHOD read_data.
    DATA: lt_results      TYPE STANDARD TABLE OF  zma_i_zma01e_pbcp.
    DATA: lr_glgroup     TYPE if_rap_query_filter=>tt_range_option,
          lr_glmostt     TYPE if_rap_query_filter=>tt_range_option,
          lr_grmostt     TYPE if_rap_query_filter=>tt_range_option,
          ls_glmostt     LIKE LINE OF lr_glmostt,
          ls_grmostt     LIKE LINE OF lr_grmostt,
          lv_statusgroup TYPE zde_char1,
          lv_sttgroup1   TYPE zde_char1,
          lv_sttgroup2   TYPE zde_char1,
          lv_sttgroup3   TYPE zde_char1.
    SPLIT iv_para-glgroup_op AT '*' INTO TABLE DATA(lt_glgroup).
    SPLIT iv_para-mostatuskey AT ',' INTO TABLE DATA(lt_mostatus).
    LOOP AT lt_mostatus INTO DATA(ls_mostatus).
*ls_grmostt-option = 'EQ'.
*ls_grmostt-sign = 'I'.
*ls_grmostt-low = ls_mostatus.
*APPEND ls_glmostt TO lr_grmostt.
      IF ls_mostatus = '1'.
        lv_sttgroup1 = '1'.
      ELSEIF ls_mostatus = '2'.
        lv_sttgroup2 = '2'.
      ELSEIF ls_mostatus = '3'.
        lv_sttgroup3 = '3'.
      ENDIF.

    ENDLOOP.
    IF lv_sttgroup1 IS NOT INITIAL AND lv_sttgroup2 IS NOT INITIAL AND lv_sttgroup3 IS NOT INITIAL.
      lv_statusgroup = '0'.
    ENDIF.

    DATA: lv_mostatus  TYPE zde_char50,
          lrs_mostatus LIKE LINE OF lr_glmostt.


    IF iv_para-mostatuskey = '1'.
      lrs_mostatus-sign = 'I'.
      lrs_mostatus-option = 'EQ'.
      lrs_mostatus-low = 'TECO'.
      APPEND lrs_mostatus TO  lr_glmostt.
      lrs_mostatus-sign = 'I'.
      lrs_mostatus-option = 'EQ'.
      lrs_mostatus-low = 'DLV'.
      APPEND lrs_mostatus TO  lr_glmostt.
    ELSEIF iv_para-mostatuskey = '2'.
      lrs_mostatus-sign = 'I'.
      lrs_mostatus-option = 'EQ'.
      lrs_mostatus-low = 'TECO'.
      APPEND lrs_mostatus TO  lr_glmostt.
      lrs_mostatus-sign = 'I'.
      lrs_mostatus-option = 'EQ'.
      lrs_mostatus-low = 'PDLV'.
      APPEND lrs_mostatus TO  lr_glmostt.
    ELSEIF iv_para-mostatuskey = '3'.
      lrs_mostatus-sign = 'I'.
      lrs_mostatus-option = 'EQ'.
      lrs_mostatus-low = 'REL'.
      APPEND lrs_mostatus TO  lr_glmostt.

    ENDIF.




    SELECT

 glline~companycode,
 glline~fiscalyear,
 glline~fiscalperiod,
* glline~plant,
 glline~glaccount,
 glline~costcenter,
 costcenter~costcentername AS costcentername,
 @iv_para-pb_type AS pb_type,
 glline~companycodecurrency AS pb_cuky,
 SUM( glline~amountincompanycodecurrency ) AS pb_amount

      FROM i_glaccountlineitem   AS glline
      LEFT JOIN i_costcentertext AS costcenter ON costcenter~costcenter = glline~costcenter AND costcenter~language = @sy-langu
INNER JOIN ztb_prd_variant AS costcenter_variant ON costcenter_variant~zcostcenter = glline~accountassignment

WHERE glline~ledger = '0L' AND glline~sourceledger = '0L'
AND glline~postingdate >= @iv_para-datemin
AND glline~postingdate <= @iv_para-datemax
AND glline~companycode = @iv_para-companycode
       AND fiscalyear = @iv_para-fiscalyear
       AND fiscalperiod = @iv_para-fiscalperiod
AND ( ( glline~glaccount LIKE '154%'  AND  glline~glaccount NOT LIKE '154%02'  AND  glline~glaccounttype = 'P') OR
 ( glline~glaccount LIKE '621%' OR glline~glaccount LIKE '622%' OR  glline~glaccount LIKE '627%'  ) )

GROUP BY
 glline~companycode,
 glline~fiscalyear,
 glline~fiscalperiod,
* glline~plant,
 glline~glaccount,
 glline~costcenter,
 costcenter~costcentername,
 glline~companycodecurrency
ORDER BY  glline~companycode,
 glline~fiscalyear,
 glline~fiscalperiod,
* glline~plant,
 glline~glaccount,
 glline~costcenter
INTO TABLE @DATA(lt_glacount).
    DELETE lt_glacount WHERE pb_amount IS INITIAL.

    DATA: lr_close  TYPE RANGE OF aufnr,
          lr_stdata TYPE RANGE OF aufnr.
    SELECT 'I' AS sign, 'EQ' AS option,  mo_status~manufacturingorder AS low
    FROM i_manufacturingorderstatustext AS mo_status
    WHERE  mo_status~statusshortname = 'CLSD' or mo_status~statusshortname = 'DLFL'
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
        WHERE mo_st~statusisactive IS NOT INITIAL
    AND mo~manufacturingorder IN @lr_stdata
    AND mo_status~statuscode NOT IN ( 'I0215', 'I0361' )
        ORDER BY mo_status~manufacturingorder,mo_status~statuscode
    INTO TABLE @DATA(lt_statuslist).

    DATA: lv_status_combined TYPE string,
          lv_teco            TYPE string,
          lv_dlv             TYPE string,
          lv_rel             TYPE string.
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
          IF <lfs_row>-statusshortname = 'TECO'.
            lv_teco = 'TECO'.
          ELSEIF <lfs_row>-statusshortname = 'DLV'.
            lv_dlv = 'DLV'.
          ELSEIF <lfs_row>-statusshortname = 'PDLV'.
            lv_dlv = 'PDLV'.
          ELSEIF <lfs_row>-statusshortname = 'REL'.
            lv_rel = 'REL'.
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
      IF lv_teco IS NOT INITIAL.
        ls_statuslist1-statusshortname = |{ lv_teco } { lv_dlv } { lv_status_combined }|.
      ELSEIF lv_rel IS NOT INITIAL.
        ls_statuslist1-statusshortname = |{ lv_rel } { lv_dlv } { lv_status_combined }|.
      ENDIF.

      APPEND ls_statuslist1 TO lt_statuslist1.
      CLEAR: lv_dlv, lv_teco, lv_status_combined, ls_statuslist1.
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
*    mo_status~statusshortname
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
LEFT JOIN i_materialdocumentitem_2 AS mditem ON mditem~orderid = mo~manufacturingorder
       WHERE mo~companycode = @iv_para-companycode
    AND mo_status~statusshortname IN ( 'DLV', 'TECO', 'REL' , 'PDLV' )
    AND (
       ( mo~mfgorderactualcompletiondate >= @iv_para-datemin
    AND mo~mfgorderactualcompletiondate <= @iv_para-datemax
    AND mo_status~statusshortname = 'TECO'
     AND mditem~postingdate >= @iv_para-datemin AND mditem~postingdate <= @iv_para-datemax )
      OR ( mo~mfgorderitemactualdeliverydate >= @iv_para-datemin
    AND mo~mfgorderitemactualdeliverydate <= @iv_para-datemax
    AND mo_status~statusshortname = 'DLV'  OR mo_status~statusshortname = 'PDLV'
     AND mditem~postingdate >= @iv_para-datemin AND mditem~postingdate <= @iv_para-datemax )

      OR ( mo_status~statusshortname = 'REL'  AND mo~mfgorderactualreleasedate <= @iv_para-datemax  AND mo~mfgorderactualreleasedate >= @iv_para-datemin )
     )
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
    AND mo_status~statusshortname  IN @lr_glmostt
        AND mo_status~manufacturingorder NOT IN @lr_close
   AND ( ( mo~actualdeliveredquantity IS NOT INITIAL AND @iv_para-pb_type IN ( '1', '2' ) ) OR @iv_para-pb_type = '3' )

     ORDER BY
      mo~manufacturingorder
    INTO TABLE @DATA(lt_lsx).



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
     WHERE doc~companycode = @iv_para-companycode
     AND doc~fiscalyear      =   @iv_para-fiscalyear
     AND doc~fiscalperiod =  @iv_para-fiscalperiod
     and doc~pb_type = @iv_para-pb_type
     ORDER BY
     pb_type, doc~companycode, doc~fiscalyear, doc~fiscalperiod, glaccount, costcenter, manufacturingorder, belnr, belnr_r
     INTO TABLE @DATA(lt_doc).
    SELECT *
    FROM ztb_pbcp_lsx_log AS doc
     WHERE companycode = @iv_para-companycode
     AND fiscalyear      =   @iv_para-fiscalyear
     AND fiscalperiod =  @iv_para-fiscalperiod
       and pb_type = @iv_para-pb_type
    ORDER BY
    pb_type, doc~companycode, doc~fiscalyear, doc~fiscalperiod, glaccount, costcenter, manufacturingorder, belnr, belnr_r
    INTO TABLE @DATA(lt_logitem).

    IF iv_para-pb_type = '3'.
*      SELECT glaccount, costcenter, manufacturingorder, ztylephanbo
*      FROM ztb_tlpb_zma01e
*      WHERE created_by = @sy-uname
*      INTO TABLE @DATA(lt_tyle).
 SELECT pb_type, log~companycode, log~fiscalyear, log~fiscalperiod, log~glaccount, log~costcenter, log~manufacturingorder,belnr,
      fidoc~reversedocument AS belnr_r, pb_heso
      FROM ztb_pbcp_lsx_log AS log
      LEFT JOIN i_journalentry AS fidoc ON fidoc~accountingdocument = log~belnr
AND fidoc~companycode = log~companycode
AND fidoc~fiscalyear = log~gjahr
    WHERE log~companycode = @iv_para-companycode
    AND log~fiscalyear      =   @iv_para-fiscalyear
    AND log~fiscalperiod =  @iv_para-fiscalperiod
      and pb_type = @iv_para-pb_type
      ORDER BY
      pb_type, log~companycode, log~fiscalyear, log~fiscalperiod, glaccount, costcenter, manufacturingorder,belnr, belnr_r
      INTO TABLE @DATA(lt_log).


      SELECT fiscalyear, fiscalperiod,  zstt, glaccount, costcenter, manufacturingorder, lsx_amount
           FROM ztb_ma_pbcp_upl

           WHERE
           companycode =  @iv_para-companycode
           AND fiscalyear      =   @iv_para-fiscalyear
           AND fiscalperiod =  @iv_para-fiscalperiod
           ORDER BY fiscalyear, fiscalperiod,glaccount, costcenter, manufacturingorder
           INTO TABLE @DATA(lt_amountupl).


      SELECT pb_type, log~companycode, log~fiscalyear, log~fiscalperiod, log~glaccount, costcenter, manufacturingorder,belnr,
      fidoc~reversedocument AS belnr_r, lsx_amount
      FROM ztb_pbcp_lsx_log AS log
        LEFT JOIN i_journalentry AS fidoc ON fidoc~accountingdocument = log~belnr
AND fidoc~companycode = log~companycode
AND fidoc~fiscalyear = log~gjahr
      WHERE log~companycode = @iv_para-companycode
      AND log~fiscalyear      =  @iv_para-fiscalyear
      AND log~fiscalperiod =  @iv_para-fiscalperiod
      and pb_type = @iv_para-PB_Type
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
        ls_result-documentdate = iv_para-documentdate.
        ls_result-postingdate = iv_para-postingdate.
        ls_result-accountingdocumenttype = 'PB'.
        ls_result-datemin = iv_para-datemin.
        ls_result-datemax = iv_para-datemax.
        ls_result-glaccount = ls_glaccount-glaccount.
        ls_result-pb_glaccount = ls_result-glaccount.
        ls_result-glgroup = |{ ls_result-glaccount(3) }*|.
        ls_result-costcenter = ls_glaccount-costcenter.
        ls_result-costcentername = ls_glaccount-costcentername.
        ls_result-pb_type = ls_glaccount-pb_type.
        ls_result-pb_cuky = ls_glaccount-pb_cuky.
        ls_result-pb_amount  = ls_glaccount-pb_amount.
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


        IF iv_para-pb_type = '1'.
*          IF ls_result-pb_sumquantity IS NOT INITIAL.
*            ls_result-pb_heso = round( val = ls_result-pb_quantity / ls_sumlsx-sumquantity dec = 3 ).
*            ls_result-lsx_amount = ls_result-pb_amount * ( ls_result-pb_quantity / ls_sumlsx-sumquantity ).
*          ENDIF.

          ls_sumglsx-glaccount = ls_result-glaccount.
          ls_sumglsx-costcenter = ls_result-costcenter.
          ls_sumglsx-sumquantity += ls_lsx-pb_quantity.
        ELSEIF iv_para-pb_type = '2'.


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
        ELSEIF iv_para-pb_type = '3'.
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
*            READ TABLE lt_tyle INTO DATA(ls_tyle) WITH KEY glaccount = ls_result-glaccount
*                                                           costcenter = ls_result-costcenter
*                                                           manufacturingorder = ls_result-manufacturingorder BINARY SEARCH.
*
*            IF sy-subrc = 0.
*              ls_result-pb_heso = ls_tyle-ztylephanbo.
*              ls_result-lsx_amount = ls_result-pb_amount * ls_result-pb_heso.
*            ENDIF.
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
    SORT lt_sumglsx BY glaccount costcenter.
    LOOP AT lt_glgroup INTO DATA(ls_glgroup).
      DELETE lt_results WHERE glgroup <> |{ ls_glgroup }*|.
    ENDLOOP.
    DELETE lt_results  WHERE pb_amount IS INITIAL.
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
      IF iv_para-pb_type = '1' .
        IF <lfs_results>-pb_sumquantity IS NOT INITIAL.
          <lfs_results>-pb_heso = round( val = <lfs_results>-pb_quantity / ls_sumlsx-sumquantity dec = 3 ).
          <lfs_results>-lsx_amount = <lfs_results>-pb_amount * ( <lfs_results>-pb_quantity / ls_sumlsx-sumquantity ).
        ENDIF.

      ELSEIF iv_para-pb_type = '2' .
        IF <lfs_results>-pb_sumquantity IS NOT INITIAL.
          <lfs_results>-pb_heso = round( val = <lfs_results>-pb_quantity_bun / ls_sumlsx-sumquantity dec = 3 ).
          <lfs_results>-lsx_amount = <lfs_results>-pb_amount * ( <lfs_results>-pb_quantity_bun / ls_sumlsx-sumquantity ).
        ENDIF.
      ENDIF.
      if iv_para-pb_type <> '3'.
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
    lt_data = lt_results.
  ENDMETHOD.
ENDCLASS.
