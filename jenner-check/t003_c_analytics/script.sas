/* Adapted from BUSINESS_CASE_STUDY_FC - edited/SAS/Programs/C_Analytics.sas
   (felix7c/SAS-Business-Case-Study). The two %Means_Transposed calls, the
   interests_freq / interests_freq_gender relabelling data steps, the
   bookings_made age-band join, and the descending sort-by-count blocks are
   unchanged from the source. C_Analytics.sas normally consumes
   detail.households_detail and staging.bookings built earlier in the
   pipeline by A_Importing.sas/B_Data.sas; here those two inputs are
   rebuilt in-bundle from small inline samples with the same columns
   (customer_id/dob/pri_householder/the 14 interest-boolean flags for
   households_detail; customer_id/departure_date for bookings), and the
   Windows &sas_root paths / proc printto log-redirection were dropped
   since this bundle is self-contained. */

data detail.households_detail;
  length Gender $10;
  format DOB date9.;
  input customer_id dob : date9. gender $ pri_householder
        Mountaineering water_sports Sightseeing Cycling Climbing Dancing Hiking
        Skiing Snowboarding white_water_rafting scuba_diving Yoga mountain_biking trail_walking;
  label water_sports='Water Sports' white_water_rafting='White Water Rafting'
        scuba_diving='Scuba Diving' mountain_biking='Mountain Biking' trail_walking='Trail Walking';
datalines;
943 . M 1 1 0 0 0 0 0 0 0 0 0 0 0 0 0
981 01JAN1985 F 1 0 0 0 0 0 1 0 0 0 0 0 0 0 0
992 01JAN1975 F 1 0 1 0 0 0 0 0 0 0 0 0 0 0 0
1020 01JAN1965 . 1 0 0 0 0 0 0 1 0 0 0 0 0 0 0
1044 01JAN1955 M 1 0 0 0 1 0 1 0 0 0 0 0 0 0 0
1051 01JAN1945 F 1 0 0 0 0 0 0 0 0 0 0 0 0 0 1
1067 30JUL1965 M 1 0 0 0 0 1 0 1 0 0 0 0 0 0 0
;
run;

data staging.bookings;
  format departure_date date9.;
  input customer_id departure_date : date9.;
datalines;
943 03SEP2015
981 03SEP2015
992 19APR2015
1020 16AUG2015
1044 16JAN2015
1051 12FEB2015
;
run;

*Create proc means and transpose it;
%Means_Transposed(detail.households_detail,) *second arg left as blank as not classifying by any variable;

*setting correct interest names, as not all have labels;
data marts.interests_freq (label="Interests Frequency Counts" drop=_label_ _name_);
  retain Interest; *so interest comes first;
  set work.interests_freq__t (rename=(col1=Count)) ;
  if missing(_label_)=0 then Interest= _label_;
  else Interest=_name_;
run;


*Age Band freq counts stuff (for those who have made a booking);
*create bookings_made dataset;
proc sql noprint;
  create table work.bookings_made as
  select h.*, b.departure_date
  from detail.households_detail h inner join staging.bookings b
    on h.customer_id=b.customer_id
  where h.customer_id in
    (select customer_id from staging.bookings)  and pri_householder
  order by h.customer_id;
quit;

*Create the age format;
proc format library=shared;
  value age_fmt 0-17='Under 18'
  				 18-24='18-24'
				 25-34='25-34'
				 35-44='35-44'
				 45-54='45-54'
				 55-64='55-64'
				 65-high='65+'
				 .= 'Missing'
				 other='Not Recognised';
run;

*apply age format and save bookings_made;
data work.bookings_made_age (label="Bookings Made Dataset" );
  set work.bookings_made;
  if missing(dob)=0 and missing(departure_date)=0 then Age= floor(yrdif(DOB,departure_date,'ACT/ACT')); *sets value for age variable (rounded down using floor, but ACT/ACT  for accurate age);
  format Age age_fmt.;
run;

*Create proc means and transpose it;
%Means_Transposed(work.bookings_made_age, age)

*setting correct interest names, as not all have labels;
data marts.interests_freq_age (label="Interests Frequency Counts By Age"
                               drop=_label_ _name_ rename=(col1=Missing col2=a25_34 col3=a35_44 col4=a45_54 col5=a55_64 col6=a65_plus) );
  retain Interest; *so interest comes first;
  set work.interests_freq_age_t ;
  if missing(_label_)=0 then Interest= _label_;
  else Interest=_name_;
  label col2='25-34' col3='35-44' col4='45-54'col5='55-64' col6='65+';
  if _n_=1 then delete; *deletes first row which is just age;
run;


*Getting interest frequency by gender and transposing;
%Means_Transposed(detail.households_detail, Gender)

*Setting correct interest names, as not all have labels;
data marts.interests_freq_gender (label="Interests Frequency Counts By Gender"  drop=_label_ _name_);
  retain Interest; *so interest comes first;
  set work.interests_freq_gender_t (rename=(col1=Count col2=Count_F col3=Count_M)) ;
  if missing(_label_)=0 then Interest= _label_;
  else Interest=_name_;
  label count='Count' count_f='Count' count_m='Count';
run;

*sort descending by gender (so can keep only top 5 obs for that col, drop other cols);
proc sort data=marts.interests_freq_gender out=work.interests_freq_gender_f;
  by descending count_f;
run;

proc sort data=marts.interests_freq_gender out=work.interests_freq_gender_m;
  by descending count_m;
run;

proc print data=marts.interests_freq label;
run;

proc print data=marts.interests_freq_age label;
run;

proc print data=marts.interests_freq_gender label;
run;
