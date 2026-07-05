CLASS lhc_zma_i_zma01e_pbcp DEFINITION INHERITING FROM cl_abap_behavior_handler.
  CLASS-DATA: mt_post_keys TYPE STANDARD TABLE OF zma_i_zma01e_pbcp WITH DEFAULT KEY,
              lv_reversed  TYPE char1_run_type,
              lv_input     TYPE char1_run_type,
              lv_error     TYPE char1_run_type,
              lv_tyle      TYPE zde_attachment_tmpl.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zma_i_zma01e_pbcp RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zma_i_zma01e_pbcp RESULT result.

    METHODS read FOR READ
      IMPORTING keys FOR READ zma_i_zma01e_pbcp RESULT result.
*    METHODS update FOR MODIFY
*      IMPORTING keys FOR UPDATE zma_i_zma01e_pbcp.
    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK zma_i_zma01e_pbcp.

    METHODS post FOR MODIFY
      IMPORTING keys FOR ACTION zma_i_zma01e_pbcp~post RESULT result.

    METHODS reversed FOR MODIFY
      IMPORTING keys FOR ACTION zma_i_zma01e_pbcp~reversed RESULT result.
    METHODS inputtyle FOR MODIFY
      IMPORTING keys FOR ACTION zma_i_zma01e_pbcp~inputtyle RESULT result.
    METHODS uploadtyle FOR MODIFY
      IMPORTING keys FOR ACTION zma_i_zma01e_pbcp~uploadtyle RESULT result.

ENDCLASS.

CLASS lhc_zma_i_zma01e_pbcp IMPLEMENTATION.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD read.
*   READ ENTITIES OF zma_i_zma01e_pbcp IN LOCAL MODE
*        ENTITY zma_i_zma01e_pbcp
*        FROM CORRESPONDING #( keys )
*        RESULT result.


  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

  METHOD post.
    " Lưu lại keys để dùng sau ở finalize
    mt_post_keys = CORRESPONDING #( keys ).
    result = VALUE #( FOR key1 IN keys (
                         %cid_ref = key1-%cid_ref
                       ) ).
  ENDMETHOD.

  METHOD reversed.
    lv_reversed = 'X'.
    " Lưu lại keys để dùng sau ở finalize
    mt_post_keys = CORRESPONDING #( keys ).
    result = VALUE #( FOR key1 IN keys (
                         %cid_ref = key1-%cid_ref
                       ) ).
  ENDMETHOD.

  METHOD inputtyle.

    lv_input = abap_true.
    mt_post_keys = CORRESPONDING #( keys ).
    IF lines( mt_post_keys ) > 1.
      lv_error = abap_true.
    ELSE.
      READ TABLE keys INDEX 1 INTO DATA(ls_key).
      lv_tyle = ls_key-%param-attachment.

    ENDIF.
  ENDMETHOD.

  METHOD uploadtyle.

  ENDMETHOD.

ENDCLASS.

