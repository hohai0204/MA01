CLASS zcl_update_data_zma01 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  methODS update_tylephanbo
  importING is_tylephanbo type ZTB_tlpb_zma01e.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_UPDATE_DATA_ZMA01 IMPLEMENTATION.


METHOD update_tylephanbo.

 INSERT ZTB_tlpb_zma01e FROM @is_tylephanbo.
    IF sy-subrc <> 0.
      " Có thể update nếu đã tồn tại
      UPDATE ZTB_tlpb_zma01e FROM @is_tylephanbo.
    ENDIF.
  enDMETHOD.
ENDCLASS.
