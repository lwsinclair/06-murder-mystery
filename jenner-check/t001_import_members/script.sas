/* Mirrors import-code.sas: read a Get Fit Now members table with
   PROC IMPORT ... DBMS = CSV (GETNAMES / GUESSINGROWS), exactly as the
   original eight import steps do. The original points each FILENAME at a
   remote URL; here the same table is staged locally first so the import
   step runs self-contained. Rows are taken from the case database shipped
   with the repo (sql-murder-mystery.db). */

filename gfnmem temp;
data _null_;
  file gfnmem;
  put "id,person_id,name,membership_start_date,membership_status";
  put "03487,73490,Lyman Harshbarger,20170529,silver";
  put "06V71,50993,Travis Windly,20170812,gold";
  put "07QP3,15980,Hugh Piascik,20171222,regular";
  put "0862D,62171,Johana Dayer,20170612,gold";
  put "0CR33,62561,Noe Elgart,20170627,gold";
  put "0EY7M,78357,Lisette Husain,20170227,silver";
  put "0F76P,55951,Ezekiel Nurnberger,20171222,regular";
  put "0T622,98782,Sarina Overpeck,20171109,gold";
run;

PROC IMPORT FILE = gfnmem OUT = get_fit_now_member DBMS = CSV REPLACE;
  GETNAMES = YES;
  GUESSINGROWS = 184;
RUN;

PROC PRINT DATA = get_fit_now_member;
  TITLE "Get Fit Now members (imported via PROC IMPORT, DBMS=CSV)";
RUN;

PROC FREQ DATA = get_fit_now_member;
  TABLES membership_status;
  TITLE "Membership status breakdown";
RUN;
