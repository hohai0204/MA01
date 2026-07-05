CLASS LHC_ZR_TBPRD_VARIANT DEFINITION INHERITING FROM CL_ABAP_BEHAVIOR_HANDLER.
  PRIVATE SECTION.
    METHODS:
      GET_GLOBAL_AUTHORIZATIONS FOR GLOBAL AUTHORIZATION
        IMPORTING
           REQUEST requested_authorizations FOR ZrTbprdVariant
        RESULT result,
      checkValid FOR VALIDATE ON SAVE
            IMPORTING keys FOR ZrTbprdVariant~checkValid.
ENDCLASS.

CLASS LHC_ZR_TBPRD_VARIANT IMPLEMENTATION.
  METHOD GET_GLOBAL_AUTHORIZATIONS.
  ENDMETHOD.
  METHOD checkValid.
  data(lt_keys) = keys.
  LOOP AT keys into data(ls_keys).
  READ ENTITIES OF ZR_TBPRD_VARIANT IN LOCAL MODE
  ENTITY ZrTbprdVariant
    ALL FIELDS WITH VALUE #( ( %key-Zcompany = ls_keys-Zcompany
                                     %key-Zcostcenter = ls_keys-Zcostcenter
                                     %key-Zplant = ls_keys-Zplant ) )
  RESULT DATA(lt_variant)
  FAILED DATA(lt_faile).

SELECT FROM I_CostCenter WITH PRIVILEGED ACCESS AS COST
  FIELDS
    COST~CostCenter,
    COST~CompanyCode
  WHERE COST~CostCenter = @ls_keys-Zcostcenter
    AND COST~CompanyCode = @ls_keys-Zcompany
    OrDER BY COST~CostCenter
  INTO TABLE @DATA(lt_costcenter).

  LOOP AT lt_variant INTO DATA(ls_variant).
  reAD TABLE LT_costcenter INTO DATA(ls_costcenter) WITH KEY CostCenter = ls_variant-Zcostcenter bINARY SEARCH.
  IF sy-subrc = 0.
  IF ls_costcenter-CompanyCode <> ls_variant-Zcompany.
APPEND VALUE #( %tky = ls_keys-%tky ) TO failed-zrtbprdvariant.
      APPEND VALUE #( %tky = ls_variant-%tky
                      %msg = new_message( id = 'ZMC_MA'
                                         number = '002'
                                         v1 = ls_variant-Zcostcenter
                                         v2 = ls_variant-Zcompany
                                         severity = if_abap_behv_message=>severity-error ) ) TO reported-zrtbprdvariant.

  enDIF.
  elSE.
*      APPEND VALUE #(
*           %msg = new_message_with_text( severity =
*           if_abap_behv_message=>severity-error
*           text = '' ) ) TO reported-zi_zkc_main.
*
APPEND VALUE #( %tky = ls_keys-%tky ) TO failed-zrtbprdvariant.
      APPEND VALUE #( %tky = ls_variant-%tky
                      %msg = new_message( id = 'ZMC_MA'
                                         number = '001'
                                         v1 = ls_variant-Zcostcenter
                                         severity = if_abap_behv_message=>severity-error ) ) TO reported-zrtbprdvariant.
    ENDIF.
    ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
