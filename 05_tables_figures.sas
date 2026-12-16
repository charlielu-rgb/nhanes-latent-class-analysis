/* Set project folder */
%let root = /home/u64183747;

libname mydata "&root";

/* Save statistical report */
ods html file="&root/results/descriptive_report.html";

/* Table 1: Characteristics by glycemic outcome */
title "Table 1. Characteristics by Prediabetes/Diabetes Status";

data table1;
    set mydata.ChengNan_Capstone;
    where Cohort = 1;
run;

proc surveyfreq data=table1;
    strata SDMVSTRA;
    cluster SDMVPSU;
    weight Gwgt;

    tables preDM2
           preDM2*RIAGENDR
           preDM2*RaceEth
           preDM2*PIRcat
           preDM2*HIns4
           preDM2*BMI3cat
           preDM2*HEIcat
           preDM2*PAcat
           preDM2*Screencat
           preDM2*RAcat
           preDM2*SDDSRVYR / row chisq;
run;

/* Age by glycemic outcome */
proc surveymeans data=table1 median stderr q1 q3;
    strata SDMVSTRA;
    cluster SDMVPSU;
    weight Gwgt;
    domain preDM2;
    var RIDAGEYR;
run;

proc surveyreg data=table1;
    strata SDMVSTRA;
    cluster SDMVPSU;
    weight Gwgt;

    class preDM2;
    model RIDAGEYR = preDM2;
run;

/* Import latent class assignments from R */
proc import
    datafile="&root/results/nh_sub.csv"
    out=nh_sub
    dbms=csv
    replace;
    getnames=yes;
    guessingrows=max;
run;

/* Table 2: Characteristics by latent class */
title "Table 2. Characteristics by Latent Class";

proc surveyfreq data=nh_sub;
    strata SDMVSTRA;
    cluster SDMVPSU;
    weight Gwgt;

    tables latent_class
           latent_class*preDM2
           latent_class*RIAGENDR
           latent_class*RaceEth
           latent_class*PIRcat
           latent_class*HIns4
           latent_class*BMI3cat
           latent_class*HEIcat
           latent_class*PAcat
           latent_class*Screencat
           latent_class*RAcat
           latent_class*SDDSRVYR / row chisq;
run;

/* Age by latent class */
proc surveymeans data=nh_sub median stderr q1 q3;
    strata SDMVSTRA;
    cluster SDMVPSU;
    weight Gwgt;
    domain latent_class;
    var RIDAGEYR;
run;

proc surveyreg data=nh_sub;
    strata SDMVSTRA;
    cluster SDMVPSU;
    weight Gwgt;

    class latent_class;
    model RIDAGEYR = latent_class;
run;

/* Figure: Weighted prevalence by latent class */
proc surveymeans data=nh_sub mean stderr;
    strata SDMVSTRA;
    cluster SDMVPSU;
    weight Gwgt;
    domain latent_class;
    var preDM2;
    ods output Domain=class_prev;
run;

data class_prev;
    set class_prev;
    Prevalence = Mean * 100;
run;

title "Weighted Prediabetes/Diabetes Prevalence by Class";

proc sgplot data=class_prev;
    vbarparm category=latent_class response=Prevalence;
    xaxis label="Latent Class";
    yaxis label="Weighted Prevalence (%)";
run;

ods html close;
title;
