/* cap input rows for the captured run */
options obs=100;

/* mock claims table shaped like &SHARED_LIBRARY..C_NVS_KISQALI_xofigo_clm in the source repo:
   BENE_ID, xofigo_CLM_ID, rndrng_npi (rendering NPI), exp_rfr_npi (explicit referring NPI,
   left null on some rows so the "implicit referral" QA check has something to count). */
libname input "%sysfunc(pathname(work))";

data input.c_nvs_kisqali_xofigo_clm;
    length BENE_ID $10 xofigo_CLM_ID $12 rndrng_npi $10 exp_rfr_npi $10;
    input BENE_ID $ xofigo_CLM_ID $ rndrng_npi $ exp_rfr_npi $;
    datalines;
B0000001 CLM00000001 1234567890 1234567891
B0000001 CLM00000002 1234567890 1234567891
B0000002 CLM00000003 1234567892 .
B0000003 CLM00000004 1234567893 1234567894
B0000004 CLM00000005 1234567892 .
B0000005 CLM00000006 1234567895 1234567895
B0000006 CLM00000007 1234567896 .
B0000007 CLM00000008 1234567897 1234567898
;
run;