CLASS lsc_zma_i_zma01e_pbcp DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    DATA mt_post_keys TYPE STANDARD TABLE OF zi_zkc_main WITH DEFAULT KEY.
    DATA: lv_cid_fi TYPE abp_behv_cid,
          lv_pidfi  TYPE abp_behv_pid.
    DATA: lv_datemax     TYPE budat,
          lv_datemin     TYPE budat,
          lv_postingdate TYPE budat,
          lv_docdate     TYPE bldat.
    DATA:
      lv_companycode TYPE bukrs,
      lv_fisyear     TYPE gjahr,
      lv_fisperiod   TYPE fins_fiscalperiod,
      lv_pbtype      TYPE char1_run_type,
      lv_revsed      TYPE char1_run_type,
      lv_headertext  TYPE text100.
    DATA: lt_log TYPE TABLE OF ztb_pbcp_lsx_log.
    DATA lt_updatefi TYPE TABLE OF ztb_pbcp_lsx_doc.
    DATA ls_updatefi TYPE ztb_pbcp_lsx_doc.

    DATA lt_createfi  TYPE TABLE OF ztb_pbcp_lsx_doc..
    DATA ls_createfi TYPE ztb_pbcp_lsx_doc.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zma_i_zma01e_pbcp IMPLEMENTATION.

  METHOD finalize.
    DATA: lt_results      TYPE STANDARD TABLE OF  zma_i_zma01e_pbcp.
    DATA: lt_je_deep  TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post,
          lv_cid      TYPE abp_behv_cid,
          lv_result   TYPE string,

          lv_lineitem TYPE d_journalentrypostglitemp-glaccountlineitem,
          lt_curency  TYPE TABLE OF d_journalentrypostcurrencyamtp,
          ls_curr     TYPE d_journalentrypostcurrencyamtp.
    DATA: lty_cur TYPE TABLE OF d_journalentrypostcurrencyamtp.
    DATA: lty_proft TYPE TABLE OF d_journalentrypostcopap.
    TYPES: BEGIN OF lty_itemgl,
             glaccountlineitem TYPE d_journalentrypostglitemp-glaccountlineitem,
             glaccount         TYPE hkont,
             costcenter        TYPE kostl,
             profitcenter      TYPE prctr,
             orderid           TYPE aufnr,
             ttamount          LIKE lty_cur,
             ttprofit          LIKE lty_proft,
           END OF lty_itemgl.
    DATA: lt_item        TYPE TABLE OF  lty_itemgl,
          ls_item_debit  TYPE lty_itemgl,
          ls_item_credit TYPE lty_itemgl.

*    LOOP AT lhc_zma_i_zma01e_pbcp=>mt_post_keys INTO DATA(ls_key).
*
*    ENDLOOP.

    IF lhc_zma_i_zma01e_pbcp=>lv_input = abap_true.
      IF lhc_zma_i_zma01e_pbcp=>lv_error IS NOT INITIAL.
        APPEND VALUE #(
                     %msg = new_message_with_text( severity =
                     if_abap_behv_message=>severity-error
                     text = 'Nhập hệ số phân bổ từng dòng '  ) ) TO reported-zma_i_zma01e_pbcp.
      ELSE.
        DATA: lt_logtyle_cr TYPE TABLE FOR CREATE zr_tbtlpb_zma01e\\zrtbtlpbzma01e,
              lt_logtyle_up TYPE TABLE FOR UPDATE zr_tbtlpb_zma01e\\zrtbtlpbzma01e.
        DATA: ls_tylephanbo TYPE ztb_tlpb_zma01e.
        LOOP AT lhc_zma_i_zma01e_pbcp=>mt_post_keys INTO DATA(ls_key).
          ls_tylephanbo =  CORRESPONDING  #(  ls_key ).
          ls_tylephanbo-ztylephanbo = lhc_zma_i_zma01e_pbcp=>lv_tyle.
*lo_saver->update_tylephanbo( ls_tylephanbo ).
          APPEND VALUE #(
          companycode = ls_tylephanbo-companycode
          plant = ls_tylephanbo-plant
          glaccount = ls_tylephanbo-glaccount
          costcenter = ls_tylephanbo-costcenter
          manufacturingorder = ls_tylephanbo-manufacturingorder
          material = ls_tylephanbo-material
          pbtype = ls_tylephanbo-pb_type
          zstt = ls_tylephanbo-zstt
          ztylephanbo = ls_tylephanbo-ztylephanbo
           ) TO lt_logtyle_cr.
        ENDLOOP.

        MODIFY ENTITIES OF zr_tbtlpb_zma01e
                   ENTITY zrtbtlpbzma01e
                    CREATE FIELDS ( companycode plant glaccount costcenter manufacturingorder material pbtype zstt ztylephanbo )
                    AUTO FILL CID WITH
                    lt_logtyle_cr
                    REPORTED DATA(reported_pdf_cre)
                     FAILED DATA(failed_pdf_cre)
                     MAPPED DATA(mapped_pdf_cre).
      ENDIF.
    ELSE.

      READ TABLE lhc_zma_i_zma01e_pbcp=>mt_post_keys INTO DATA(ls_key1) INDEX 1.

      lv_companycode = ls_key1-companycode.
      lv_fisyear = ls_key1-fiscalyear.
      lv_fisperiod = ls_key1-fiscalperiod.
      lv_postingdate = ls_key1-postingdate.
      lv_docdate = ls_key1-documentdate.
      lv_headertext = ls_key1-accountingdocumentheadertext.
      lv_pbtype = ls_key1-pb_type.
      IF lhc_zma_i_zma01e_pbcp=>lv_reversed IS INITIAL.
