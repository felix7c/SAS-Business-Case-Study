/* Caller for SAS/Macros/ODS_PDF_Print.sas (felix7c/SAS-Business-Case-Study).
   The macro body (arg validation via %sysfunc(verify(...)), the
   %sysfunc(exist(&lib..&dataset.,data)) guard, and the titled PROC PRINT
   with an OBS= cap) is unchanged from the source. The repo has no caller
   for this macro outside the case study's own B_Data.sas report block, so
   this bundle exercises it directly against a small mart-shaped dataset
   built in-bundle. */

data marts.contact_email;
  length family_name $40 email1 $60 contact_preference $15;
  input customer_id family_name $ email1 $ contact_preference $;
datalines;
981 Swinburn paris.swinburn@sascasestudy.com E-Mail
992 Frere allison.frere@sascasestudy.com E-Mail
1020 Ghey rachel.ghey@sascasestudy.com E-Mail
1051 Okafor grace.okafor@sascasestudy.com E-Mail
;
run;

ods pdf file="Report/D_Report.pdf" style=Pearl;
  %ODS_PDF_Print(marts, contact_email, 3)
ods pdf close;
