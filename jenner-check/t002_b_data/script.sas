/* Adapted from BUSINESS_CASE_STUDY_FC - edited/SAS/Programs/B_Data.sas
   (felix7c/SAS-Business-Case-Study). The derivation logic below - gender/
   title inference, the Greeting/address+postcode household key, the
   Household_ID/pri_householder retain-and-first. pass, the contact-
   preference split into post/email/exceptions, the interests-code-to-
   boolean block, the destination CNTLIN format, and the 6-week deposit/
   balance split - is unchanged from the source. Only the inputs differ:
   the source's B_Data.sas reads raw.* datasets built earlier in the
   pipeline by A_Importing.sas; here those raw.* datasets are built
   in-bundle from small inline samples of the same column shape, and
   the proc printto log-redirection / Windows &sas_root paths were
   dropped since this bundle is self-contained. */

data raw.households;
  length Customer_Id 8 Family_Name $40 Forename $40 Title $15 Gender $10
         DOB 8 Loyalty_Id $15 Address_1 $150 Address_2 $60 Address_3 $40
         Address_4 $40 Postcode $8 Email1 $60 Contact_Preference $15
         Interests $15 Customer_StartDate 8 Contact_Date 8;
  format DOB Customer_StartDate Contact_Date date9.;
  infile datalines dsd missover delimiter=',';
  input Customer_Id Family_Name $ Forename $ Title $ Gender $ DOB : anydtdte9.
        Loyalty_Id $ Address_1 $ Address_2 $ Address_3 $ Address_4 $ Postcode $
        Email1 $ Contact_Preference $ Interests $ Customer_StartDate : anydtdte9.
        Contact_Date : anydtdte9.;
datalines;
943,Mountford,Nico,Mr,M,18JAN1957,L167091,120 Chaucer Way,Northwich,Cheshire,England,CW9 6DS,nico.mountford@sascasestudy.com,DNM,ABC,23MAR2002,10NOV2014
981,Swinburn,Paris,,,10APR1956,,137 Rose Cottages,Birmingham,West Midlands,England,B29 6SE,paris.swinburn@sascasestudy.com,Post,F,03JAN2000,05AUG2013
992,Frere,Allison,Mrs,F,13SEP1961,,39 Clarence Clump,Oldham,Lancashire,England,OL6 0ZN,allison.frere@sascasestudy.com,E-Mail,F,01APR2005,08JUL2014
1020,Ghey,Rachel,Mrs,F,08OCT1945,,98 Coltart Rd,Redruth,Cornwall,England,TR15 2DH,rachel.ghey@sascasestudy.com,E-Mail,T,25JUL1990,26OCT2014
1021,Ghey,Peter,Mr,M,03MAR1943,,98 Coltart Rd,Redruth,Cornwall,England,TR15 2DH,peter.ghey@sascasestudy.com,E-Mail,BJ,25JUL1990,26OCT2014
1044,Hancock,Freddie,Mr,M,02FEB1970,L109714,4 Mill Lane,Preston,Lancashire,England,PR1 2AB,freddie.hancock@sascasestudy.com,Post,DJ,12JUN2011,01JAN2015
1051,Okafor,Grace,Mrs,F,19MAY1980,,22 Elm Grove,Leeds,Yorkshire,England,LS1 4HT,grace.okafor@sascasestudy.com,E-Mail,BN,04FEB2013,15MAR2015
1067,Petrov,Ivan,Mr,M,30JUL1965,,8 Riverside Close,Bristol,Avon,England,BS1 5TT,ivan.petrov@sascasestudy.com,DNM,HJ,10SEP2008,20DEC2014
;
run;

data raw.bookings;
  length family_name $60 brochure_code $6 room_type $20 booking_id 8 customer_id 8
         booked_date 8 departure_date 8 duration 8 pax 8 insurance_code 8
         holiday_cost 8 destination_code $6;
  format booked_date departure_date date9.;
  infile datalines dsd missover delimiter=',';
  input family_name $ brochure_code $ room_type $ booking_id customer_id
        booked_date : anydtdte9. departure_date : anydtdte9. duration pax
        insurance_code holiday_cost destination_code $;
datalines;
Swinburn,O,Double,100026,981,15AUG2012,03SEP2012,7,2,0,1342.44,BC
Ghey,M,Family,100054,1020,02NOV2012,16AUG2013,7,4,1,2675.90,AA
Ghey,M,Family,100055,1020,10JAN2014,20FEB2014,7,4,1,2800.00,AB
Hancock,F,Double,100072,1044,14DEC2013,16JAN2014,7,2,0,1696.14,AB
;
run;

data raw.destinations;
  length code $4 description $60;
  infile datalines dsd missover delimiter=',';
  input code $ description $;
datalines;
AA,Tasmania
AB,Adelboden
BC,Big Cove
;
run;

data raw.loyalty;
  length Loyalty_Id $15 Investor_Type $15;
  format Invested_Date date9.;
  infile datalines dsd missover delimiter='09'x;
  input Account_Id Loyalty_Id $ Invested_Date : anydtdte9. Initial_Value Investor_Type $ Current_Value;
datalines;
000003	L167091	04FEB1970	200	Deceased	4600
000006	L109714	13JAN1971	200	Deceased	4600
;
run;

data staging.households_detail;
  set raw.households;

  *gender/title/greeting code;
  if missing(gender) and upcase(compress(title,'.'))= 'MR' then gender ='M';
  else if missing(gender) and upcase(compress(title,'.')) in ('MRS','MS','MISS') then gender ='F';

  if missing(title) and upcase(gender)='F' then title = 'Mrs';
  else if missing(title) and upcase(gender)='M' then title = 'Mr';


  if missing(title)=0 and missing(family_name)=0 then
  		Greeting=propcase(catx(' ','Dear',compress(title,'.'),first(forename),family_name));
  else Greeting= 'Dear Customer';

  *concatenate address1 and postcode so they can be used as unique identifiers;
  addr_poscd=upcase(catx(' ',address_1,postcode));

