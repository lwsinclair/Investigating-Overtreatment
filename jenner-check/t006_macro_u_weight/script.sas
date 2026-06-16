/* Exercises the %u_weight macro from CHC_overtx_01_data_creation_for_github.sas
   (~lines 197-219). The macro sorts the analytic file by a symptom indicator,
   then produces a BY-group frequency table of the high-uterine-weight category
   (high_utweight_c3) via PROC FREQ OUT=. Upstream then visualizes FreqOut with
   PROC SGPLOT; here the FreqOut table is printed so the macro's tabulation
   output is visible directly. Upstream calls the macro over libname data; a
   small table with the same indicator + category columns is substituted, and
   one representative call (C_DX_BULK) is made. */

data aim1_bulk_b;
  input PAT_MRN_ID C_DX_BULK high_utweight_c3;
  datalines;
1001 1 3
1002 0 1
1003 1 2
1004 0 1
1005 1 3
1006 0 2
1007 1 1
1008 0 3
;
run;

proc format;
value weight 1="< 50th Percentile of Uterine Weight"
			 2="50-75th Percentile of Uterine Weight"
			 3=">=75th Percentile of Uterine Weight";
run;

%macro u_weight(var,label);
proc sort data=aim1_bulk_b; by &var.; run;
proc freq data=aim1_bulk_b noprint;
by &var.;                    				 /* X categories on BY statement */
tables high_utweight_c3 / out=FreqOut;    /* Y (stacked groups) on TABLES statement */
run;
title "% by Uterine Weight Group by &label.";
proc print data=FreqOut label;
format high_utweight_c3 weight.;
run;
title;
%mend u_weight;

%u_weight(C_DX_BULK,						DX: code at surgery);
