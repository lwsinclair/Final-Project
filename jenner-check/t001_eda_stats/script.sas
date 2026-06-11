/* "Modeling and prediction for movies" */
/* MTH752 Final Project - K Parlette R Geller */
/* Parts 1-3: Data Ingestion, Cleaning, and EDA */

/* -- inline sample data (20 films, 2019 season) -- */
data work.finalproject;
    length title $30 title_type $12 genre $25 mpaa_rating $5 studio $18
           critics_rating $15 audience_rating $7
           best_pic_nom best_pic_win best_actor_win best_actress_win
           best_dir_win top200_box $3;
    input title $ thtr_rel_year thtr_rel_month thtr_rel_day
          runtime imdb_rating imdb_num_votes critics_score audience_score
          best_pic_nom $ best_pic_win $ best_actor_win $ best_actress_win $
          best_dir_win $ top200_box $ critics_rating $ audience_rating $
          genre $ mpaa_rating $;
    datalines;
Avengers_Endgame    2019  4 26 181 8.4 897900 94 91 yes no  no  no  no  yes CertifiedFresh Upright Action_Adventure PG-13
The_Lion_King       2019  7 19 118 6.9 260000 53 88 no  no  no  no  no  yes Fresh          Upright Animation        PG
Frozen_2            2019 11 22 103 6.8 180000 77 92 no  no  no  no  no  yes Fresh          Upright Animation        PG
Spiderman_FFH       2019  7  2 129 7.5 340000 90 95 no  no  no  no  no  yes CertifiedFresh Upright Action_Adventure PG-13
Captain_Marvel      2019  3  8 124 6.8 480000 79 45 no  no  no  no  no  yes Fresh          Upright Action_Adventure PG-13
Toy_Story_4         2019  6 21 100 7.8 230000 97 94 yes no  no  no  no  yes CertifiedFresh Upright Animation        G
Parasite            2019 10 11 132 8.6 530000 99 99 yes yes no  no  yes no  CertifiedFresh Upright Drama            R
Glass               2019  1 18 129 6.7 200000 37 79 no  no  no  no  no  no  Rotten         Upright Drama            PG-13
Knives_Out          2019 11 27 131 7.9 380000 97 92 no  no  no  no  no  no  CertifiedFresh Upright Mystery          PG-13
Ford_v_Ferrari      2019 11 15 152 8.1 230000 92 98 no  no  yes no  no  no  CertifiedFresh Upright Drama            PG-13
Downton_Abbey       2019  9 20 122 7.4 100000 83 97 no  no  no  no  no  no  Fresh          Upright Drama            PG
Us                  2019  3 22 116 6.8 250000 93 59 no  no  no  no  no  no  Fresh          Spilled Horror          R
OUATIH              2019  7 26 161 7.6 450000 85 85 yes no  no  no  yes no  CertifiedFresh Upright Drama            R
Aladdin             2019  5 24 128 6.9 240000 57 94 no  no  no  no  no  yes Fresh          Upright Comedy          PG
Joker               2019 10  4 122 8.5 900000 69 88 yes no  no  no  no  no  Fresh          Upright Drama            R
Little_Women        2019 12 25 135 8.0 170000 95 94 yes no  no  yes no  no  CertifiedFresh Upright Drama            PG
Rocketman           2019  5 31 121 7.3 200000 89 98 no  no  no  no  no  no  CertifiedFresh Upright Musical          R
It_Chapter_Two      2019  9  6 169 6.5 190000 62 81 no  no  no  no  no  no  Fresh          Upright Horror          R
Doctor_Sleep        2019 11  8 152 7.4 110000 78 84 no  no  no  no  no  no  Fresh          Upright Horror          R
Shazam              2019  4  5 132 7.0 280000 90 93 no  no  no  no  no  yes CertifiedFresh Upright Action_Adventure PG-13
;
run;

/* Join with box office revenue */
data work.movie_join;
    length DBO_range $ 15;
    input title $ domestic_box_office;
    datalines;
Avengers_Endgame     858373000
The_Lion_King        543638000
Frozen_2             477373578
Spiderman_FFH        390532085
Captain_Marvel       426829839
Toy_Story_4          434038008
Parasite              53368994
Glass                 97071791
Knives_Out           165363234
Ford_v_Ferrari       117619984
Downton_Abbey         31560100
Us                   175084580
OUATIH               141070660
Aladdin              355559216
Joker                335451311
Little_Women         108127227
Rocketman             96347104
It_Chapter_Two       211593228
Doctor_Sleep          31523726
Shazam               280540492
;
run;

/* Merge and enrich */
proc sort data=work.finalproject; by title; run;
proc sort data=work.movie_join; by title; run;

data work.movie_join;
    merge work.finalproject work.movie_join;
    by title;

    IF domestic_box_office=0 THEN DELETE;
    thtr_rel_month2=thtr_rel_month*100;
    thtr_rel_day2=thtr_rel_day*100;
    thtr_rel_year2=thtr_rel_year*100;
    runtime2=runtime;

    IF domestic_box_office > 250000000 THEN
        DBO_Range="a $250m+";
    ELSE IF domestic_box_office > 200000000 THEN
        DBO_Range="b $200-$250m";
    else if domestic_box_office > 150000000 THEN
        DBO_Range="c $150-$200m";
    else if domestic_box_office > 100000000 THEN
        DBO_Range="d $100-$150m";
    else if domestic_box_office > 7500000 THEN
        DBO_Range="e $75-$100m";
    else if domestic_box_office > 5000000 THEN
        DBO_Range="f $50-$75m";
    ELSE DBO_Range="g <50";
run;

/* ## Part 3: Exploratory Data Analysis */
/* Descriptive Statistics */
PROC MEANS DATA=work.movie_join n mean median stddev stderr max min;
    VAR thtr_rel_year thtr_rel_month imdb_rating critics_score audience_score
        domestic_box_office imdb_num_votes;
    title "Descriptive Statistics";
RUN;

/* Simple regression: Revenue vs Critics Score */
proc reg data=work.movie_join alpha=.05;
    model domestic_box_office=critics_score / clb;
    title "Regression Analysis - Revenue versus Critics Score";
    title2 "K Parlette";
    run;

/* Distribution of Revenue by Category */
proc freq data=work.movie_join;
    tables dbo_range / totpct;
    title "Domestic Box Office - Revenue Categories";
run;

/* Box office by best picture nomination */
proc means data=work.movie_join n mean std median;
    class best_pic_nom;
    var domestic_box_office;
    title "Box Office Revenue by Best Picture Nomination Status";
run;
