/* Adapted from the source repo's SAS/autoexec.sas: same libname/filename/
   options shape, pointed at this bundle's own folders instead of the
   Windows &root path the source script expects. */
options obs=100; /* cap input rows for the captured run */

libname raw ".";

%macro ODS_PDF_Contents(dataset);
%if %sysfunc(exist(raw.&dataset.,data)) %then %do;
  title3 "&dataset. Dataset";
  ods results=off;
  proc contents data=raw.&dataset.;
  run;
  title3;
%end;
%else %put ERROR: specified dataset name does not exist;
%mend;

options nodate missing="";

title;
footnote;
