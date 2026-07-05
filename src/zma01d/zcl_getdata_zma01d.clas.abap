CLASS zcl_getdata_zma01d DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
    INTERFACES if_rap_query_request.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_GETDATA_ZMA01D IMPLEMENTATION.


  METHOD if_rap_query_provider~select.
   "khai báo ===========================================================
    DATA: lt_results_head TYPE STANDARD TABLE OF  zma_i_zma01_cst,
          lt_results      TYPE STANDARD TABLE OF  zma_i_zma01_cst,
          lt_result_page  TYPE STANDARD TABLE OF zma_i_zma01_cst.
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
