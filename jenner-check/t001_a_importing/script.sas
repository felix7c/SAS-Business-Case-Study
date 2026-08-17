/* Adapted from BUSINESS_CASE_STUDY_FC - edited/SAS/Programs/A_Importing.sas
   (felix7c/SAS-Business-Case-Study). The informat/format/input/label blocks
   for each of the four raw imports are unchanged from the source; the source
   read them with INFILE from four separate files under &data_location (a
   Windows path set in autoexec.sas) — here the same four column layouts are
   fed via inline DATALINES/CARDS instead, since a self-contained bundle
   can't ship sibling data files. The proc printto log-redirection was
   dropped so the log surfaces normally, and the ODS PDF report was pointed
   at a relative Report/ folder. */

*HOUSEHOLDS;
data raw.households (label="Households Dataset");
  infile datalines
  delimiter = ","
  missover
  dsd
  firstobs=1;

  informat
  Customer_Id 15.
  Family_Name $40.
  Forename  $40.
  Title $15.
  Gender $10.
  DOB ANYDTDTE9.
  Loyalty_Id $15.
  Address_1 $150.
  Address_2 $60.
  Address_3 $40.
  Address_4 $40.
  Postcode $8.
  Email1 $60.
  Contact_Preference $15.
  Interests $15.
  Customer_StartDate ANYDTDTE9.
  Contact_Date ANYDTDTE9.; *ANYDTDTE9. - should be able to import date regardless of format;

  format
  Customer_Id 15.
  Family_Name $40.
  Forename  $40.
  Title $15.
  Gender $10.
  DOB date9.
  Loyalty_Id $15.
  Address_1 $150.
  Address_2 $60.
  Address_3 $40.
  Address_4 $40.
  Postcode $8.
  Email1 $60.
  Contact_Preference $15.
  Interests $15.
  Customer_StartDate date9.
  Contact_Date date9.;

  input
  Customer_Id
  Family_Name $
  Forename  $
  Title $
  Gender $
  DOB
  Loyalty_Id $
  Address_1 $
  Address_2 $
  Address_3 $
  Address_4 $
  Postcode $
  Email1 $
  Contact_Preference $
  Interests $
  Customer_StartDate
  Contact_Date  ;

  label
  Customer_Id ='Customer Identification'
  Family_Name=  'Family Name'
  DOB ='Date of Birth'
  Loyalty_Id = 'Loyalty Identification'
  Address_1 = 'Address1'
  Address_2 = 'Address2'
  Address_3 = 'Address3'
  Address_4 = 'Address4'
  Email1 = 'Email Address'
  Contact_Preference = 'Customers Contact Preference'
  Interests = 'Customer Interests'
  Customer_StartDate= 'Customer Enrolment Date'
  Contact_Date=  'Date Customer Last Contacted';
datalines;
943,Mountford,Nico,Mr,M,18JAN1957,L167091,120 Chaucer Way,Northwich,Cheshire,England,CW9 6DS,nico.mountford@sascasestudy.com,DNM,ABC,23MAR2002,10NOV2014
981,Swinburn,Paris,Miss,F,10APR1956,,137 Rose Cottages,Birmingham,West Midlands,England,B29 6SE,paris.swinburn@sascasestudy.com,Post,F,03JAN2000,05AUG2013
992,Frere,Allison,Mrs,F,13SEP1961,,39 Clarence Clump,Oldham,Lancashire,England,OL6 0ZN,allison.frere@sascasestudy.com,E-Mail,F,01APR2005,08JUL2014
1020,Ghey,,,,08OCT1945,,98 Coltart Rd,Redruth,Cornwall,England,TR15 2DH,rachel.ghey@sascasestudy.com,E-Mail,T,25JUL1990,26OCT2014
1044,Hancock,Freddie,Mr,M,02FEB1970,L109714,4 Mill Lane,Preston,Lancashire,England,PR1 2AB,freddie.hancock@sascasestudy.com,Post,DJ,12JUN2011,01JAN2015
1051,Okafor,Grace,Mrs,F,19MAY1980,,22 Elm Grove,Leeds,Yorkshire,England,LS1 4HT,grace.okafor@sascasestudy.com,E-Mail,BN,04FEB2013,15MAR2015
1067,Petrov,Ivan,Mr,M,30JUL1965,,8 Riverside Close,Bristol,Avon,England,BS1 5TT,ivan.petrov@sascasestudy.com,Unknown,HJ,10SEP2008,20DEC2014
;
run;


