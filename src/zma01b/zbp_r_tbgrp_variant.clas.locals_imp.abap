CLASS lhc_zrtbgrpvariant DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zrtbgrpvariant RESULT result.

*    METHODS earlynumbering_create FOR NUMBERING
*      IMPORTING entities FOR CREATE zrtbgrpvariant.

ENDCLASS.

CLASS lhc_zrtbgrpvariant IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

*  METHOD earlynumbering_create.
*  data: lv_next_number type string.
*    select max( Zalpha ) as Zalpha, max( znum ) as znum
*  from ztb_grp_variant
*  into @data(ls_maxnum).
*DATA(lv_alphabet) = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
*DATA:lv_input    type ZDE_CHAR1.
*DATA:lv_output type ZDE_CHAR1.
*lv_input = ls_maxnum-zalpha.
*
*LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).
*
*if ls_maxnum-znum = '99999999999'.
*" Tìm vị trí hiện tại (vị trí bắt đầu từ 0)
*DATA(lv_index) = find( val = lv_alphabet sub = lv_input ).
*
*IF lv_index >= 0.
*  DATA(lv_next_index) = lv_index + 1.
*
*  IF lv_next_index < 26.
*    " Lấy 1 ký tự tại vị trí tiếp theo
*    lv_output = lv_alphabet+lv_next_index(1).
*  ELSE.
*    " Xử lý khi input là 'Z' - quay lại 'A' hoặc báo lỗi tùy logic
*    lv_output = 'A'.
*  ENDIF.
*ENDIF.
*
*ls_maxnum-znum = '00000000001'.
*lv_next_number = |{ lv_output }{ ls_maxnum-znum ALPHA = OUT }|.
*ELSE.
*lv_output = ls_maxnum-zalpha.
*ls_maxnum-znum = ls_maxnum-znum + 1.
*lv_next_number = |{ ls_maxnum-zalpha }{ ls_maxnum-znum ALPHA = OUT }|.
*ENDIF.
*APPEND VALUE #( %cid = <entity>-%cid
*                      ZGroup = lv_next_number
**                      zalpha = lv_output
**                      Znum = ls_maxnum-znum
*                      ) TO mapped-zrtbgrpvariant.
*
*enDLOOP.
*  ENDMETHOD.

ENDCLASS.