*    "get data reversed===============================================
        SELECT SINGLE belnr, gjahr, companycode, belnr_r
          FROM ztb_pbcp_lsx_doc
          WHERE companycode = @lv_companycode
             AND fiscalyear = @lv_fisyear
            AND fiscalperiod = @lv_fisperiod
          INTO @DATA(lv_belnr).
        IF lv_belnr-belnr IS NOT INITIAL AND lv_belnr-belnr_r IS INITIAL .
          SELECT SINGLE accountingdocument
          FROM i_journalentryitem
          WHERE reversalreferencedocument = @lv_belnr-belnr AND companycode = @lv_companycode AND fiscalyear = @lv_fisyear  INTO @lv_belnr-belnr_r.

        ENDIF.
        IF lv_belnr-belnr_r IS NOT INITIAL OR lv_belnr-belnr IS INITIAL .

          "============ get data post FI Doc.==========================================
          DATA(lo_dt) = NEW zcl_readdata_pbcp( ).
          lo_dt->read_data( EXPORTING iv_para = ls_key1 IMPORTING lt_data = lt_results ).
*        DATA: lv_lineid TYPE int4.
          SELECT DISTINCT
          cost~costcenter,
          cost~profitcenter
           FROM @lt_results AS data
          INNER JOIN i_costcenter AS cost
          ON data~costcenter = cost~costcenter
          ORDER BY cost~costcenter
          INTO TABLE @DATA(lt_costcenter).
          SELECT DISTINCT
          cost~manufacturingorder,
          cost~profitcenter
           FROM @lt_results AS data
          INNER JOIN i_manufacturingorder AS cost
          ON data~manufacturingorder = cost~manufacturingorder
          ORDER BY cost~manufacturingorder
          INTO TABLE @DATA(lt_order).
