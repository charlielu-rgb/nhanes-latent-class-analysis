/* Set project folder */
%let root = /home/u64183747;

libname mydata "&root";

/* Merge NHANES datasets */
proc sort data=mydata.dat114 out=A;
    by SEQN;
run;

proc sort data=mydata.lca_bl out=B;
    by SEQN;
run;

data AB;
    merge A(in=a) B;
    by SEQN;
    if a;
run;

/* Import accelerometer data */
proc import
    datafile="&root/NHANES Preliminary Day Level Output.xlsx"
    out=C
    dbms=xlsx
    replace;
    getnames=yes;
run;

/* Calculate relative amplitude */
proc sql;
    create table C1 as
    select SEQN,
           mean(L5VALUE) as L5VALUE,
           mean(M10VALUE) as M10VALUE,
           case
               when calculated M10VALUE +
                    calculated L5VALUE ne 0
               then
                   (calculated M10VALUE -
                    calculated L5VALUE) /
                   (calculated M10VALUE +
                    calculated L5VALUE)
               else .
           end as RA
    from C
    where excluded = 0
    group by SEQN;
quit;

/* Merge accelerometer summaries */
proc sql;
    create table ABC as
    select a.*, b.RA
    from AB as a
    left join C1 as b
    on a.SEQN = b.SEQN;
quit;

/* Create analytical variables */
data D;
    set ABC;

    /* Four-year fasting weight */
    Gwgt = WTSAF2YR / 2;

    /* Glycemic outcome */
    if not missing(LBXGLU) then
        predmFPG = (LBXGLU >= 100);

    if not missing(LBXGH) then
        predmA1C = (LBXGH >= 5.7);

    preDM02 = sum(predmFPG, predmA1C);

    if not missing(preDM02) then
        preDM2 = (preDM02 >= 1);

    /* Physical activity: hours per day */
    PAhrday = PAminWk / 420;

    /* Cohort selection */
    cohort0 = (RIDAGEYR >= 12 and RIDAGEYR <= 17);

    cohort1 = cohort0 and WTSAF2YR > 0;

    cohort2 = cohort1 and not missing(preDM2);

    cohort3 = cohort2 and
        nmiss(BMIcat, ScreenTime, PAhrday,
              HEI2015_TOTAL_SCORE, RA) = 0;

    cohort4 = cohort3 and
        nmiss(RIDAGEYR, RIAGENDR, RaceEth,
              INDFMPIR, HIns4) = 0;

    Cohort = cohort4;

    /* Poverty income ratio */
    if missing(INDFMPIR) then PIRcat = .;
    else if INDFMPIR < 1 then PIRcat = 1;
    else if INDFMPIR < 2.086 then PIRcat = 2;
    else if INDFMPIR < 3.711 then PIRcat = 3;
    else PIRcat = 4;

    /* Physical activity */
    if missing(PAhrday) then PAcat = .;
    else if PAhrday < 0.132 then PAcat = 1;
    else if PAhrday < 0.569 then PAcat = 2;
    else if PAhrday < 1.211 then PAcat = 3;
    else PAcat = 4;

    /* Healthy Eating Index */
    if missing(HEI2015_TOTAL_SCORE) then HEIcat = .;
    else if HEI2015_TOTAL_SCORE < 39.618 then HEIcat = 1;
    else if HEI2015_TOTAL_SCORE < 47.371 then HEIcat = 2;
    else if HEI2015_TOTAL_SCORE < 56.235 then HEIcat = 3;
    else HEIcat = 4;

    /* Screen time */
    if missing(ScreenTime) then Screencat = .;
    else if ScreenTime < 1.715 then Screencat = 1;
    else if ScreenTime < 3.180 then Screencat = 2;
    else if ScreenTime < 5.606 then Screencat = 3;
    else Screencat = 4;

    /* Relative amplitude */
    if missing(RA) then RAcat = .;
    else if RA < 0.753 then RAcat = 1;
    else if RA < 0.811 then RAcat = 2;
    else if RA < 0.849 then RAcat = 3;
    else RAcat = 4;

    /* BMI category */
    if BMIcat in (0,1) then BMI3cat = 1;
    else if BMIcat = 2 then BMI3cat = 2;
    else if BMIcat = 3 then BMI3cat = 3;

    keep SEQN SDDSRVYR SDMVSTRA SDMVPSU
         WTSAF2YR Gwgt LBXGLU LBXGH
         preDM2 BMIcat BMI3cat bmipct
         ScreenTime Screencat
         PAminWk PAhrday PAcat
         HEI2015_TOTAL_SCORE HEIcat
         RA RAcat RIDAGEYR RIAGENDR
         RaceEth HIns4 INDFMPIR PIRcat
         cohort0 cohort1 cohort2 cohort3
         cohort4 Cohort;
run;

/* Check cohort selection */
proc freq data=D;
    tables cohort0 cohort1 cohort2
           cohort3 cohort4 Cohort;
run;

/* Check original categorization thresholds */
proc surveymeans data=D min q1 median q3 max;
    strata SDMVSTRA;
    cluster SDMVPSU;
    weight Gwgt;
    where Cohort = 1;
    var PAhrday HEI2015_TOTAL_SCORE ScreenTime RA;
run;

/* Save prepared dataset */
data mydata.ChengNan_Capstone;
    set D;
run;

/* Export for R */
proc export data=D
    outfile="&root/nhanes_prepared.csv"
    dbms=csv
    replace;
run;
