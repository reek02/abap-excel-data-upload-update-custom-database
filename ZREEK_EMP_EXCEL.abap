*&---------------------------------------------------------------------*
*& Report ZREEK_EMP_EXCEL
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zreek_emp_excel.

TABLES: zreek_employee.

*---------------------------------------------------------------------*
* Selection Screen
*---------------------------------------------------------------------*
PARAMETERS: p_file TYPE rlgrap-filename OBLIGATORY.

DATA: lv_file TYPE string.

*---------------------------------------------------------------------*
* Excel Structure (IMPORTANT: keep numeric fields as STRING)
*---------------------------------------------------------------------*
TYPES: BEGIN OF ty_excel,
         emp_id     TYPE zreek_employee-emp_id,
         emp_name   TYPE zreek_employee-emp_name,
         age        TYPE string,   "changed into string
         gender     TYPE zreek_employee-gender,
         dept       TYPE zreek_employee-dept,
         salary     TYPE string,   "changed into string
         currency   TYPE zreek_employee-currency,
         join_date  TYPE zreek_employee-join_date,
       END OF ty_excel.

*---------------------------------------------------------------------*
* Data Declarations
*---------------------------------------------------------------------*
DATA: wa_excel TYPE ty_excel,
      wa_db    TYPE zreek_employee.

DATA: lt_bin     TYPE STANDARD TABLE OF solix,
      lv_size    TYPE i,
      lv_xstring TYPE xstring.

DATA: lo_excel TYPE REF TO cl_fdt_xl_spreadsheet,
      lo_data  TYPE REF TO data.

FIELD-SYMBOLS: <fs_table> TYPE STANDARD TABLE,
               <fs_row>   TYPE any.

*---------------------------------------------------------------------*
* F4 Help
*---------------------------------------------------------------------*
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_file.
  CALL FUNCTION 'F4_FILENAME'
    IMPORTING
      file_name = p_file.

*---------------------------------------------------------------------*
* Start of Selection
*---------------------------------------------------------------------*
START-OF-SELECTION.

  lv_file = p_file.

  PERFORM check_file.
  PERFORM upload_xlsx.
  PERFORM process_data.

*---------------------------------------------------------------------*
* Check File Exists
*---------------------------------------------------------------------*
FORM check_file.

  DATA lv_exists TYPE abap_bool.

  CALL METHOD cl_gui_frontend_services=>file_exist
    EXPORTING
      file   = lv_file
    RECEIVING
      result = lv_exists.

  IF lv_exists <> abap_true.
    MESSAGE 'File does not exist or cannot be accessed' TYPE 'E'.
  ENDIF.

ENDFORM.

*---------------------------------------------------------------------*
* Upload XLSX
*---------------------------------------------------------------------*
FORM upload_xlsx.

  CALL METHOD cl_gui_cfw=>flush.

  CALL METHOD cl_gui_frontend_services=>gui_upload
    EXPORTING
      filename   = lv_file
      filetype   = 'BIN'
    IMPORTING
      filelength = lv_size
    CHANGING
      data_tab   = lt_bin
    EXCEPTIONS
      file_open_error = 1
      file_read_error = 2
      others          = 3.

  IF sy-subrc <> 0.
    MESSAGE 'Error opening file. Close Excel or check path.' TYPE 'E'.
  ENDIF.

  CALL FUNCTION 'SCMS_BINARY_TO_XSTRING'
    EXPORTING
      input_length = lv_size
    IMPORTING
      buffer       = lv_xstring
    TABLES
      binary_tab   = lt_bin.

  CREATE OBJECT lo_excel
    EXPORTING
      document_name = lv_file
      xdocument     = lv_xstring.

  lo_data = lo_excel->if_fdt_doc_spreadsheet~get_itab_from_worksheet(
               worksheet_name = 'Sheet1' ).

  ASSIGN lo_data->* TO <fs_table>.

ENDFORM.

*---------------------------------------------------------------------*
* Process Data (Safe Conversion + Duplicate Handling)
*---------------------------------------------------------------------*
FORM process_data.

  DATA: lv_age_str    TYPE string,
        lv_salary_str TYPE string.

  LOOP AT <fs_table> ASSIGNING <fs_row>.

    DATA: lv_emp_id    TYPE string,
          lv_emp_name  TYPE string,
          lv_gender    TYPE string,
          lv_dept      TYPE string,
          lv_currency  TYPE string,
          lv_join_date TYPE string.

    " Read columns by position (VERY IMPORTANT)
    ASSIGN COMPONENT 1 OF STRUCTURE <fs_row> TO FIELD-SYMBOL(<f1>).
    ASSIGN COMPONENT 2 OF STRUCTURE <fs_row> TO FIELD-SYMBOL(<f2>).
    ASSIGN COMPONENT 3 OF STRUCTURE <fs_row> TO FIELD-SYMBOL(<f3>).
    ASSIGN COMPONENT 4 OF STRUCTURE <fs_row> TO FIELD-SYMBOL(<f4>).
    ASSIGN COMPONENT 5 OF STRUCTURE <fs_row> TO FIELD-SYMBOL(<f5>).
    ASSIGN COMPONENT 6 OF STRUCTURE <fs_row> TO FIELD-SYMBOL(<f6>).
    ASSIGN COMPONENT 7 OF STRUCTURE <fs_row> TO FIELD-SYMBOL(<f7>).
    ASSIGN COMPONENT 8 OF STRUCTURE <fs_row> TO FIELD-SYMBOL(<f8>).

    lv_emp_id    = <f1>.
    lv_emp_name  = <f2>.
    lv_age_str   = <f3>.
    lv_gender    = <f4>.
    lv_dept      = <f5>.
    lv_salary_str = <f6>.
    lv_currency  = <f7>.
    lv_join_date = <f8>.

    " Skip header row (important)
    IF lv_emp_id = 'EMP_ID'.
      CONTINUE.
    ENDIF.

    CLEAR wa_db.

    " Map values
    wa_db-emp_id    = lv_emp_id.
    wa_db-emp_name  = lv_emp_name.
    wa_db-gender    = lv_gender.
    wa_db-dept      = lv_dept.
    wa_db-currency  = lv_currency.
    wa_db-join_date = lv_join_date.

    " Clean numeric
    CONDENSE lv_age_str.
    CONDENSE lv_salary_str.
    REPLACE ALL OCCURRENCES OF ',' IN lv_salary_str WITH ''.

    TRY.
        wa_db-age    = lv_age_str.
        wa_db-salary = lv_salary_str.
      CATCH cx_sy_conversion_no_number.
        WRITE: / 'Invalid data for EMP_ID:', lv_emp_id.
        CONTINUE.
    ENDTRY.

    wa_db-mandt = sy-mandt.

    " Duplicate handling
    SELECT SINGLE * FROM zreek_employee
      WHERE emp_id = wa_db-emp_id.

    IF sy-subrc = 0.
      MODIFY zreek_employee FROM wa_db.
      WRITE: / 'Updated EMP_ID:', wa_db-emp_id.
    ELSE.
      INSERT zreek_employee FROM wa_db.
      WRITE: / 'Inserted EMP_ID:', wa_db-emp_id.
    ENDIF.

  ENDLOOP.

  COMMIT WORK.

ENDFORM.
