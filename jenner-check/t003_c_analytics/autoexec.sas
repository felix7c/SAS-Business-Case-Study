/* Adapted from the source repo's SAS/autoexec.sas: same libname shape
   pointed at "." instead of the Windows &root path the source script
   expects, plus the Means_Transposed macro (normally autoloaded from
   SAS/Macros/Means_Transposed.sas via sasautos) inlined so this bundle
   is self-contained. */
options obs=100; /* cap input rows for the captured run */

libname detail ".";
libname staging ".";
libname marts ".";
libname shared ".";

options nodate missing="";

title;
footnote;

%macro Means_Transposed(dataset_in,class_var);
%if %sysfunc(exist(&dataset_in.,data)) %then %do;
  *Frequency count for each interest;
  proc means data=&dataset_in.  noprint nway missing;
    class &class_var.;
    var Mountaineering water_sports Sightseeing Cycling Climbing Dancing Hiking Skiing Snowboarding white_water_rafting scuba_diving Yoga mountain_biking trail_walking;
     output out= work.interests_freq_&class_var. (drop=_type_ _freq_) sum=;
  run;

  *Transpose this so easier to read;
  proc transpose data=work.interests_freq_&class_var. out=work.interests_freq_&class_var._t;
  run;
%end;
%else put ERROR: specified dataset name does not exist;

%mend;