DELETE lt_results WHERE lsx_amount = 0.
          LOOP AT lt_results ASSIGNING FIELD-SYMBOL(<lfs_data>).
            lv_lineitem += 1.

            IF <lfs_data>-lsx_amount > 0.

              ls_item_debit-glaccountlineitem = lv_lineitem.
              ls_item_debit-glaccount = <lfs_data>-pb_glaccount.
              ls_item_debit-orderid = <lfs_data>-manufacturingorder.
              READ TABLE lt_order WITH KEY manufacturingorder = <lfs_data>-manufacturingorder INTO DATA(ls_order) BINARY SEARCH.
              IF sy-subrc = 0.
                ls_item_debit-profitcenter = ls_order-profitcenter.
              ENDIF.

              ls_curr-journalentryitemamount = <lfs_data>-lsx_amount.
              ls_curr-currency = <lfs_data>-pb_cuky.
              APPEND ls_curr TO lt_curency.
              ls_item_debit-ttamount = lt_curency.
              CLEAR: lt_curency,  ls_order.
              lv_lineitem += 1.
              ls_item_credit-glaccountlineitem = lv_lineitem.
              ls_item_credit-glaccount = <lfs_data>-glaccount.
              ls_item_credit-costcenter =  <lfs_data>-costcenter.
              READ TABLE lt_costcenter WITH KEY costcenter = <lfs_data>-costcenter INTO DATA(ls_costcenter) BINARY SEARCH.
              IF sy-subrc = 0.
                ls_item_credit-profitcenter =  ls_costcenter-profitcenter.
              ENDIF.
              ls_curr-journalentryitemamount = <lfs_data>-lsx_amount  * -1.
              ls_curr-currency = <lfs_data>-pb_cuky.
              APPEND ls_curr TO lt_curency.
              ls_item_credit-ttamount = lt_curency.
              CLEAR: lt_curency, ls_order, ls_costcenter.


              APPEND ls_item_debit TO lt_item.
              APPEND ls_item_credit TO lt_item.
               CLear: ls_item_credit, ls_item_debit.
            ELSE.
              ls_item_debit-glaccountlineitem = lv_lineitem.
              ls_item_debit-glaccount = <lfs_data>-glaccount.
              ls_item_debit-costcenter =  <lfs_data>-costcenter.
              READ TABLE lt_costcenter WITH KEY costcenter = <lfs_data>-costcenter INTO ls_costcenter BINARY SEARCH.
              IF sy-subrc = 0.
                ls_item_debit-profitcenter =  ls_costcenter-profitcenter.
              ENDIF.
              ls_curr-journalentryitemamount = <lfs_data>-lsx_amount * -1.
              ls_curr-currency = <lfs_data>-pb_cuky.
              APPEND ls_curr TO lt_curency.
              ls_item_debit-ttamount = lt_curency.
              CLEAR: lt_curency, ls_order, ls_costcenter.
              lv_lineitem += 1.
              ls_item_credit-glaccountlineitem = lv_lineitem.
              ls_item_credit-glaccount = <lfs_data>-pb_glaccount.
              ls_item_credit-orderid = <lfs_data>-manufacturingorder.
              READ TABLE lt_order WITH KEY manufacturingorder = <lfs_data>-manufacturingorder INTO ls_order BINARY SEARCH.
              IF sy-subrc = 0.
                ls_item_credit-profitcenter = ls_order-profitcenter.
              ENDIF.

              ls_curr-journalentryitemamount = <lfs_data>-lsx_amount .
              ls_curr-currency = <lfs_data>-pb_cuky.
              APPEND ls_curr TO lt_curency.
              ls_item_credit-ttamount = lt_curency.
              CLEAR: lt_curency, ls_order, ls_costcenter.

              APPEND ls_item_debit TO lt_item.
              APPEND ls_item_credit TO lt_item.
              CLear: ls_item_credit, ls_item_debit.
            ENDIF.
          ENDLOOP.
          CLEAR lv_lineitem.

          lt_log = CORRESPONDING #( lt_results ).
          "============ get data post FI Doc.==========================================
          TRY.
              lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
            CATCH cx_uuid_error.
              ASSERT 1 = 0.
          ENDTRY.

          APPEND INITIAL LINE TO lt_je_deep ASSIGNING FIELD-SYMBOL(<je_deep>).

          <je_deep>-%cid = lv_cid.
          <je_deep>-%param = VALUE #(
          companycode = lv_companycode
          documentreferenceid = 'BKPFF'
          createdbyuser = sy-uname
          businesstransactiontype = 'RFBU'
          accountingdocumenttype = 'PB'
          documentdate = lv_docdate
          postingdate = lv_postingdate
          accountingdocumentheadertext = lv_headertext


          _glitems = VALUE #( FOR ls_item IN lt_item
          (
           glaccountlineitem = ls_item-glaccountlineitem glaccount = ls_item-glaccount costcenter = ls_item-costcenter orderid = ls_item-orderid profitcenter = ls_item-profitcenter
          _currencyamount = VALUE #( FOR ls_currr IN ls_item-ttamount ( journalentryitemamount = ls_currr-journalentryitemamount currency = ls_currr-currency ) )
*     _profitabilitysupplement = VALUE #( FOR ls_profit in ls_item-ttprofit ( ProfitCenter = ls_profit-ProfitCenter ) )
       )
     )

      ).
          " 🟢 Gọi sang BO khác bằng EML
          MODIFY ENTITIES OF i_journalentrytp
            ENTITY journalentry
            EXECUTE post
            FROM lt_je_deep
            FAILED DATA(ls_failed)
            REPORTED DATA(ls_reported)
            MAPPED DATA(ls_mapped).
          IF ls_failed IS NOT INITIAL.

            LOOP AT ls_reported-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
              IF  lv_result IS INITIAL.
                lv_result =  <ls_reported_deep>-%msg->if_message~get_text( ).
              ELSE.
                lv_result = |{ lv_result }, { <ls_reported_deep>-%msg->if_message~get_text( ) }|.
              ENDIF.
                       APPEND VALUE #(
           %msg = new_message_with_text( severity =
           if_abap_behv_message=>severity-error
           text = <ls_reported_deep>-%msg->if_message~get_text( ) ) ) TO reported-zma_i_zma01e_pbcp.

            ENDLOOP.
            APPEND VALUE #(
                        %msg = new_message_with_text( severity =
                        if_abap_behv_message=>severity-error
                        text = lv_result ) ) TO reported-zma_i_zma01e_pbcp.

          ELSE.

            LOOP AT ls_reported-journalentry ASSIGNING <ls_reported_deep>.
              DATA(ls_msg) = |{ <ls_reported_deep>-%msg->if_message~get_text( ) }|.
              DATA(lv_pid) = <ls_reported_deep>-%pid.

            ENDLOOP.
            LOOP AT ls_mapped-journalentry ASSIGNING FIELD-SYMBOL(<ls_mapped_deep>).
              lv_cid_fi   =  <ls_mapped_deep>-%cid.
              lv_pidfi = <ls_mapped_deep>-%pid.
            ENDLOOP.

          ENDIF.
        ELSE.
          APPEND VALUE #(
             %msg = new_message_with_text( severity =
             if_abap_behv_message=>severity-error
             text = 'Đã tồn tại chứng từ FI doc' && ' ' && lv_belnr-belnr ) ) TO reported-zma_i_zma01e_pbcp.

        ENDIF.
      ELSE.
        lv_revsed = abap_true.
        "revesed accounting document====================================
        DATA: lt_revesed TYPE TABLE FOR ACTION IMPORT i_journalentrytp~reverse.

        SELECT SINGLE belnr, gjahr, companycode, belnr_r
          FROM ztb_pbcp_lsx_doc
          WHERE companycode = @lv_companycode
             AND fiscalyear = @lv_fisyear
            AND fiscalperiod = @lv_fisperiod
            AND pb_type = @lv_pbtype
          INTO @lv_belnr.
        IF lv_belnr-belnr_r IS INITIAL AND lv_belnr-belnr IS NOT INITIAL.
          SELECT SINGLE
          reversedocument
          FROM i_journalentry
          WHERE accountingdocument = @lv_belnr-belnr
          AND fiscalyear = @lv_belnr-gjahr
          AND companycode = @lv_belnr-companycode
          INTO @lv_belnr-belnr_r.
        ENDIF.

        IF lv_belnr-belnr IS NOT INITIAL.
          IF lv_belnr-belnr_r IS INITIAL.
            APPEND INITIAL LINE TO lt_revesed ASSIGNING FIELD-SYMBOL(<je_revesed>).

            <je_revesed>-accountingdocument = lv_belnr-belnr.
            <je_revesed>-companycode =  lv_belnr-companycode.
            <je_revesed>-fiscalyear =  lv_belnr-gjahr.
            <je_revesed>-%param =  VALUE #(
              reversalreason = '01'
              postingdate = lv_postingdate
              createdbyuser = sy-uname
          ).
            MODIFY ENTITIES OF i_journalentrytp
              ENTITY journalentry
              EXECUTE reverse
              FROM lt_revesed
              FAILED DATA(ls_failed_r)
              REPORTED DATA(ls_reported_r)
              MAPPED DATA(ls_mapped_r).


            IF ls_failed_r IS NOT INITIAL.

              LOOP AT ls_reported_r-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_r>).
                IF  lv_result IS INITIAL.
                  lv_result =  <ls_reported_deep>-%msg->if_message~get_text( ).
                ELSE.
                  lv_result = |{ lv_result }, { <ls_reported_deep>-%msg->if_message~get_text( ) }|.
                ENDIF.
                             APPEND VALUE #(
           %msg = new_message_with_text( severity =
           if_abap_behv_message=>severity-error
           text = <ls_reported_r>-%msg->if_message~get_text( ) ) ) TO reported-zma_i_zma01e_pbcp.

              ENDLOOP.
              APPEND VALUE #(
                          %msg = new_message_with_text( severity =
                          if_abap_behv_message=>severity-error
                          text = lv_result ) ) TO reported-zma_i_zma01e_pbcp.

            ELSE.

              LOOP AT ls_reported_r-journalentry ASSIGNING <ls_reported_r>.
                DATA(ls_msg_r) = |{ <ls_reported_r>-%msg->if_message~get_text( ) }|.
                DATA(lv_pid_r) = <ls_reported_r>-%pid.
                lv_cid_fi   =  <ls_reported_r>-%cid.
                lv_pidfi = <ls_reported_r>-%pid.
              ENDLOOP.

              "Error handling goes here
              "Convert the %pid to the drawn db key
              LOOP AT ls_mapped_r-journalentry ASSIGNING FIELD-SYMBOL(<ls_mapped_r>).
                lv_cid_fi   =  <ls_mapped_r>-%cid.
                lv_pidfi = <ls_mapped_r>-%pid.
                EXIT.
              ENDLOOP.

              DATA(lv_accountingdocument) =  <ls_mapped_r>-accountingdocument.
              DATA(lv_fiscal) =  <ls_mapped_r>-fiscalyear.
              DATA(lv_companycode1) =  <ls_mapped_r>-companycode.

            ENDIF.
          ELSE.
            APPEND VALUE #(
                    %msg = new_message_with_text( severity =
                    if_abap_behv_message=>severity-error
                    text = 'Đã tồn tại chứng từ revesed FI doc' && ' ' && lv_belnr-belnr ) ) TO reported-zma_i_zma01e_pbcp.
          ENDIF.
        ENDIF.

      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD check_before_save.
    DATA(lv_test) = 1.
