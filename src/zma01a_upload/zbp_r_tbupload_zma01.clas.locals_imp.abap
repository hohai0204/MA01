CLASS lhc__file DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS:
      BEGIN OF c_status,
        success   TYPE c VALUE 'S',
        error     TYPE c VALUE 'E',
        warning   TYPE c VALUE 'W',
        inprocess TYPE c VALUE 'I',
      END OF c_status.

    TYPES: BEGIN OF gty_excel,
             zcompany    TYPE string,
             zplant      TYPE string,
             zcostcenter TYPE char72,
             zcostname   TYPE string,
           END OF gty_excel,

           BEGIN OF gty_excel2,
             zgroup TYPE string,
             zmatnr TYPE string,
             zhspb  TYPE string,
           END OF gty_excel2,
           BEGIN OF gty_excel1,
             zplant      TYPE string,
             zgroup_name TYPE string,
             zmatnr      TYPE string,
             ztype       TYPE string,
             zsdate      TYPE string,
             zedate      TYPE string,
           END OF gty_excel1,
           BEGIN OF gty_excel3,
             glaccount          TYPE string,
             costcenter         TYPE string,
             manufacturingorder TYPE string,
             zpb_type           TYPE string,
             ztylephanbo        TYPE string,
           END OF gty_excel3,
           BEGIN OF gty_amountpb,
             company_code TYPE bukrs,
             plant        TYPE werks_d,
             gl_account_alloc   TYPE saknr,
             cost_center  TYPE kostl,
             manufacturing_order TYPE aufnr,
             material     TYPE matnr,
             amt_lsx      TYPE zde_amount23,
             alloc_amt_from_cc TYPE zde_amount23,
           END OF gty_amountpb,


           BEGIN OF gty_excelpb,
             stt                    TYPE string, " STT
             company_code           TYPE string, " Company Code
             plant                  TYPE string, " Plant
             gl_account_alloc       TYPE string, " Tài khoản phân bổ
             cost_center            TYPE string, " Cost center
             cost_center_name       TYPE string, " Tên cost center
             manufacturing_order    TYPE string, " Lệnh sản xuất
             product                TYPE string, " Mã TP/BTP theo LSX
             product_group_name     TYPE string, " STTTên nhóm sản phẩm
             cost_center_mo         TYPE string, " Cost center LSX
             cost_center_mo_name    TYPE string, " Tên cost center LSX
             pb_type                TYPE string, " Phương thức phân bổ
             gl_account_recv        TYPE string, " Tài khoản nhận phân bổ
             alloc_amt_from_cc      TYPE string, " Số tiền phân bổ từ cost center
             pb_cuky                TYPE string, " pb_cuky
             gr_qty                 TYPE string, " Số lượng nhập kho
             pb_uom                 TYPE string, " pb_uom
             gr_qty_converted       TYPE string, " Số lượng nhập kho (ĐVT quy đổi)
             pb_bun                 TYPE string, " pb_bun
             total_gr_qty           TYPE string, " Tổng số lượng nhập kho
             pb_bun_2               TYPE string, " pb_bun (Trùng tên nên đánh số 2)
             hspb                   TYPE string, " Hệ số phân bổ
             amt_lsx                TYPE string, " Số tiền nhận phân bổ về LSX
             pb_cuky_2              TYPE string, " pb_cuky (Trùng tên nên đánh số 2)
             journal_entry          TYPE string, " Journal Entry
             reversed_journal_entry TYPE string, " Reversed Journal Entry
             status                 TYPE string, " Status
             fiscal_year            TYPE string, " Fiscal Year
             fiscal_period          TYPE string, " Fiscal Period
           END OF gty_excelpb,
           tt_row    TYPE STANDARD TABLE OF gty_excel,
           tt_row_gr TYPE STANDARD TABLE OF gty_excel1,
           tt_row_hs TYPE STANDARD TABLE OF gty_excel2,
           tt_row_tl TYPE STANDARD TABLE OF gty_excel3,
           tt_row_pb TYPE STANDARD TABLE OF gty_excelpb.


    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zrtbuploadzma01 RESULT result.

    METHODS getdatafile FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zrtbuploadzma01~getdatafile.

    METHODS setinitialstatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zrtbuploadzma01~setinitialstatus.

    METHODS setdata FOR DETERMINE ON SAVE
      IMPORTING keys FOR zrtbuploadzma01~setdata.

    DATA lt_insert TYPE TABLE FOR CREATE zr_tbprd_variant\\zrtbprdvariant.
    DATA lt_update TYPE TABLE FOR UPDATE zr_tbprd_variant\\zrtbprdvariant.
    DATA lt_create_preview TYPE TABLE FOR CREATE zr_tbprd_variant\\zrtbprdvariant.
    DATA lt_create_gr TYPE TABLE FOR CREATE zr_tbgrp_variant\\zrtbgrpvariant.
    DATA lt_create_hs TYPE TABLE FOR CREATE zr_tbhspb\\zrtbhspb.
    DATA lt_create_tl TYPE TABLE FOR CREATE zr_tbtlpb_zma01e\\zrtbtlpbzma01e.
    DATA lt_createpb TYPE TABLE FOR CREATE zr_tbma_pbcp_upl\\zrtbmapbcpupl.
    data: ls_delete type ztb_ma_pbcp_upl.
