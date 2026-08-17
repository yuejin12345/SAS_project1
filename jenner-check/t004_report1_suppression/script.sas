*------------------------------------------------------------------------------------------------------------------------

Program Name: Step60_2019_Indication_Volumes.sas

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

/* jenner-check note: Step60_Report1_ind.sas in the source repo chains several PROC SQL steps
   against enclave-only tables (&SHARED_LIBRARY.., &perm_lib..). This bundle keeps the same
   chain and the same suppression / flagging logic unmodified -- including the small-cell
   suppression rule (counts under 11 are flagged -6, a common CMS/RWD privacy convention),
   the NPI string-to-int conversion, and the self-referral flag (rfr_npi = rndrng_npi) --
   run against two small bundled mock tables (input.r1_flag, input.nppes) instead of the
   enclave libraries. */

/* Base report table -- stands in for &perm_lib..C_nvs_kisqali_R1_flag */
PROC SQL ;
  CREATE TABLE work.C_nvs_kisqali_R1_merged_zero AS
  SELECT year_id,
  mth_end_id,
  brand,
  rfr_npi,
  rndrng_npi,
  pat_cnt,
  adm_frst_dt,
  adm_lst_dt,
  pat_cnt AS ind_pat_cnt /* no separate indication join in this bundle; reuse pat_cnt so the CASE WHEN below still has something to threshold */
  FROM input.r1_flag
  WHERE rfr_npi IS NOT NULL AND rndrng_npi IS NOT NULL;
QUIT;

PROC SQL ;
  CREATE TABLE work.C_nvs_kisqali_R1_merged_flag AS
  SELECT year_id,
  mth_end_id,
  brand,
  rfr_npi,
  rndrng_npi,
  CASE WHEN pat_cnt <11 AND pat_cnt <> 0 THEN -6 ELSE pat_cnt END AS pat_cnt,
  adm_frst_dt,
  adm_lst_dt,
  CASE WHEN ind_pat_cnt <11 AND ind_pat_cnt <> 0 AND ind_pat_cnt <> . THEN -6 ELSE ind_pat_cnt END AS ind_pat_cnt
  FROM work.C_nvs_kisqali_R1_merged_zero
  WHERE rfr_npi IS NOT NULL AND rndrng_npi IS NOT NULL;
QUIT;

/* convert npi to int */
data work.C_nvs_kisqali_R1_merged_flag;
  set work.C_nvs_kisqali_R1_merged_flag;
  rndrng_npi_int = input(rndrng_npi, 10.);
  drop rndrng_npi;
  rename rndrng_npi_int = rndrng_npi;
run;

PROC SQL ;
  CREATE TABLE work.C_nvs_kisqali_R1_merged_flag1 AS
  SELECT R1.year_id,
  CASE WHEN R1.year_id in (2018, 2019, 2020) THEN 12 ELSE R1.mth_end_id END AS mth_end_id,
  R1.brand,
  R1.rfr_npi,
  R1.rndrng_npi,
  nppes_rfr.primary_taxonomy_description AS rfr_npi_spclty_desc,
  nppes_rfr.first_name AS rfr_frst_nm,
  '' AS rfr_mid_nm,
  nppes_rfr.last_name AS rfr_lst_nm,

  nppes_rndrng.primary_taxonomy_description AS rndrng_npi_spclty_desc,
  nppes_rndrng.first_name AS rndrng_frst_nm,
  '' AS rndrng_mid_nm,
  nppes_rndrng.last_name AS rndrng_lst_nm,

  R1.ind_pat_cnt,
  R1.pat_cnt,
  R1.adm_frst_dt,
  R1.adm_lst_dt,
  CASE WHEN rfr_npi = rndrng_npi THEN 1 ELSE 0 END AS flg_slf_rfr
  FROM work.C_nvs_kisqali_R1_merged_flag AS R1
  LEFT JOIN input.nppes AS nppes_rfr
  ON R1.rfr_npi = nppes_rfr.npi
  LEFT JOIN input.nppes AS nppes_rndrng
  ON R1.rndrng_npi = nppes_rndrng.npi ;
QUIT;

proc print data=work.C_nvs_kisqali_R1_merged_flag1 noobs;
run;

%let S30_ENDDATE = %sysfunc(date(),worddate.);
%let S30_ENDTIME = %sysfunc(time(),timeampm.);
%let S30_end = %sysfunc(datetime()) ;
%let S30_duration = %sysevalf((&S30_end. - &S30_start.)/60, ceil);
%put DURATION: &S30_duration. mins. || STARTED: &S30_STARTDATE. &S30_STARTTIME. || FINISHED: &S30_ENDDATE. &S30_ENDTIME.;
