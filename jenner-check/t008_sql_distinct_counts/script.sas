/* Adapted from CHC_overtx_01_data_creation_for_github.sas (PROC SQL distinct
   counts, ~lines 582-586 and 714-717). Upstream uses PROC SQL to count the
   number of distinct diagnosis codes in the ICD table and to count distinct
   lead providers per care center. Here a small table with the same
   PAT_MRN_ID / DIAGNOSIS_CODE_9 / Lead_provider / c_hospital columns stands in
   for the ICD / provider sources so both queries run unchanged. */

data ICD_9;
  length DIAGNOSIS_CODE_9 $8 c_hospital $12;
  input PAT_MRN_ID DIAGNOSIS_CODE_9 $ Lead_provider c_hospital $;
  datalines;
1001 410.0 77737092 SiteA
1001 428.1 77737092 SiteA
1002 412 77716983 SiteB
1003 197.0 77722485 SiteA
1004 250.40 77737092 SiteB
1005 042 77754711 SiteA
1006 410.0 77716983 SiteB
;
run;

/* total number of distinct ICD-9 diagnosis codes */
proc sql;
select count(distinct DIAGNOSIS_CODE_9) as total_dg_9
from ICD_9;
quit;

/* number of distinct lead providers in each care center */
proc sql;
select c_hospital, count (distinct Lead_provider) as n_providers
from ICD_9
group by c_hospital;
quit;