**=================================================================
*    DATA: lt_update_kc TYPE TABLE OF zma_i_zma01e_pbcp,
*          ls_updatekkc TYPE  zma_i_zma01e_pbcp.
**============================================================
*    IF lv_pidfi IS NOT INITIAL.
*      CONVERT KEY OF i_journalentrytp FROM lv_pidfi TO DATA(lv_key).
*      LOOP AT lhc_zma_i_zma01e_pbcp=>mt_post_keys INTO DATA(ls_key).
*        ls_updatekkc-JournalEntry = lv_key-accountingdocument.
*        ls_updatekkc-PB_Type   = ls_key-PB_Type.
*        ls_updatekkc-companyCode       = ls_key-companyCode.
*         ls_updatekkc-zstt      = ls_key-zstt.
*        ls_updatekkc-fiscalyear          = ls_key-fiscalyear.
*        ls_updatekkc-FiscalPeriod             = ls_key-FiscalPeriod.
*        ls_updatekkc-accountingdocumenttype      = ls_key-accountingdocumenttype.
*        ls_updatekkc-documentdate          = ls_key-documentdate.
*        ls_updatekkc-postingdate      = ls_key-postingdate.
*        ls_updatekkc-accountingdocumentheadertext    = ls_key-accountingdocumentheadertext.
**        ls_updatekkc-isreversed    = lv_revsed.
*        APPEND ls_updatekkc TO lt_update_kc.
*      ENDLOOP.
*      " return result
*      SELECT SINGLE bukrs, fiscalyear , period ,rulty
*      FROM ztb_fi_kc
*      WHERE bukrs = @lv_companycode
*         AND fiscalyear = @lv_fisyear
*        AND period = @lv_fisperiod
*        AND rulty = @lv_rulty
*      INTO @DATA(lv_checktb).
*      IF lv_checktb IS NOT INITIAL.
*        IF lv_revsed IS INITIAL.
*          lt_updatefi = VALUE #(
*        ( bukrs = lv_companycode fiscalyear = lv_fisyear period = lv_fisperiod rulty = lv_rulty accountingdocumenttype = 'KC' belnr = lv_key-accountingdocument gjahr = lv_key-fiscalyear belnrr = '' lastchangedat = sy-datlo lastchangedby = sy-uname )
*        ).
*        ELSE.
*          lt_updatefi = VALUE #(
*  ( bukrs = lv_companycode fiscalyear = lv_fisyear period = lv_fisperiod rulty = lv_rulty accountingdocumenttype = 'KC' belnrr = lv_key-accountingdocument   lastchangedat = sy-datlo lastchangedby = sy-uname )
*  ).
*        ENDIF.
*      ELSE.
*        lt_createfi = VALUE #(
*        ( bukrs = lv_companycode fiscalyear = lv_fisyear period = lv_fisperiod rulty = lv_rulty accountingdocumenttype = 'KC' belnr = lv_key-accountingdocument gjahr = lv_key-fiscalyear  createdat = sy-datlo createdby = sy-uname )
*        ).
*      ENDIF.
*    ENDIF.
  ENDMETHOD.

  METHOD save.

