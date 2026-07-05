CLASS zcl_update_data_upload DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  Methods:
   delete_pbcp_upload
      IMPORTING
        ls_delete TYPE ztb_ma_pbcp_upl.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_UPDATE_DATA_UPLOAD IMPLEMENTATION.


MeTHOD   delete_pbcp_upload.
  DELETE FROM ztb_ma_pbcp_upl
    WHERE companycode = @ls_delete-companycode
      AND fiscalyear = @ls_delete-fiscalyear
      AND fiscalperiod = @ls_delete-fiscalperiod.
      ENDMETHOD.
ENDCLASS.
