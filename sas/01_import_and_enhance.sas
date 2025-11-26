/*==============================================================
  Project: Commercial Auto SAS Portfolio Analysis
  Purpose: 
      STEP 1 - Set library and import raw commercial auto data
      STEP 2 - Enhance raw data with dates, premium, and metrics
  Author: Dianna Leguen
==============================================================*/

/*-------------------------------------------------
  STEP 1: Define library and import raw dataset
-------------------------------------------------*/

/* 1A. Point the AUTO library to the project folder */
libname auto "/home/u64400874/sasuser.v94/auto";

/* 1B. Import the commercial_auto_dataset.csv file */
proc import datafile="/home/u64400874/sasuser.v94/auto/commercial_auto_dataset.csv"
    out=auto.commercial_auto_raw
    dbms=csv
    replace;
    guessingrows=MAX;
    getnames=YES;
run;

/* 1C. Quick QC checks on the raw import */
proc contents data=auto.commercial_auto_raw;
    title "Structure of RAW Commercial Auto Dataset";
run;

proc print data=auto.commercial_auto_raw (obs=10);
    title "First 10 Rows of RAW Commercial Auto Dataset";
run;
title;

/*-------------------------------------------------
  STEP 2: Enhance the commercial auto dataset
  - Add synthetic EffectiveDate and Month
  - Back into EarnedPremium from losses
  - Create LossRatio, Frequency, Severity
  - Create segmentation flags (Fleet, Account size)
-------------------------------------------------*/

data auto.commercial_auto_enhanced;
    set auto.commercial_auto_raw;

    /* 2A. Create a synthetic EffectiveDate and Month
           - Pretend policies are spread over the last 24 months
           - '01JAN2025'd is the anchor date       */
    call streaminit(12345);                  /* Seed for reproducible randomness */
    MonthsBack   = rand("integer", 0, 23);   /* 0 to 23 months back from Jan 2025 */
    EffectiveDate = intnx("month", '01JAN2025'd, -MonthsBack, "b");
    format EffectiveDate date9.;

    /* Month bucket (YYYYMM style) based on EffectiveDate */
    Month = intnx("month", EffectiveDate, 0, "b");
    format Month yymmn6.;

    /* 2B. Map raw fields to clearer names */
    ClaimCount   = claims;
    IncurredLoss = total_loss;

    /* 2C. Back into Earned Premium using an assumed target loss ratio
           - Assume the book is priced for a 65% loss ratio (0.65)
           - EarnedPremium = IncurredLoss / 0.65
           - If there is no loss, set premium to 0      */
    if IncurredLoss > 0 then EarnedPremium = IncurredLoss / 0.65;
    else EarnedPremium = 0;

    /* 2D. Create performance metrics at the policy level */

    /* Loss Ratio = Loss / Premium */
    if EarnedPremium > 0 then LossRatio = IncurredLoss / EarnedPremium;
    else LossRatio = .;

    /* Frequency = Claims / Exposure */
    if exposure > 0 then Freq = ClaimCount / exposure;
    else Freq = .;

    /* Severity = Loss / Claims */
    if ClaimCount > 0 then Severity = IncurredLoss / ClaimCount;
    else Severity = .;

    /* 2E. Segmentation flags based on fleet_size */

    /* FleetFlag: simple yes/no */
    length FleetFlag $9;
    if fleet_size >= 5 then FleetFlag = "Fleet";
    else FleetFlag = "Non-Fleet";

    /* AccountSizeBand: Small / Medium / Large by fleet_size */
    length AccountSizeBand $12;
    if fleet_size = . then AccountSizeBand = "Unknown";
    else if fleet_size < 5 then AccountSizeBand = "Small";
    else if fleet_size < 20 then AccountSizeBand = "Medium";
    else AccountSizeBand = "Large";

run;

/* 2F. QC checks on enhanced dataset */
proc contents data=auto.commercial_auto_enhanced;
    title "Structure of ENHANCED Commercial Auto Dataset";
run;

proc print data=auto.commercial_auto_enhanced (obs=10);
    title "First 10 Rows of ENHANCED Commercial Auto Dataset";
run;
title;
