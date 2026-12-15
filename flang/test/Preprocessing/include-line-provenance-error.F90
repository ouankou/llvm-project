! RUN: not %flang_fc1 -fsyntax-only %s 2>&1 | FileCheck --strict-whitespace %s
! A malformed path in an INCLUDE line that results from macro expansion is
! located at the path in the expansion.
#define INC include "include-line-provenance.h
INC
end

!CHECK: include-line-provenance-error.F90:5:1: error: malformed path name string
!CHECK: that expanded to:
!CHECK-NEXT: {{^}}  include "include-line-provenance.h
!CHECK-NEXT: {{^}}          ^{{$}}
