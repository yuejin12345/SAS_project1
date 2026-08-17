/* cap input rows for the captured run */
options obs=100;

/* mock report base table, shaped like &perm_lib..C_nvs_kisqali_R1_flag in the source repo:
   rfr_npi is already numeric by this point in the real pipeline (converted upstream of this
   script), rndrng_npi is still character -- this script converts it to numeric itself below,
   matching the source. pat_cnt includes values both above and below the <11 small-cell
   suppression threshold so the CASE WHEN suppression logic is genuinely exercised. */
libname input "%sysfunc(pathname(work))";

data input.r1_flag;
    length rndrng_npi $10;
    input year_id mth_end_id brand $ rfr_npi rndrng_npi $ pat_cnt adm_frst_dt :date9. adm_lst_dt :date9.;
    format adm_frst_dt adm_lst_dt date9.;
    datalines;
2019 12 Xofigo 1234567890 1234567891 25 01JAN2019 15DEC2019
2019 12 Xofigo 1234567892 1234567893 4 03FEB2019 20NOV2019
2020 12 Xofigo 1234567894 1234567894 8 10MAR2020 05OCT2020
2020 12 Xofigo 1234567895 1234567896 42 01APR2020 30SEP2020
2021 5 Xofigo 1234567897 1234567898 12 01MAY2021 01MAY2021
;
run;

/* mock NPPES lookup, shaped like &SHARED_LIBRARY..PUF_CMS_NPPES_QUICK_DB */
data input.nppes;
    length npi 8 primary_taxonomy_description $60 first_name $30 last_name $30;
    input npi primary_taxonomy_description & $60. first_name $ last_name $;
    datalines;
1234567890 Hematology & Oncology                    Alex Rivera
1234567891 Internal Medicine                        Jordan Lee
1234567892 Urology                                  Sam Chen
1234567893 Urology                                  Sam Chen
1234567894 Radiation Oncology                       Taylor Brooks
1234567895 Hematology & Oncology                    Casey Morgan
1234567896 Family Medicine                          Riley Park
1234567897 Medical Oncology                         Drew Sanders
1234567898 Medical Oncology                         Drew Sanders
;
run;
