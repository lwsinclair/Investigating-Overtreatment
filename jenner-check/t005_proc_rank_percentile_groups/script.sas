/* Adapted from CHC_overtx_01_data_creation_for_github.sas (symptom-severity
   percentile ranks, ~lines 497-515). Upstream runs PROC RANK with groups=100
   over the analytic file to convert each raw symptom score into a 0-99
   percentile rank, chaining bulk -> pain -> bleed and then keeping the rank
   columns. Here a small table with the same score columns stands in for the
   r01_Aim1 analytic file so the ranking chain runs unchanged. */

data r01_aim1;
  input PAT_MRN_ID Bulk_score_v2 pain_score bleed_score;
  datalines;
1001 2 5 8
1002 0 1 0
1003 8 12 15
1004 1 3 4
1005 4 8 10
1006 6 9 12
1007 3 6 7
1008 5 7 9
;
run;

/**Calculating the symptom severity score precentiles**/
proc rank data=r01_aim1 groups=100 out=ranked_bulk;
var Bulk_score_v2;
ranks rank_Bulk_score_v2;
run;

proc rank data=ranked_bulk groups=100 out=ranked_pain;
var pain_score;
ranks rank_pain_score;
run;

proc rank data=ranked_pain groups=100 out=ranked_bleed;
var bleed_score;
ranks rank_bleed_score;
run;

data percentile_scores;
set  ranked_bleed;
keep PAT_MRN_ID rank_Bulk_score_v2 rank_pain_score rank_bleed_score;
run;

proc print data=percentile_scores;
run;
