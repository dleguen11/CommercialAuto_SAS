/*==============================================================
  Program: 02_monthly_perf_and_segmentation.sas
  Project: Commercial Auto SAS Portfolio Analysis
  Purpose:
      STEP 3 - Monthly performance KPIs & trend
      STEP 4 - Segmentation analysis by key dimensions
      STEP 5 - Export summary tables to Excel
  Author: Dianna Leguen
  Notes:
      - Assumes 01_import_and_enhance.sas has already been run
        and auto.commercial_auto_enhanced exists.
==============================================================*/

/*-------------------------------------------------
  Re-define library
-------------------------------------------------*/
libname auto "/home/u64400874/sasuser.v94/auto";


/*-------------------------------------------------
  STEP 3A: Summarize performance by Month
-------------------------------------------------*/

proc summary data=auto.commercial_auto_enhanced nway;
    class Month;
    var EarnedPremium IncurredLoss ClaimCount exposure;
    output out=auto.monthly_perf
        sum(EarnedPremium)=EarnedPrem
        sum(IncurredLoss)=Losses
        sum(ClaimCount)=Claims
        sum(exposure)=Exposures;
run;


/*-------------------------------------------------
  STEP 3B: Calculate monthly KPIs
  - Loss Ratio
  - Frequency
  - Severity
-------------------------------------------------*/

data auto.monthly_perf;
    set auto.monthly_perf;

    /* Loss Ratio = Losses / Earned Premium */
    if EarnedPrem > 0 then LossRatio = Losses / EarnedPrem;
    else LossRatio = .;

    /* Frequency = Claims / Exposures */
    if Exposures > 0 then Freq = Claims / Exposures;
    else Freq = .;

    /* Severity = Losses / Claims */
    if Claims > 0 then Severity = Losses / Claims;
    else Severity = .;
run;


/*-------------------------------------------------
  STEP 3C: Review monthly performance table
-------------------------------------------------*/

proc print data=auto.monthly_perf;
    title "Monthly Portfolio Performance - Commercial Auto";
run;
title;


/*-------------------------------------------------
  STEP 3D: Loss Ratio trend over time
-------------------------------------------------*/

proc sgplot data=auto.monthly_perf;
    series x=Month y=LossRatio;
    yaxis label="Loss Ratio";
    xaxis label="Month";
    title "Loss Ratio Trend Over Time - Commercial Auto Portfolio";
run;
title;


/*==============================================================
  STEP 4: Segmentation Analysis
==============================================================*/

/*-------------------------------------------------
  STEP 4A: Segment performance by Industry x Vehicle Type
-------------------------------------------------*/

proc summary data=auto.commercial_auto_enhanced nway;
    class industry vehicle_type;
    var EarnedPremium IncurredLoss ClaimCount exposure;
    output out=auto.seg_industry_vehicle
        sum(EarnedPremium)=EarnedPrem
        sum(IncurredLoss)=Losses
        sum(ClaimCount)=Claims
        sum(exposure)=Exposures;
run;

data auto.seg_industry_vehicle;
    set auto.seg_industry_vehicle;

    if EarnedPrem > 0 then LossRatio = Losses / EarnedPrem;
    else LossRatio = .;

    if Exposures > 0 then Freq = Claims / Exposures;
    else Freq = .;

    if Claims > 0 then Severity = Losses / Claims;
    else Severity = .;
run;

/* Sort to see worst-performing segments first */
proc sort data=auto.seg_industry_vehicle;
    by descending LossRatio;
run;

proc print data=auto.seg_industry_vehicle (obs=20);
    title "Top 20 Segments by Loss Ratio - Industry x Vehicle Type";
run;
title;


/*-------------------------------------------------
  STEP 4B: Segment performance by Territory x FleetFlag
-------------------------------------------------*/

proc summary data=auto.commercial_auto_enhanced nway;
    class territory FleetFlag;
    var EarnedPremium IncurredLoss ClaimCount exposure;
    output out=auto.seg_territory_fleet
        sum(EarnedPremium)=EarnedPrem
        sum(IncurredLoss)=Losses
        sum(ClaimCount)=Claims
        sum(exposure)=Exposures;
run;

data auto.seg_territory_fleet;
    set auto.seg_territory_fleet;

    if EarnedPrem > 0 then LossRatio = Losses / EarnedPrem;
    else LossRatio = .;

    if Exposures > 0 then Freq = Claims / Exposures;
    else Freq = .;

    if Claims > 0 then Severity = Losses / Claims;
    else Severity = .;
run;

proc sort data=auto.seg_territory_fleet;
    by descending LossRatio;
run;

proc print data=auto.seg_territory_fleet;
    title "Segment Performance - Territory x Fleet Status";
run;
title;


/*-------------------------------------------------
  STEP 4C: Loss Ratio by Industry chart
-------------------------------------------------*/

proc summary data=auto.commercial_auto_enhanced nway;
    class industry;
    var EarnedPremium IncurredLoss ClaimCount exposure;
    output out=auto.seg_industry
        sum(EarnedPremium)=EarnedPrem
        sum(IncurredLoss)=Losses
        sum(ClaimCount)=Claims
        sum(exposure)=Exposures;
run;

data auto.seg_industry;
    set auto.seg_industry;
    if EarnedPrem > 0 then LossRatio = Losses / EarnedPrem;
run;

proc sgplot data=auto.seg_industry;
    vbar industry / response=LossRatio;
    yaxis label="Loss Ratio";
    xaxis label="Industry";
    title "Loss Ratio by Industry";
run;
title;


/*==============================================================
  STEP 5: Export key tables to Excel
==============================================================*/

ods excel file="/home/u64400874/sasuser.v94/auto/Commercial_Auto_SAS_Project_Output.xlsx"
    options(sheet_interval="proc");

/* Monthly performance sheet */
proc print data=auto.monthly_perf label;
    title "Monthly Portfolio Performance";
run;

/* Industry x Vehicle Type segmentation sheet */
proc print data=auto.seg_industry_vehicle label;
    title "Segment Performance - Industry x Vehicle Type";
run;

/* Territory x FleetFlag segmentation sheet */
proc print data=auto.seg_territory_fleet label;
    title "Segment Performance - Territory x Fleet";
run;

ods excel close;
title;
