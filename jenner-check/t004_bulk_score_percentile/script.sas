/* Adapted from CHC_overtx_01_data_creation_for_github.sas (bulk-symptom score,
   ~lines 152-291). Upstream derives a uterine-weight percentile cut with PROC
   UNIVARIATE, merges those percentiles back onto every patient via a constant
   BY key, classifies high uterine weight, and builds the weighted bulk score.
   Here a small table with the same R_OPNT_PATH_UTWEIGHT and bulk-indicator
   columns stands in for libname.hyst_master_JM so the percentile derivation,
   the merge-by-constant, and the scoring run unchanged. */

data aim1_bulk_a;
  input PAT_MRN_ID R_OPNT_PATH_UTWEIGHT C_DX_BULK R_GYNSYMP_NOTE_BLOAT
        R_GYNSYMP_NOTE_PELVPRESSURE C_DX_BULK_PRIOR R_GYNDX_NOTE_BULK R_OPNOTE_DX_BULK;
  datalines;
1001 120 1 1 0 0 1 1
1002 200 0 0 1 0 0 0
1003 450 1 1 1 1 1 1
1004 180 0 1 0 1 0 0
1005 300 1 0 1 0 1 0
1006 250 0 1 1 1 0 1
1007 350 1 0 0 0 1 1
1008 410 1 1 1 1 1 0
;
merge=1;
run;

proc univariate data=aim1_bulk_a noprint;
   var R_OPNT_PATH_UTWEIGHT;
   output out=percentiles pctlpts=50 75 pctlpre=P;
run;
data pct;
set percentiles;
merge=1;
run;

data aim1_bulk_b;
merge aim1_bulk_a pct;
by merge;
if R_OPNT_PATH_UTWEIGHT>P75 then high_utweight=1;
	else if R_OPNT_PATH_UTWEIGHT>.z then high_utweight=0;
label high_utweight="Uterine Weight At or Above 75th Percentile";
if R_OPNT_PATH_UTWEIGHT>P75 then high_utweight_c3=3;
	else if R_OPNT_PATH_UTWEIGHT>P50 then high_utweight_c3=2;
	else if R_OPNT_PATH_UTWEIGHT>.z then high_utweight_c3=1;
run;

data aim1_bulk_c;
set aim1_bulk_b;
/*Creating indicator*/
if high_utweight_c3=2 then pct_50_75=1;
	else if high_utweight_c3 IN(1,3) then pct_50_75=0;

bulk_score	=sum(R_GYNSYMP_NOTE_BLOAT,R_GYNSYMP_NOTE_PELVPRESSURE,
			  	 2*C_DX_BULK,
			  	 3*C_DX_BULK_PRIOR,3*R_GYNDX_NOTE_BULK,3*R_OPNOTE_DX_BULK,
			  	 4*high_utweight);
bulk_score_v2	=sum(R_GYNSYMP_NOTE_BLOAT,R_GYNSYMP_NOTE_PELVPRESSURE,pct_50_75,
			  	 2*C_DX_BULK,
			  	 3*C_DX_BULK_PRIOR,3*R_GYNDX_NOTE_BULK,3*R_OPNOTE_DX_BULK,
			  	 4*high_utweight);
run;

proc print data=aim1_bulk_c label;
var PAT_MRN_ID R_OPNT_PATH_UTWEIGHT P50 P75 high_utweight high_utweight_c3 bulk_score bulk_score_v2;
run;

proc means data= aim1_bulk_c n mean stddev min q1 median q3 max;
var bulk_score bulk_score_v2;
run;