run;


*sort by combination of address_1 and postcode, then other vars used to determine primary householder;
proc sort data=staging.households_detail;
  by addr_poscd gender dob customer_id;
run;


*set unique household identifier;
data staging.households_detail (label="Detailed Households Dataset" drop=addr_poscd) ;
  set staging.households_detail;
  by addr_poscd gender dob customer_id;
  retain Household_ID 0;
  if first.addr_poscd then Household_ID=Household_ID+1;

  *Identify primary householder;
  if first.addr_poscd then pri_householder =1;
  else pri_householder=0;

  label Household_ID= 'Household Identification'
        pri_householder= 'Primary Householder';
run;


*Contact Preference datasets;
data marts.contact_post (keep= customer_id contact_preference greeting address_1 address_2 address_3 address_4 postcode )
     marts.contact_email (keep= customer_id contact_preference greeting email1)
     excepts.contact_unknown;
  set staging.households_detail(keep= customer_id contact_preference greeting address_1 address_2 address_3 address_4 postcode email1);
  if upcase(compress(contact_preference,,'ak')) = 'POST' then output marts.contact_post;
  else if upcase(compress(contact_preference,,'ak')) = 'EMAIL' then output marts.contact_email; *'ak' modifier only keeps characters;
  else if upcase(compress(contact_preference,,'ak')) ne 'DNM' then output excepts.contact_unknown;
  *so if unknown value entered in contact_preference, will be sent to exceptions;
run;


*Saving peoples interests as booleans;
data detail.households_detail (label="Detailed Households Dataset with Interests" ) ;
  set staging.households_detail;

  if findw(upcase(interests),'A')>0  or findw(upcase(interests),'K')>0 or findw(upcase(interests),'L')>0 then Mountaineering=1;
  else Mountaineering=0;
  if findw(upcase(interests),'B')>0 then water_sports=1;
  else water_sports=0;
  if findw(upcase(interests),'C')>0 or findw(upcase(interests),'X')>0 then Sightseeing=1;
  else Sightseeing=0;
  if findw(upcase(interests),'D')>0 then Cycling=1;
  else Cycling=0;
  if findw(upcase(interests),'E')>0 then Climbing=1;
  else Climbing=0;
  if findw(upcase(interests),'F')>0 or findw(upcase(interests),'W')>0 then Dancing=1;
  else Dancing=0;
  if findw(upcase(interests),'H')>0 or findw(upcase(interests),'G')>0 then Hiking=1;
  else Hiking=0;
  if findw(upcase(interests),'J')>0 then Skiing=1;
  else Skiing=0;
  if findw(upcase(interests),'M')>0 then Snowboarding=1;
  else Snowboarding=0;
  if findw(upcase(interests),'N')>0 then white_water_rafting=1;
  else white_water_rafting=0;
  if findw(upcase(interests),'P')>0 or findw(upcase(interests),'Q')>0 or findw(upcase(interests),'R')>0 then scuba_diving=1;
  else scuba_diving=0;
  if findw(upcase(interests),'S')>0 then Yoga=1;
  else Yoga=0;
  if findw(upcase(interests),'T')>0 or findw(upcase(interests),'U')>0 then mountain_biking=1;
  else mountain_biking=0;
  if findw(upcase(interests),'V')>0 or findw(upcase(interests),'Y')>0 or findw(upcase(interests),'Z')>0 then trail_walking=1;
  else trail_walking=0;

  label water_sports='Water Sports'
  		white_water_rafting='White Water Rafting'
		scuba_diving='Scuba Diving'
		mountain_biking='Mountain Biking'
		trail_walking='Trail Walking'
        ;
run;


*Bookings data;
*creating format dataset;
data shared.destinations_format (label="Destinations Format Dataset" );
  retain fmtname 'dest_fmt' type 'C';
  set raw.destinations (rename=(code=start description=label));
run;

*creating the format from the dataset;
proc format library=shared cntlin=shared.destinations_format;
run;

*apply format to destination code in dataset;
data staging.bookings (label="Bookings Dataset" ) ;
  set raw.bookings;
  format destination_code $dest_fmt.;
run;

*sort by booked_date;
proc sort data=staging.bookings out=work.bookings;
  by booked_date;
run;

*create bookings_deposit and bookings_balance datasets;
data marts.bookings_deposit (label="Bookings Dataset - Over 6 Weeks" ) marts.bookings_balance (label="Bookings Dataset - Within 6 Weeks" drop=deposit balance ) ;
  set work.bookings;
  by booked_date;
  if departure_date - booked_date le 42 then output marts.bookings_balance;
  else do;
    Deposit  = 0.2*holiday_cost;
	Balance  = holiday_cost - Deposit;
	format deposit 12.2 balance 12.2;
	output marts.bookings_deposit;
  end;
run;

*create shareholders dataset;
proc sql noprint;
  create table marts.shareholders (label= "Shareholders Dataset" ) as
  select h.*, l.account_id, l.invested_date, l.initial_value,l.investor_type, l.current_value
  from raw.households h left join raw.loyalty l
  on h.loyalty_id = l.loyalty_id
  where h.loyalty_id is not missing ;
quit;

*create household_only dataset (customers who havent made a booking);
proc sql noprint;
  create table marts.household_only (label="Household Only Dataset" ) as
  select *
  from detail.households_detail
  where customer_id not in
    (select customer_id from staging.bookings);
quit;

proc print data=detail.households_detail label;
run;

proc print data=marts.bookings_deposit label;
run;

proc print data=marts.household_only label;
run;
