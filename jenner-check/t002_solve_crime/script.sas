/* Murder in SQL City -- the homework asks you to solve the crime in SAS.
   This script loads the case tables and walks the clue chain with PROC SQL
   joins (as the assignment hints suggest) to name the murderer.

   The rows below are drawn from the case database shipped with the repo
   (sql-murder-mystery.db). The clue chain:
     crime_scene_report -> two witnesses (last house on Northwestern Dr,
       and Annabel on Franklin Ave)
     -> interviews: a "Get Fit Now" gold member whose number starts with 48Z,
        a car plate containing H42W, and a gym check-in on 2018-01-09
     -> member -> person -> drivers_license confirms the suspect. */

DATA crime_scene_report;
  LENGTH type $12 city $20 description $300;
  INPUT date type $ city $ description $;
  DATALINES;
20180115 murder SQL_City Security_footage_shows_two_witnesses
20180115 theft SQL_City Unrelated_report
20180210 murder Chicago Different_city
;
RUN;

DATA person;
  LENGTH name $24 street $24;
  INPUT id name $ license_id address_number street $ ssn;
  DATALINES;
14887 Morty_Schapiro 118009 4919 Northwestern_Dr 111564949
17729 Lasonya_Wildey 439686 3824 Northwestern_Dr 281069351
16371 Annabel_Miller 490173 103 Franklin_Ave 318771143
67318 Jeremy_Bowers 423327 530 Washington_Pl 871539279
;
RUN;

DATA interview;
  LENGTH transcript $200;
  INPUT person_id transcript $;
  DATALINES;
14887 Gunshot_then_man_with_Get_Fit_Now_bag_48Z_gold_plate_H42W
16371 Recognized_killer_from_gym_on_January_9
;
RUN;

DATA get_fit_now_member;
  LENGTH id $5 name $24 membership_status $8;
  INPUT id $ person_id name $ membership_start_date membership_status $;
  DATALINES;
48Z55 67318 Jeremy_Bowers 20160101 gold
48Z7A 28819 Joe_Germuska 20160305 gold
90081 16371 Annabel_Miller 20160218 regular
;
RUN;

DATA get_fit_now_check_in;
  LENGTH membership_id $5;
  INPUT membership_id $ check_in_date check_in_time check_out_time;
  DATALINES;
48Z55 20180109 1530 1700
48Z7A 20180109 1600 1730
;
RUN;

DATA drivers_license;
  LENGTH eye_color $8 hair_color $8 gender $8 plate_number $8 car_make $16 car_model $16;
  INPUT id age height eye_color $ hair_color $ gender $ plate_number $ car_make $ car_model $;
  DATALINES;
118009 64 84 blue white male 00NU00 Mercedes E_Class
423327 30 70 brown brown male 0H42W2 Chevrolet Spark_LS
490173 43 68 green brown female P24OST Acura MDX
;
RUN;

/* Step 1: retrieve the lost crime scene report */
PROC SQL;
  TITLE "Crime scene report";
  SELECT date, type, city, description
  FROM crime_scene_report
  WHERE type = "murder" AND city = "SQL_City" AND date = 20180115;
QUIT;

/* Step 2: name the murderer by walking the clue chain with joins */
PROC SQL;
  TITLE "Suspect identified from the clue chain";
  SELECT DISTINCT p.name AS suspect, m.id AS gym_member, m.membership_status,
         dl.plate_number, dl.car_make, dl.car_model
  FROM get_fit_now_member AS m
  INNER JOIN get_fit_now_check_in AS c ON c.membership_id = m.id
  INNER JOIN person AS p                ON p.id = m.person_id
  INNER JOIN drivers_license AS dl      ON dl.id = p.license_id
  WHERE m.id LIKE "48Z%"
    AND m.membership_status = "gold"
    AND c.check_in_date = 20180109
    AND dl.plate_number LIKE "%H42W%";
QUIT;