*=================================================================
    DATA: lt_update_kc TYPE TABLE OF zma_i_zma01e_pbcp,
          ls_updatekkc TYPE  zma_i_zma01e_pbcp.
*============================================================
    IF lv_pidfi IS NOT INITIAL.
      CONVERT KEY OF i_journalentrytp FROM lv_pidfi TO DATA(lv_key).
      LOOP AT lhc_zma_i_zma01e_pbcp=>mt_post_keys INTO DATA(ls_key).
        ls_updatekkc-journalentry = lv_key-accountingdocument.
        ls_updatekkc-pb_type   = ls_key-pb_type.
        ls_updatekkc-companycode       = ls_key-companycode.
        ls_updatekkc-zstt      = ls_key-zstt.
        ls_updatekkc-fiscalyear          = ls_key-fiscalyear.
        ls_updatekkc-fiscalperiod             = ls_key-fiscalperiod.
        ls_updatekkc-accountingdocumenttype      = ls_key-accountingdocumenttype.
        ls_updatekkc-documentdate          = ls_key-documentdate.
        ls_updatekkc-postingdate      = ls_key-postingdate.
        ls_updatekkc-accountingdocumentheadertext    = ls_key-accountingdocumentheadertext.
*        ls_updatekkc-isreversed    = lv_revsed.
        APPEND ls_updatekkc TO lt_update_kc.
      ENDLOOP.
      " return result
      SELECT SINGLE companycode, fiscalyear , fiscalperiod ,pb_type
      FROM ztb_pbcp_lsx_doc
      WHERE companycode = @lv_companycode
         AND fiscalyear = @lv_fisyear
        AND fiscalperiod = @lv_fisperiod
        AND pb_type = @lv_pbtype
      INTO @DATA(lv_checktb).
      IF lv_checktb IS NOT INITIAL.
        IF lv_revsed IS INITIAL.
          lt_updatefi = VALUE #(
        ( companycode = lv_companycode fiscalyear = lv_fisyear fiscalperiod = lv_fisperiod pb_type = ls_key-pb_type   belnr = lv_key-accountingdocument gjahr = lv_key-fiscalyear belnr_r = '' last_changed_at = sy-datlo last_changed_by = sy-uname )
        ).
        ELSE.
          lt_updatefi = VALUE #(
  ( companycode = lv_companycode fiscalyear = lv_fisyear fiscalperiod = lv_fisperiod pb_type = ls_key-pb_type  belnr_r = lv_key-accountingdocument   last_changed_at = sy-datlo last_changed_by = sy-uname )
  ).
        ENDIF.
      ELSE.
        lt_createfi = VALUE #(
        ( companycode = lv_companycode fiscalyear = lv_fisyear fiscalperiod = lv_fisperiod pb_type = ls_key-pb_type  belnr = lv_key-accountingdocument gjahr = lv_key-fiscalyear  created_at = sy-datlo created_by = sy-uname )
        ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD cleanup.
    DATA(lv_test) = 1.
    DATA: lv_logid TYPE uuid.
    TRY.
        lv_logid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).
      CATCH cx_uuid_error.
        ASSERT 1 = 0.
    ENDTRY.
    DATA lv_now TYPE timestampl.
    GET TIME STAMP FIELD lv_now.
    IF lt_createfi IS NOT INITIAL.
      DATA: lt_kc TYPE TABLE OF ztb_pbcp_lsx_doc.
      lt_kc = CORRESPONDING #( lt_createfi ).

      LOOP AT  lt_kc ASSIGNING FIELD-SYMBOL(<lfs_createfi>).
        <lfs_createfi>-companycode = <lfs_createfi>-companycode.

        <lfs_createfi>-created_by        = sy-uname.
        <lfs_createfi>-created_at       = lv_now.
      ENDLOOP.
      MODIFY ztb_pbcp_lsx_doc FROM TABLE @lt_kc.
      IF sy-subrc = 0.

      ENDIF.
      LOOP AT lt_log ASSIGNING FIELD-SYMBOL(<lfs_log>).
        <lfs_log>-uuid = lv_logid.
        <lfs_log>-created_by        = sy-uname.
        <lfs_log>-created_at       = lv_now.
      ENDLOOP.
      MODIFY ztb_pbcp_lsx_log FROM TABLE @lt_log.
      IF sy-subrc = 0.

      ENDIF.

    ELSEIF lt_updatefi IS NOT INITIAL.
      LOOP AT lt_updatefi INTO DATA(ls_upfi).
        IF lv_revsed IS INITIAL.
          UPDATE  ztb_pbcp_lsx_doc
          SET belnr  = @ls_upfi-belnr,
            gjahr  = @ls_upfi-gjahr,
            belnr_r  = @ls_upfi-belnr_r,
            last_changed_by     = @sy-uname,
            local_last_changed_by      = @sy-uname
          WHERE companycode = @lv_companycode
          AND fiscalyear = @lv_fisyear
          AND fiscalperiod = @lv_fisperiod
          AND pb_type = @lv_pbtype.
        ELSE.
          UPDATE  ztb_pbcp_lsx_doc
          SET belnr_r  = @ls_upfi-belnr_r,
            last_changed_by     = @sy-uname,
            last_changed_at             = @lv_now,
            local_last_changed_by      = @sy-uname,
            local_last_changed_at = @lv_now
          WHERE companycode = @lv_companycode
          AND fiscalyear = @lv_fisyear
          AND fiscalperiod = @lv_fisperiod
          AND  pb_type = @lv_pbtype.
        ENDIF.
      ENDLOOP.



      LOOP AT lt_log ASSIGNING <lfs_log>.
        READ TABLE lt_updatefi INTO DATA(ls_filog) INDEX 1.
        <lfs_log>-uuid = lv_logid.
        <lfs_log>-created_by        = sy-uname.
        <lfs_log>-created_at       = lv_now.
        <lfs_log>-belnr = ls_filog-belnr.
        <lfs_log>-belnr_r = ls_filog-belnr_r.
      ENDLOOP.


      MODIFY ztb_pbcp_lsx_log FROM TABLE @lt_log.
      IF sy-subrc = 0.

      ENDIF.

    ENDIF.

  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
