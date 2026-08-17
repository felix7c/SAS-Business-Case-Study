/* Adapted from the source repo's SAS/autoexec.sas: same libname shape
   (raw/staging/detail/marts/excepts/shared) pointed at "." instead of the
   Windows &root path the source script expects. */
options obs=100; /* cap input rows for the captured run */

libname raw ".";
libname staging ".";
libname detail ".";
libname marts ".";
libname excepts ".";
libname shared ".";

options nodate missing="";

title;
footnote;