ENDCLASS.

CLASS lhc__file IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD getdatafile.
    DATA:
          lv_sub_crate       TYPE posnr_vl.

    READ ENTITIES OF zr_tbupload_zma01 IN LOCAL MODE
    ENTITY zrtbuploadzma01
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_header).

    CLEAR: lt_insert, lt_update, lt_create_preview.

    " Get attachment value from the instance
    IF lt_header IS INITIAL.
      RETURN.
    ELSE.
      FINAL(lv_attachment) = lt_header[ 1 ]-attachment.
    ENDIF.

    IF lv_attachment IS INITIAL.

    ENDIF.

*    FINAL(lo_xlsx) = xco_cp_xlsx=>document->for_file_content( iv_file_content = lv_attachment )->read_access( ).
*    FINAL(lo_worksheet) = lo_xlsx->get_workbook( )->worksheet->at_position( 1 ). "First worksheet
*
*    FINAL(lo_selection_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to( )->get_pattern( ).
*
*    DATA:lv_material TYPE matnr.
*    DATA:lv_amountvnd TYPE zde_amount23.
*    LOOP AT lt_header ASSIGNING FIELD-SYMBOL(<f_file>).
*
*      IF <f_file>-typeuload = 'C'. "Cost Center
*        FINAL(lo_execute) = lo_worksheet->select( lo_selection_pattern
*          )->row_stream(
*          )->operation->write_to( REF #( lt_rows ) )->if_xco_xlsx_ra_operation~execute( ).
*
*        DELETE lt_rows INDEX 1.
*        SORT lt_rows BY zcompany zplant zcostcenter.
*        DELETE ADJACENT DUPLICATES FROM lt_rows COMPARING ALL FIELDS.
*        IF lt_rows IS INITIAL.
*          RETURN.
*        ENDIF.
*
*        LOOP AT lt_rows INTO FINAL(ls_row).
*
*          FINAL(lv_tabix) = sy-tabix.
*
*          lv_sub_crate += 1.
**        APPEND VALUE #( %is_draft = <f_file>-%is_draft
**                        zcompany = ls_row-ZCompany
**                        zplant = ls_row-ZPlant
**                        Zcostcenter = ls_row-ZCostCenter
**                        %target   = VALUE #( ( %cid                   = lv_tabix
**                                               %is_draft              = <f_file>-%is_draft
**                                              ZCOSTNAME = ls_row-ZCostName
**                                               createdby              = <f_file>-createdby
**                                               createdat              = <f_file>-createdat
**                                               locallastchangedby     = <f_file>-locallastchangedby
**                                               locallastchangedat     = <f_file>-locallastchangedat
**                                               lastchangedat          = <f_file>-lastchangedat ) ) )
**               TO lt_create_preview.
*
*        ENDLOOP.
*
*        IF lt_create_preview IS NOT INITIAL.
*          " Step 3: Update new data
*          MODIFY ENTITIES OF zr_tbprd_variant
*                 ENTITY zrtbprdvariant
*                 CREATE  FROM lt_create_preview
*                 FAILED DATA(lt_preview_fail)
*                 REPORTED DATA(lt_preview_reported).
*        ENDIF.
*      ENDIF.
*    ENDLOOP.

  ENDMETHOD.

  METHOD setinitialstatus.
    READ ENTITIES OF zr_tbupload_zma01 IN LOCAL MODE
    ENTITY zrtbuploadzma01
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_header).

    MODIFY ENTITIES OF zr_tbupload_zma01 IN LOCAL MODE
    ENTITY zrtbuploadzma01
    UPDATE FIELDS ( status )
    WITH VALUE #( FOR ls_header IN lt_header (
                    %tky = ls_header-%tky
                    status = c_status-inprocess
                    ) )
    FAILED DATA(lt_failed)
    REPORTED DATA(lt_reported).
  ENDMETHOD.

  METHOD setdata.
    DATA: lv_error TYPE zde_char1.
    DATA: lt_rows    TYPE tt_row,
          lt_rows_gr TYPE tt_row_gr,
          lt_rows_hs TYPE tt_row_hs,
          lt_rows_tl TYPE tt_row_tl,
          lt_rows_pb TYPE tt_row_pb.

    READ ENTITIES OF zr_tbupload_zma01 IN LOCAL MODE
       ENTITY zrtbuploadzma01
       ALL FIELDS WITH CORRESPONDING #( keys )
       RESULT DATA(lt_header).

    CLEAR: lt_insert, lt_update, lt_create_preview.

    " Get attachment value from the instance
    IF lt_header IS INITIAL.
      RETURN.
    ELSE.
      FINAL(lv_attachment) = lt_header[ 1 ]-attachment.
    ENDIF.

    IF lv_attachment IS INITIAL.

    ENDIF.

    FINAL(lo_xlsx) = xco_cp_xlsx=>document->for_file_content( iv_file_content = lv_attachment )->read_access( ).
    FINAL(lo_worksheet) = lo_xlsx->get_workbook( )->worksheet->at_position( 1 ). "First worksheet

    FINAL(lo_selection_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to( )->get_pattern( ).

    DATA:lv_material  TYPE matnr,
         lv_sub_crate TYPE posnr_vl.
    DATA:lv_amountvnd TYPE zde_amount23.
    LOOP AT lt_header ASSIGNING FIELD-SYMBOL(<f_file>).

      IF <f_file>-typeuload = 'C'. "Cost Center
        FINAL(lo_execute) = lo_worksheet->select( lo_selection_pattern
          )->row_stream(
          )->operation->write_to( REF #( lt_rows ) )->if_xco_xlsx_ra_operation~execute( ).

        DELETE lt_rows INDEX 1.
        DELETE lt_rows INDEX 1.
        SORT lt_rows BY zcompany zplant zcostcenter.
        DELETE ADJACENT DUPLICATES FROM lt_rows COMPARING ALL FIELDS.
        IF lt_rows IS INITIAL.
          RETURN.
        ENDIF.

*        SELECT cc~costcenter, cc~companycode
*        FROM @lt_rows AS data
*        INNER JOIN i_costcenter AS cc
*        ON data~zcostcenter = cc~costcenter
*        ORDER BY cc~costcenter
*        INTO TABLE @DATA(lt_costcenter).
        SELECT FROM @lt_rows AS data
        INNER JOIN i_costcenter WITH PRIVILEGED ACCESS AS cost
        ON data~zcostcenter = cost~costcenter
  FIELDS
    cost~costcenter,
    cost~companycode
  WHERE cost~costcenter = data~zcostcenter
  ORDER BY cost~costcenter
  INTO TABLE @DATA(lt_costcenter).

        LOOP AT lt_rows INTO FINAL(ls_row).
          READ TABLE lt_costcenter WITH KEY costcenter = ls_row-zcostcenter  INTO DATA(ls_costcenter) BINARY SEARCH.
          IF sy-subrc = 0.
            IF ls_row-zcompany = ls_costcenter-companycode.
              FINAL(lv_tabix) = sy-tabix.
              lv_sub_crate += 1.
              APPEND VALUE #( %is_draft = <f_file>-%is_draft
                              zcompany = ls_row-zcompany
                              zplant = ls_row-zplant
                              zcostcenter = ls_row-zcostcenter

                                                    zcostname = ls_row-zcostname
                                                     createdby              = <f_file>-createdby
                                                     createdat              = <f_file>-createdat
                                                     lastchangedby    = <f_file>-locallastchangedby
                                                     locallastchangedat     = <f_file>-locallastchangedat
                                                     lastchangedat          = <f_file>-lastchangedat )
                     TO lt_create_preview.
            ELSE.
              lv_error  = abap_true.
*APPEND VALUE #( %tky = ls_keys-%tky ) TO reported-zrtbuploadzma01.
              APPEND VALUE #( %tky = <f_file>-%tky
                              %msg = new_message( id = 'ZMC_MA'
                                                 number = '002'
                                                 v1 = ls_row-zcostcenter
                                                 v2 = ls_row-zcompany
                                                 severity = if_abap_behv_message=>severity-error ) ) TO reported-zrtbuploadzma01.


            ENDIF.
          ELSE.
            lv_error  = abap_true.
            APPEND VALUE #( %tky = <f_file>-%tky
                            %msg = new_message( id = 'ZMC_MA'
                                               number = '001'
                                               v1 = ls_row-zcostcenter
                                               v2 = ls_row-zcompany
                                               severity = if_abap_behv_message=>severity-error ) ) TO reported-zrtbuploadzma01.


          ENDIF.
        ENDLOOP.
        IF  lv_error  <> abap_true.
          IF lt_create_preview IS NOT INITIAL.
            " Step 3: Update new data
            MODIFY ENTITIES OF zr_tbprd_variant
                   ENTITY zrtbprdvariant
                          CREATE FIELDS ( zcompany zplant zcostcenter   )
                  AUTO FILL CID WITH
                   lt_create_preview
                   FAILED DATA(lt_preview_fail)
                   REPORTED DATA(lt_preview_reported).
          ENDIF.

        ENDIF.
        CLEAR: lt_create_preview, lv_error.
      ELSEIF <f_file>-typeuload = 'H'. "Hệ số phân bổ
        FINAL(lo_execute1) = lo_worksheet->select( lo_selection_pattern
              )->row_stream(
              )->operation->write_to( REF #( lt_rows_hs ) )->if_xco_xlsx_ra_operation~execute( ).

        DELETE lt_rows_hs INDEX 1.
        SORT lt_rows_hs BY zgroup zmatnr .
        DELETE ADJACENT DUPLICATES FROM lt_rows COMPARING ALL FIELDS.
        IF lt_rows IS INITIAL.
          RETURN.
        ENDIF.

        LOOP AT lt_rows INTO FINAL(ls_row1).
          lv_sub_crate += 1.
          APPEND VALUE #( %is_draft = <f_file>-%is_draft
                          zplant = ls_row-zcompany
                          zgroup = ls_row-zplant
                          zmatnr = ls_row-zcostcenter

                                                 createdby              = <f_file>-createdby
                                                 createdat              = <f_file>-createdat
                                                 lastchangedby    = <f_file>-locallastchangedby
                                                 locallastchangedat     = <f_file>-locallastchangedat
                                                 lastchangedat          = <f_file>-lastchangedat )
                 TO lt_create_hs.

        ENDLOOP.

        IF lt_create_hs IS NOT INITIAL.
          " Step 3: Update new data
          MODIFY ENTITIES OF zr_tbhspb
                 ENTITY zrtbhspb
                        CREATE FIELDS ( zplant zgroup zmatnr zhspb )
                AUTO FILL CID WITH
                 lt_create_hs
                 FAILED DATA(lt_preview_fail1)
                 REPORTED DATA(lt_preview_reported1).
        ENDIF.

      ELSEIF <f_file>-typeuload = 'P'. "Product Group
        FINAL(lo_execute2) = lo_worksheet->select( lo_selection_pattern
              )->row_stream(
              )->operation->write_to( REF #( lt_rows_gr ) )->if_xco_xlsx_ra_operation~execute( ).

        DELETE lt_rows_gr INDEX 1.
*        SORT lt_rows_gr  BY zplant  zmatnr.
        DELETE ADJACENT DUPLICATES FROM lt_rows_gr COMPARING ALL FIELDS.
        DELETE lt_rows_gr WHERE zplant IS INITIAL.
        IF lt_rows_gr IS INITIAL.
          RETURN.
        ENDIF.
        DATA: lv_next_number TYPE string.
        SELECT MAX( zalpha ) AS zalpha, MAX( znum ) AS znum
      FROM ztb_grp_variant
      wHERE zplant is not inITIAL
      INTO @DATA(ls_maxnum).
        DATA(lv_alphabet) = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
        DATA:lv_input    TYPE zde_char1.
        DATA:lv_output TYPE zde_char1.
        lv_input = ls_maxnum-zalpha.
        LOOP AT lt_rows_gr INTO FINAL(ls_row2).
          IF ls_maxnum-znum = '99999999999'.
            " Tìm vị trí hiện tại (vị trí bắt đầu từ 0)
            DATA(lv_index) = find( val = lv_alphabet sub = lv_input ).

            IF lv_index >= 0.
              DATA(lv_next_index) = lv_index + 1.

              IF lv_next_index < 26.
                " Lấy 1 ký tự tại vị trí tiếp theo
                lv_output = lv_alphabet+lv_next_index(1).
              ELSE.
                " Xử lý khi input là 'Z' - quay lại 'A' hoặc báo lỗi tùy logic
                lv_output = 'A'.
              ENDIF.
            ENDIF.

            ls_maxnum-znum = '00000000001'.
            lv_next_number = |{ lv_output }{ ls_maxnum-znum ALPHA = OUT }|.
          ELSE.
            lv_output = ls_maxnum-zalpha.
            IF lv_output IS INITIAL.
              lv_output = 'A'.
            ENDIF.
            ls_maxnum-znum = ls_maxnum-znum + 1.
            lv_next_number = |{ lv_output }{ ls_maxnum-znum ALPHA = OUT }|.

          ENDIF.

          lv_sub_crate += 1.
          lv_material = |000000000{ ls_row2-zmatnr }|.
          APPEND VALUE #( %is_draft = <f_file>-%is_draft
                          zplant = ls_row2-zplant
                          zgroup = lv_next_number
                          zgroupname = ls_row2-zgroup_name
                          zmatnr = lv_material
                           ztype = ls_row2-ztype
                          zedate = ls_row2-zedate
                          zsdate = ls_row2-zsdate
                          zalpha = lv_output
                          znum = ls_maxnum-znum
                                                 createdby              = <f_file>-createdby
                                                 createdat              = <f_file>-createdat
                                                 lastchangedby    = <f_file>-locallastchangedby
                                                 locallastchangedat     = <f_file>-locallastchangedat
                                                 lastchangedat          = <f_file>-lastchangedat )
                 TO lt_create_gr.

        ENDLOOP.

        IF lt_create_gr IS NOT INITIAL.
          " Step 3: Update new data
          MODIFY ENTITIES OF zr_tbgrp_variant
                 ENTITY zrtbgrpvariant
                        CREATE FIELDS ( zgroup zalpha znum zplant zgroupname zmatnr zmatnrname zedate zsdate ztype  )
                AUTO FILL CID WITH
                 lt_create_gr
                 FAILED DATA(lt_preview_fail2)
                 REPORTED DATA(lt_preview_reported2).
        ENDIF.

      ELSEIF <f_file>-typeuload = 'I'. "input tỷ lệ
        FINAL(lo_execute3) = lo_worksheet->select( lo_selection_pattern
              )->row_stream(
              )->operation->write_to( REF #( lt_rows_tl ) )->if_xco_xlsx_ra_operation~execute( ).

        DELETE lt_rows_tl INDEX 1.
        SORT lt_rows_tl  BY glaccount costcenter manufacturingorder .
        DELETE ADJACENT DUPLICATES FROM lt_rows_tl COMPARING ALL FIELDS.
        IF lt_rows_tl IS INITIAL.
          RETURN.
        ENDIF.
        DATA: lv_tyle  TYPE string.

        LOOP AT lt_rows_tl INTO FINAL(ls_row3).
          lv_sub_crate += 1.
          lv_tyle = CONV #( ls_row3-ztylephanbo ).
          CONDENSE lv_tyle NO-GAPS. " Xóa khoảng trắng thừa
          " Sau đó mới ép kiểu
          DATA(lv_result) = CONV decfloat34( lv_tyle ).

          APPEND VALUE #( %is_draft = <f_file>-%is_draft
                          glaccount = ls_row3-glaccount
                          costcenter = ls_row3-costcenter
                          manufacturingorder = |{ ls_row3-manufacturingorder ALPHA = IN }|
                          ztylephanbo = lv_result
                                                 createdby              = <f_file>-createdby
                                                 createdat              = <f_file>-createdat
                                                 lastchangedby    = <f_file>-locallastchangedby
                                                 locallastchangedat     = <f_file>-locallastchangedat
                                                 lastchangedat          = <f_file>-lastchangedat )
                 TO lt_create_tl.

        ENDLOOP.

        IF lt_create_tl IS NOT INITIAL.
          " Step 3: Update new data
          MODIFY ENTITIES OF zr_tbtlpb_zma01e
                 ENTITY zrtbtlpbzma01e
                        CREATE FIELDS ( companycode plant zstt pbtype glaccount costcenter manufacturingorder material ztylephanbo  )
                AUTO FILL CID WITH
                 lt_create_tl
                 FAILED DATA(lt_preview_fail3)
                 REPORTED DATA(lt_preview_reported3).
        ENDIF.
      ELSEIF <f_file>-typeuload = 'U'.

        FINAL(lo_executepb) = lo_worksheet->select( lo_selection_pattern
              )->row_stream(
              )->operation->write_to( REF #( lt_rows_pb ) )->if_xco_xlsx_ra_operation~execute( ).

        DELETE lt_rows_pb INDEX 1.
        DeLETE lt_rows_pb WHERE STT IS INITIAL.
        SORT lt_rows_pb BY stt .

        IF lt_rows_pb IS INITIAL.
          RETURN.
        ENDIF.
data: lv_POder type aufnr,
      lv_amount type zde_amount23,
      lv_matnr type matnr.

      data:lt_checkamount type table of gty_amountpb,
           ls_checkamount type gty_amountpb.
           lt_checkamount = CorRESPONDING #(  lt_rows_pb ).
           sort lt_checkamount by company_code plant gl_account_alloc cost_center manufacturing_order material.
           select company_code, plant, gl_account_alloc, cost_center, sum( amt_lsx ) as amt_lsx
           from @lt_checkamount as data
           group by company_code, plant, gl_account_alloc, cost_center
           ORDER BY company_code, plant, gl_account_alloc, cost_center
           into table @data(lt_amountpb).
           data: lv_errorpb type abap_bool.
        LOOP AT lt_rows_pb INTO FINAL(ls_rowpb).
        ls_delete-companycode = ls_rowpb-company_code.
        ls_delete-fiscalyear = ls_rowpb-fiscal_year.
        ls_delete-fiscalperiod = ls_rowpb-fiscal_period.
        lv_POder = |{ ls_rowpb-manufacturing_order ALPHA = IN }|.
        "check amount
         READ TABLE lt_amountpb INTO data(ls_checkamt) WITH KEY company_code = ls_rowpb-company_code
                                                        plant = ls_rowpb-plant
                                                        gl_account_alloc = ls_rowpb-gl_account_recv
                                                        cost_center = ls_rowpb-cost_center BINARY SEARCH.
         IF sy-subrc = 0.
           IF ls_checkamt-amt_lsx <> CONV zde_amount23( ls_rowpb-alloc_amt_from_cc ).
             APPEND VALUE #( %tky = <f_file>-%tky
                             %msg = new_message( id = 'ZMC_MA'
                                                number = '003'
                                                v1 = ls_rowpb-stt
                                                severity = if_abap_behv_message=>severity-error ) ) TO reported-zrtbuploadzma01.
             lv_errorpb = abap_true.
           ENDIF.
         ENDIF.

        if ls_rowpb-pb_cuky = 'VND'.
        lv_amount = CONV zde_amount23( ls_rowpb-amt_lsx ) / 100.
        ELSE.
        lv_amount = CONV zde_amount23( ls_rowpb-amt_lsx ).
        ENDIF.
        lv_matnr = |000000000{ ls_rowpb-product }|.
          lv_sub_crate += 1.
          APPEND VALUE #( %is_draft = <f_file>-%is_draft
                          companycode = ls_rowpb-company_code
                          plant = ls_rowpb-plant
                          glaccount = ls_rowpb-gl_account_recv
                          costcenter = ls_rowpb-cost_center
                          manufacturingorder = lv_POder
                          material = lv_matnr
                          pbtype = ls_rowpb-pb_type
                          zstt =  ls_rowpb-stt
                            fiscalyear = ls_rowpb-fiscal_year
                            fiscalperiod =  ls_rowpb-fiscal_period
                          pbcuky =    ls_rowpb-pb_cuky
                          lsxamount =     lv_amount
                           createdby              = <f_file>-createdby
                           createdat              = <f_file>-createdat
                           lastchangedby    = <f_file>-locallastchangedby
                           locallastchangedat     = <f_file>-locallastchangedat
                           lastchangedat          = <f_file>-lastchangedat )
                 TO lt_createpb.

        ENDLOOP.

        IF lt_createpb IS NOT INITIAL and lv_errorpb is inITIAL.

