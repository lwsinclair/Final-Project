/* MTH752 Final Project - K Parlette R Geller */
/* ## Part 4: Modeling - Binary Variable Encoding + GLMSELECT */

/* Build pre-processed dataset with binary variables (from their encoding step) */
data work.movie_join2;
    input domestic_box_office imdb_rating imdb_num_votes critics_score
          audience_score thtr_rel_month2 thtr_rel_day2 thtr_rel_year2 runtime2
          best_pic_nom2 best_pic_win2 best_actor_win2 best_dir_win2
          best_actress_win2 top200_box2 critics_rating2 audience_rating2
          mpaa_ratings2 genre2;
    datalines;
858373000 8.4 897900 94 91 400 2600 201900 181 1 0 0 0 0 1 2 1 2 3
543638000 6.9 260000 53 88 700 1900 201900 118 0 0 0 0 0 1 0 1 2 4
477373578 6.8 180000 77 92 1100 2200 201900 103 0 0 0 0 0 1 0 1 1 4
390532085 7.5 340000 90 95 700 200 201900 129 0 0 0 0 0 1 1 1 2 3
426829839 6.8 480000 79 45 300 800 201900 124 0 0 0 0 0 1 2 1 2 3
434038008 7.8 230000 97 94 600 2100 201900 100 1 0 0 0 0 1 2 1 0 4
53368994  8.6 530000 99 99 1000 1100 201900 132 1 1 0 0 0 1 2 1 3 0
97071791  6.7 200000 37 79 100 1800 201900 129 0 0 0 0 0 0 0 1 2 0
165363234 7.9 380000 97 92 1100 2700 201900 131 0 0 0 0 0 0 2 1 2 7
117619984 8.1 230000 92 98 1100 1500 201900 152 0 0 1 0 0 0 2 1 2 0
31560100  7.4 100000 83 97 900 2000 201900 122 0 0 0 0 0 0 1 1 1 0
175084580 6.8 250000 93 59 300 2200 201900 116 0 0 0 0 0 0 2 1 3 2
141070660 7.6 450000 85 85 700 2600 201900 161 1 0 0 0 1 0 2 1 3 0
355559216 6.9 240000 57 94 500 2400 201900 128 0 0 0 0 0 1 0 1 1 1
335451311 8.5 900000 69 88 1000 400 201900 122 1 0 0 0 0 0 1 1 3 0
108127227 8.0 170000 95 94 1200 2500 201900 135 1 0 0 0 1 0 2 1 3 0
96347104  7.3 200000 89 98 500 3100 201900 121 0 0 0 0 0 0 2 1 3 8
211593228 6.5 190000 62 81 900 600 201900 169 0 0 0 0 0 0 1 1 3 2
31523726  7.4 110000 78 84 1100 800 201900 152 0 0 0 0 0 0 1 1 3 2
280540492 7.0 280000 90 93 400 500 201900 132 0 0 0 0 0 1 2 1 2 3
;
run;

/*#2 Model - Stepwise selection with AIC */
proc glmselect data=WORK.MOVIE_JOIN2
        plots=(criterionpanel);
    model Domestic_Box_Office=thtr_rel_month2 runtime2 best_pic_nom2
        best_pic_win2 best_actor_win2 best_dir_win2 mpaa_ratings2 critics_rating2
        imdb_num_votes critics_score audience_score audience_rating2 top200_box2
        best_actress_win2 thtr_rel_year2 imdb_rating thtr_rel_day2 /
        showpvalues selection=stepwise(select=aic);
    title '#2 Model - Stepwise AIC selection';
run;

/*#3 Model - Reduced variable set, Stepwise AIC */
proc glmselect data=WORK.MOVIE_JOIN2
        plots=(criterionpanel);
    model Domestic_Box_Office=thtr_rel_month2 runtime2 best_pic_nom2
        best_pic_win2 best_actor_win2 best_dir_win2 mpaa_ratings2 critics_rating2
        imdb_num_votes critics_score top200_box2 audience_score /
        showpvalues selection=stepwise(select=aic);
    title 'Model 3 - Statistically insignificant variables removed';
    title2 'Selected BEST Model';
run;

/*Model 5 - Backwards Selection */
proc glmselect data=WORK.MOVIE_JOIN2
        plots=(criterionpanel);
    model Domestic_Box_Office=audience_score thtr_rel_month2 runtime2
        best_pic_nom2 best_pic_win2 best_actor_win2 best_dir_win2 top200_box2
        audience_rating2 mpaa_ratings2 genre2 imdb_num_votes critics_score
        imdb_rating thtr_rel_day2 thtr_rel_year2 best_actress_win2 critics_rating2 /
        showpvalues selection=backward(select=aic);
    title 'Model 5 - Backwards Selection Process';
run;
