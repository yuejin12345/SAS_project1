*------------------------------------------------------------------------------------------------------------------------

Program Name: Step60_2019_Indication_Volumes.sas (vrdc_QA.sas excerpt)

Description:  Report 1 & 1b


Starting Author: Amy Jin (amy@docgraph.com)

*------------------------------------------------------------------------------------------------------------------------
COPYRIGHT: The DocGraph Journal 2020
LICENSE:    Proprietary Software, not available for sale or licensing
            This code represents trade secrets and commercial information owned by The DocGraph Journal
            considered privileged and confidential information.
*------------------------------------------------------------------------------------------------------------------------;
options fullstimer msglevel=i ;

%put Program started at %sysfunc(time(),timeampm.) on %sysfunc(date(),worddate.).;

%let S30_STARTDATE = %sysfunc(date(),worddate.);
%let S30_STARTTIME = %sysfunc(time(),timeampm.);
%let S30_start = %sysfunc(datetime()) ;

/* jenner-check note: vrdc_QA.sas in the source repo is a long chain of ~30 near-identical
   PROC SQL summary-count QA checks, one per intermediate table built by the Step10/Step40/Step60
   pipeline (&SHARED_LIBRARY..C_nvs_kisqali_*). This bundle keeps three representative checks,
   unmodified in shape and logic, run against one bundled mock claims table
   (input.c_nvs_kisqali_xofigo_clm) built with the real column shape (BENE_ID, xofigo_CLM_ID,
   rndrng_npi, exp_rfr_npi) instead of the enclave-only &SHARED_LIBRARY. library. */

PROC SQL;
  SELECT count(DISTINCT BENE_ID) as bene_cnt,
  count(DISTINCT xofigo_CLM_ID) as clm_cnt,
  count(*) as C_NVS_KISQALI_xofigo_clm
  FROM input.c_nvs_kisqali_xofigo_clm
  ;
QUIT;

PROC SQL;
  SELECT count(DISTINCT BENE_ID) as bene_cnt,
  count(DISTINCT xofigo_CLM_ID) as clm_cnt,
  count(*) as C_NVS_KISQALI_xofigo_clm,
  count(distinct rndrng_npi) as rndrng_npi_cnt,
  count(distinct exp_rfr_npi) as rfr_npi_cnt
  FROM input.c_nvs_kisqali_xofigo_clm
  WHERE exp_rfr_npi IS NOT NULL
  ;
QUIT;

PROC SQL;
  SELECT count(DISTINCT BENE_ID) as bene_cnt,
  count(DISTINCT xofigo_CLM_ID) as clm_cnt,
  count(*) as C_nvs_kisqali_no_imp_npi,
  count(distinct rndrng_npi) as rndrng_npi_cnt,
  count(distinct exp_rfr_npi) as rfr_npi_cnt
  FROM input.c_nvs_kisqali_xofigo_clm
  WHERE exp_rfr_npi IS NULL
  ;
QUIT;

%let S30_ENDDATE = %sysfunc(date(),worddate.);
%let S30_ENDTIME = %sysfunc(time(),timeampm.);
%let S30_end = %sysfunc(datetime()) ;
%let S30_duration = %sysevalf((&S30_end. - &S30_start.)/60, ceil);
%put DURATION: &S30_duration. mins. || STARTED: &S30_STARTDATE. &S30_STARTTIME. || FINISHED: &S30_ENDDATE. &S30_ENDTIME.;
