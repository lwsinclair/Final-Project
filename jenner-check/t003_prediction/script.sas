/* MTH752 Final Project - K Parlette R Geller */
/* ## Part 5: Prediction using PROC REG */

/* Training data for Model 3 */
data work.model3_train;
    input Domestic_Box_Office runtime2 best_pic_nom2 mpaa_ratings2
          imdb_num_votes critics_score top200_box2;
    datalines;
858373000 181 1 2 897900 94 1
543638000 118 0 1 260000 53 1
477373578 103 0 1 180000 77 1
390532085 129 0 2 340000 90 1
426829839 124 0 2 480000 79 1
434038008 100 1 0 230000 97 1
53368994  132 1 3 530000 99 0
97071791  129 0 2 200000 37 0
165363234 131 0 2 380000 97 0
117619984 152 0 2 230000 92 0
31560100  122 0 1 100000 83 0
175084580 116 0 3 250000 93 0
141070660 161 1 3 450000 85 0
355559216 128 0 1 240000 57 1
335451311 122 1 3 900000 69 0
108127227 135 1 1 170000 95 0
96347104  121 0 3 200000 89 0
211593228 169 0 3 190000 62 0
;
run;

/* Fit model and get coefficients */
proc reg data=work.model3_train plots=none outest=work.reg_coeff noprint;
    model Domestic_Box_Office=runtime2 best_pic_nom2 mpaa_ratings2 imdb_num_votes
        critics_score top200_box2;
    title 'Model 3 - Fitted to Training Data';
run;

/* Show coefficients */
proc print data=work.reg_coeff;
    title 'Model 3 Parameter Estimates';
run;

/* Prediction data - as in the original project (The Accountant, Fantastic Beasts) */
data predict3;
    format title $CHAR72.;
    input runtime2 best_pic_nom2 mpaa_ratings2 imdb_num_votes
        critics_score top200_box2 title;
    cards;
128 0 3 266088 51 0 The_Accountant
130 0 2 416952 74 1 Fantastic_Beasts_and_Where_to_Find_Them
;
run;

proc print data=predict3;
    title 'Prediction Input Data';
run;

/* Score using PROC SCORE */
proc score data=predict3 score=work.reg_coeff out=work.scored type=parms predict;
    var runtime2 best_pic_nom2 mpaa_ratings2 imdb_num_votes critics_score top200_box2;
run;

proc print data=work.scored;
    var title Model1;
    format Model1 dollar15.;
    title 'Revenue Predictions - The Accountant and Fantastic Beasts';
run;
