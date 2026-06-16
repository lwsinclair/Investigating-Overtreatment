/* Adapted from CHC_overtx_01_data_creation_for_github.sas (Charlson Comorbidity
   Index section, ~lines 749-881). The upstream script reads ICD-9 diagnosis
   rows from a confidential EHR library (libname.hosp_diag); here a small
   illustrative table with the same PAT_MRN_ID / DIAGNOSIS_CODE_9 shape stands
   in for that source, so the comorbidity-flagging logic runs unchanged.

   Reference: Charlson Comorbidities coding algorithm for ICD-9-CM / ICD-10
   (Manitoba Centre for Health Policy). */

data icd_9;
  length DIAGNOSIS_CODE_9 $8;
  input PAT_MRN_ID DIAGNOSIS_CODE_9 $;
  datalines;
1001 410.0
1001 428.1
1001 250.40
1002 412
1002 V42.7
1003 197.0
1003 042
1004 401.9
1004 571.2
1005 250.00
;
run;

data check_ICD_9;
set icd_9 ;

/**pickup variable represents the first three digits of the ICD-9 code.**/
pickup = substr(DIAGNOSIS_CODE_9, 1,3);

/**Myocardial infarction***/
if pickup in ("410", "412") then MI_9  = 1; else MI_9=0;

/***Congestive Heart Failure***/
if DIAGNOSIS_CODE_9 in ("398.91", "402.01", "402.11", "402.91", "404.01", "404.3", "404.11", "404.13", "404.91", "404.93",
"425.4", "425.5", "425.6", "425.7", "425.8", "425.9") then  CHF_9 = 1;
if pickup = "428" then CHF_9 = 1;
else CHF_9 = 0;

/***Diabetes with chronic complication ***/
if DIAGNOSIS_CODE_9 in ("250.4", "250.5", "250.6", "250.7") then  DWCC_9 = 1;
else DWCC_9 =0;

/***Metastatic solid tumor ***/
if pickup in ("196", "197", "198", "199") then MetSLT_9  = 1;
else MetSLT_9 =0;

/***AIDS/HIV***/
if pickup in ("042", "043", "044") then AIDS_9  = 1;
else AIDS_9 =0;
run;

/***Since the set up is already 1 and 0, we can directly give sum statement***/
proc sql;
create table icd_9_counts as
select PAT_MRN_ID,
sum (MI_9) as total_MI_9,
sum(CHF_9) as total_CHF_9,
sum(DWCC_9) as total_DWCC_9,
sum(MetSLT_9) as total_MetSLT_9,
sum(AIDS_9) as total_AIDS_9
from check_ICD_9
group by PAT_MRN_ID;
quit;

proc print data=icd_9_counts;
run;