*BOOKINGS;
data raw.bookings  (label="Bookings Dataset");
  infile datalines
  delimiter = ","
  missover
  dsd
  firstobs=1;

  informat
  family_name $60.
  brochure_code $6.
  room_type $20.
  booking_id 12.
  customer_id 12.
  booked_date ANYDTDTE9.
  departure_date ANYDTDTE9.
  duration 5.
  pax 8.
  insurance_code 1.
  holiday_cost 12.2
  destination_code $6.;

  format
  family_name $60.
  brochure_code $6.
  room_type $20.
  booking_id 12.
  customer_id 12.
  booked_date date9.
  departure_date date9.
  duration 5.
  pax 8.
  insurance_code 1.
  holiday_cost 12.2
  destination_code $6.;

  input
  family_name $
  brochure_code $
  room_type $
  booking_id
  customer_id
  booked_date
  departure_date
  duration
  pax
  insurance_code
  holiday_cost
  destination_code $;

  label
  family_name = 'Family Name'
  brochure_code = 'Brochure of Destination'
  room_type = 'Room Type'
  booking_id = 'Booking ID'
  customer_id = 'Customer ID'
  booked_date = 'Date Customer Booked Holiday'
  departure_date = 'Holiday Departure Date'
  duration = 'Number of Nights'
  pax = 'Number of Passengers'
  insurance_code = 'Customer Added Insurance'
  holiday_cost = 'Total Cost of Holiday'
  destination_code = 'Destination Code';
datalines;
Swinburn,O,Double,100026,981,15AUG2012,03SEP2012,7,2,0,1342.44,BC
Frere,V,Family,100041,992,20JUL2013,19APR2014,7,5,1,2114.92,CN
Ghey,M,Family,100054,1020,02NOV2012,16AUG2013,7,4,1,2675.90,AA
Hancock,F,Double,100072,1044,14DEC2013,16JAN2014,7,2,0,1696.14,AB
Okafor,V,Tripple,100088,1051,05JAN2014,12FEB2015,10,3,1,3220.00,AC
Petrov,O,Single,100095,1067,22MAR2014,30JUN2014,5,1,0,810.50,AE
;
run;


*DESTINATIONS;
data raw.destinations (label="Destinations Dataset");
  infile datalines
  delimiter = ","
  missover
  dsd
  firstobs=1;

  informat
  CODE $4.
  DESCRIPTION $60.;

  format
  CODE $4.
  DESCRIPTION $60.;

  input
  CODE $
  DESCRIPTION $;
datalines;
AA,Tasmania
AB,Adelboden
AC,Cycle The Cape
AE,Aegean Coast
BC,Big Cove
CN,Coastal Norway
;
run;


*LOYALTY;
data raw.loyalty (label="Loyalty Dataset");
  infile datalines
  delimiter='09'x
  dsd
  missover
  firstobs=1;

  informat
  Account_Id 15.
  Loyalty_Id $15.
  Invested_Date ANYDTDTE9.
  Initial_Value 12.2
  Investor_Type $15.
  Current_Value 12.2;

  format
  Account_Id 15.
  Loyalty_Id $15.
  Invested_Date date9.
  Initial_Value 12.2
  Investor_Type $15.
  Current_Value 12.2;

  input
  Account_Id
  Loyalty_Id $
  Invested_Date
  Initial_Value
  Investor_Type $
  Current_Value;

  label
  Account_Id = 'Loyalty Identification'
  Loyalty_Id = 'Customer Account Number'
  Invested_Date = 'Investment Date'
  Initial_Value = 'Initial Share Value'
  Investor_Type = 'Type of Investor'
  Current_Value = 'Current Share Value';
datalines;
000003	L167091	04FEB1970	200	Deceased	4600
000005	L139768	03MAY1970	100	Individual	2300
000006	L109714	13JAN1971	200	Deceased	4600
;
run;


*Report of assumptions, proc contents etc - matches source's use of the ODS_PDF_Contents macro;
ods pdf file="Report/A_Report.pdf" style=Pearl;
  title2 "Document of Assumptions/Issues:";
  ods pdf text="This bundle mirrors A_Importing.sas from the source repo, with the four CSV/DAT inputs replaced by small inline samples of the same shape.";
  title2;

  ods pdf startpage=now;

  %ODS_PDF_Contents(Households)
  %ODS_PDF_Contents(Bookings)
  %ODS_PDF_Contents(Destinations)
  %ODS_PDF_Contents(Loyalty)

ods pdf close;

proc print data=raw.households label;
run;

proc print data=raw.bookings label;
run;