*           DATA(lo_dt) = NEW zcl_update_data_upload( ).
DATA: lt_delete_keys TYPE TABLE FOR DELETE zr_tbma_pbcp_upl\\zrtbmapbcpupl,
      ls_delete_key  like line of lt_delete_keys.
select companycode, fiscalyear, fiscalperiod, plant, glaccount, costcenter, manufacturingorder, material, pb_type, zstt
from ztb_ma_pbcp_upl
where companycode = @ls_delete-companycode
and fiscalyear = @ls_delete-fiscalyear
and fiscalperiod = @ls_delete-fiscalperiod
 into table @data(lt_delete).
 LOOP AT lt_delete INTO DATA(ls_delete1).
            ls_delete_key-companycode = ls_delete-companycode.
            ls_delete_key-fiscalyear = ls_delete-fiscalyear.
            ls_delete_key-fiscalperiod = ls_delete-fiscalperiod.
            ls_delete_key-Plant = ls_delete1-plant.
            ls_delete_key-Glaccount = ls_delete1-glaccount.
            ls_delete_key-Costcenter = ls_delete1-costcenter.
            ls_delete_key-Manufacturingorder = ls_delete1-manufacturingorder.
            ls_delete_key-Material = ls_delete1-material.
            ls_delete_key-PbType = ls_delete1-pb_type.
            ls_delete_key-Zstt = ls_delete1-zstt.
            APPEND ls_delete_key TO lt_delete_keys.

            ENDLOOP.
MODIFY ENTITIES OF zr_tbma_pbcp_upl
       ENTITY zrtbmapbcpupl
       DELETE FROM lt_delete_keys
       FAILED DATA(lt_delete_fail)
       REPORTED DATA(lt_delete_reported).

*        lo_dt->delete_pbcp_upload( EXPORTING ls_delete = ls_delete ).
          " Step 3: Update new data
          MODIFY ENTITIES OF zr_tbma_pbcp_upl
                 ENTITY zrtbmapbcpupl
                        CREATE FIELDS ( companycode costcenter glaccount manufacturingorder material pbtype plant zstt fiscalyear fiscalperiod pbcuky lsxamount )
                AUTO FILL CID WITH
                 lt_createpb
                 FAILED DATA(lt_preview_failpb)
                 REPORTED DATA(lt_preview_reportedpb).
        ENDIF.

      ENDIF.

    ENDLOOP.


  ENDMETHOD.

ENDCLASS.

CLASS lsc_zr_tb_upl_zma DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.



    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zr_tb_upl_zma IMPLEMENTATION.



  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
