/* Adapted from CHC_overtx_01_data_creation_for_github.sas (CCI weighted-score
   assembly, ~lines 1019-1098). Upstream stacks per-patient ICD-9 and ICD-10
   comorbidity counts (icd_9_counts / icd_10_counts) and combines them into the
   Charlson summary (CCI) and weighted (W_CCI) scores, then keeps the first row
   per patient. Here a small table with the same per-patient count columns
   stands in for those two intermediate datasets so the combine/weight/dedup
   logic runs unchanged. */

data cci_1;
  input PAT_MRN_ID total_MI_9 total_CHF_9 total_PVD_9 total_DWCC_9 total_any_mal_9
        total_MI_10 total_CHF_10 total_PVD_10 total_DWCC_10 total_any_mal_10 total_MSLD_10 total_AIDS_10;
  datalines;
1001 1 1 0 1 0 . . . . . . .
1001 . . . . . 0 0 0 0 1 0 0
1002 0 0 1 0 0 . . . . . . .
1003 . . . . . 1 1 0 0 0 1 1
;
run;
proc sort data=cci_1;
by PAT_MRN_ID;
run;

data cci_2;
set cci_1;
if (total_MI_9 >=1  OR  total_MI_10 >=1) THEN MI = 1; ELSE MI=0;
if (total_CHF_9 >=1  OR  total_CHF_10 >=1) THEN CHF = 1; ELSE CHF=0;
if (total_PVD_9 >=1  OR  total_PVD_10 >=1) THEN PVD = 1; ELSE PVD=0;
if (total_DWCC_9 >=1  OR  total_DWCC_10 >=1) THEN DWCC = 1; ELSE DWCC=0;
if (total_any_mal_9 >=1  OR  total_any_mal_10 >=1) THEN ANY_MALIG = 1; ELSE ANY_MALIG=0;
if (total_MSLD_10 >=1) THEN MSLD = 1; ELSE MSLD=0;
if (total_AIDS_10 >=1) THEN AIDS = 1; ELSE AIDS=0;

CCI = MI + CHF + PVD + DWCC + ANY_MALIG + MSLD + AIDS;

*** use Charlson weights to calculate a weighted score;
W_CCI = MI + CHF + PVD + (2*DWCC) + (2*ANY_MALIG) + (3*MSLD) + (6*AIDS);

label MI = "Myocardial infarction"
      CHF = "Congestive heart failure"
      PVD = "Peripheral Vascular Disease"
      DWCC = "Diabetes with complications"
      ANY_MALIG = "Cancer"
      MSLD = "Moderate or Severe Liver Disease"
      AIDS = "HIV/AIDS"
      CCI = "Sum of 17 Charlson Comorbidity Groups"
      W_CCI = "Weighted Sum of 17 Charlson Comorbidity Groups"
;
keep PAT_MRN_ID MI CHF PVD DWCC ANY_MALIG MSLD AIDS CCI W_CCI;
run;

data cci_scores;
set cci_2;
by PAT_MRN_ID;
if first.PAT_MRN_ID;
run;

proc print data=cci_scores label;
run;
