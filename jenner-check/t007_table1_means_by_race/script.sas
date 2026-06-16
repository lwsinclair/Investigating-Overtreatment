/* Adapted from CHC_overtx_02_analysis_for_github.sas (Table 1, ~lines 24-35).
   Upstream reads the final analytic file (checkJM.r01_aim1_6_1_22_jm) and
   produces the descriptive Table 1 with PROC MEANS, classing on race and
   reporting N / median / min / quartiles / max across the analysis variables.
   Here a small table with the same analysis-variable columns stands in for the
   analytic file so the Table 1 summary runs unchanged. */

data race_three_level;
  length race_six_level $10;
  input race_six_level $ R_AGE_HYST BMI_WOOUTLI bleed_score pain_score bulk_score_v2 count_prior_treat w_cci;
  datalines;
Black 42 31.5 8 5 2 3 1
White 38 28.2 0 1 0 1 0
Black 45 35.1 15 12 8 4 2
White 51 26.7 4 8 4 2 1
Hispanic 39 33.0 10 6 5 3 0
Black 47 40.2 12 9 6 5 2
White 44 29.8 7 4 3 1 1
Hispanic 36 27.5 5 7 2 2 0
;
run;

Title "Table 1. Descriptive characteristics of the hysterectomy cohort by race";
proc means data= race_three_level n /*mean stddev */median min q1 q3 max missing;
var R_AGE_HYST BMI_WOOUTLI bleed_score pain_score bulk_score_v2 count_prior_treat w_cci;
class race_six_level;
run;
title;
