/* Adapted from CHC_overtx_01_data_creation_for_github.sas (bleeding clinical
   severity score, ~lines 40-141). Upstream reads the bleeding-symptom indicator
   variables from libname.hyst_master_JM; here a small table with the same
   indicator columns stands in for that source, so the recode, the weighted
   sum() composite score, and the quartile banding run unchanged, followed by
   the same PROC FREQ / PROC MEANS summaries. */

proc format;
value ed 0="No ED visits"
         1="1 ED visit"
         2=">1 ED visit";
value hct 0="HCT of At Least 30"
          1="HCT < 30";
value hbg 0="HGB of At Least 10"
          1="HGB < 10";
run;

data check;
  input aim1_2_sample C_ed_visits_menorrhagia_prior C_ed_visits_anemia_prior
        C_DX_MENORRHAGIA R_GYNSYMP_NOTE_HEAVYBLEED R_GYNDX_NOTE_ABNORMALBLEEDING
        R_OPNOTE_DX_MENORRHAGIA R_PLAN_AUB C_DX_MENORRHAGIA_PRIOR
        R_GYNSYMP_NOTE_PERIODDURATION7 R_GYNSYMP_NOTE_DIZZYFATIGUE
        R_MEDUSE_RX_IRON C_DX_ANEMIA C_HGB_result_KD_low C_HCT_result_KD_low
        R_OPNOTE_DX_ANEMIA C_DX_ANEMIA_PRIOR R_MEDHX_HX_BLOODTRANS;
  datalines;
1 0 1 1 1 0 1 0 1 0 1 0 1 0 0 1 0 1
1 2 2 0 0 1 0 1 0 1 0 1 0 1 1 0 1 0
1 1 0 1 0 0 1 0 1 0 0 0 1 0 0 1 1 1
1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
;
run;

data aim1_bleed_a;
set check;
if aim1_2_sample =1;

/*	C_ed_visits_menorrhagia_prior*/
    IF C_ed_visits_menorrhagia_prior=0 THEN ED_menorrhagia=0;
        ELSE IF C_ed_visits_menorrhagia_prior=1 THEN ED_menorrhagia=1;
        ELSE IF C_ed_visits_menorrhagia_prior>1 THEN ED_menorrhagia=2;

    /*	C_ed_visits_anemia_prior*/
    IF C_ed_visits_anemia_prior=0 THEN ED_ANEMIA=0;
        ELSE IF C_ed_visits_anemia_prior=1 THEN ED_ANEMIA=1;
        ELSE IF C_ed_visits_anemia_prior>1 THEN ED_ANEMIA=2;

format ED_ANEMIA ED_menorrhagia ed.;
format C_HGB_result_KD_low hbg.;
format C_HCT_result_KD_low hct.;
run;

data aim1_bleed_b;
set aim1_bleed_a;
if ED_menorrhagia=1 then ED_BLEEDING_1=1;
    else if ED_menorrhagia IN(0,2) then ED_BLEEDING_1=0;
if ED_menorrhagia=2 then ED_BLEEDING_2=1;
    else if ED_menorrhagia IN(0,1) then ED_BLEEDING_2=0;
if ED_ANEMIA=1 then ED_ANEMIA_1=1;
    else if ED_ANEMIA IN(0,2) then ED_ANEMIA_1=0;
if ED_ANEMIA=2 then ED_ANEMIA_2=1;
    else if ED_ANEMIA IN(0,1) then ED_ANEMIA_2=0;

bleed_score		=sum(C_DX_MENORRHAGIA,R_GYNSYMP_NOTE_HEAVYBLEED,R_GYNDX_NOTE_ABNORMALBLEEDING,R_OPNOTE_DX_MENORRHAGIA,
					 2*R_PLAN_AUB,2*C_DX_MENORRHAGIA_PRIOR,2*R_GYNSYMP_NOTE_PERIODDURATION7,2*R_GYNSYMP_NOTE_DIZZYFATIGUE,
					 3*R_MEDUSE_RX_IRON,3*ED_BLEEDING_1,3*C_DX_ANEMIA,
					 4*C_HGB_result_KD_low,4*R_OPNOTE_DX_ANEMIA,4*ED_BLEEDING_2,4*ED_ANEMIA_1,4*C_DX_ANEMIA_PRIOR,
					 5*ED_ANEMIA_2,5*R_MEDHX_HX_BLOODTRANS);

if bleed_score > 0 and bleed_score <= 2 then bleed_score_qrt = ">0 and <= 2";
else if bleed_score > 2 and bleed_score <= 5 then bleed_score_qrt = ">2 and <= 5";
else if bleed_score > 5 and bleed_score <= 10 then bleed_score_qrt = ">5 and <=10";
else if bleed_score = 0 then bleed_score_qrt = "0";
else if bleed_score > 10 then bleed_score_qrt = "> 10";
run;

proc freq data = aim1_bleed_b;
tables bleed_score bleed_score_qrt/ list missing;
run;

proc means data= aim1_bleed_b n mean stddev min q1 median q3 max;
var bleed_score;
run;
