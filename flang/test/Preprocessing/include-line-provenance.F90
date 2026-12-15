! RUN: %flang_fc1 -fsyntax-only -fopenmp %s 2>&1 | FileCheck --strict-whitespace %s
! RUN: %flang_fc1 -fdebug-dump-provenance -fopenmp %s 2>&1 | FileCheck --check-prefix=PROV %s
! An INCLUDE line that results from macro expansion, or that is an OpenMP
! conditional compilation line, is located at its own source line, and the
! included file replaces that line.
#define INC include "include-line-provenance.h"
#define INCX include "include-line-provenance.h" x
#define HEADER "include-line-provenance.h"
subroutine s1
INC
end
subroutine s2
!$ include "include-line-provenance.h"
end
subroutine s3
INCX
end
subroutine s4
INC x
end
subroutine s5
#if 1
include HEADER
#endif
end
subroutine s6
include HEA&
&DER
end
subroutine s7
INC !$ kept comment
end
#define INCC include "include-line-provenance.h" ! generated comment
subroutine s8
INCC !$ kept comment
end
#define GET(x) include "include-line-provenance.h"
subroutine s9
GET(1e2)
GET(1_4)
end
#define MID abc
subroutine s10
GET("a&
&MID&
&!b")
end

!CHECK: include-line-provenance.F90:19:5: warning: excess characters after path name
!CHECK-NEXT: {{^}}  INC x{{$}}
!CHECK-NEXT: {{^}}      ^{{$}}
!CHECK: include-line-provenance.F90:10:1: warning: included here
!CHECK-NEXT: {{^}}  INC{{$}}
!CHECK-NEXT: {{^}}  ^^^{{$}}
!CHECK: include-line-provenance.F90:13:1: warning: included here
!CHECK-NEXT: {{^}}  !$ include "include-line-provenance.h"{{$}}
!CHECK-NEXT: {{^}}  ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^{{$}}
!CHECK: include-line-provenance.F90:16:1: warning: excess characters after path name
!CHECK: that expanded to:
!CHECK-NEXT: {{^}}  include "include-line-provenance.h" x{{$}}
!CHECK-NEXT: {{^}}                                      ^{{$}}
!CHECK: include-line-provenance.F90:16:1: warning: included here
!CHECK-NEXT: {{^}}  INCX{{$}}
!CHECK: include-line-provenance.F90:19:1: warning: included here
!CHECK-NEXT: {{^}}  INC x{{$}}
!CHECK-NEXT: {{^}}  ^^^^^{{$}}
!CHECK: include-line-provenance.F90:23:1: warning: included here
!CHECK-NEXT: {{^}}  include HEADER{{$}}
!CHECK-NEXT: {{^}}  ^^^^^^^^^^^^^^{{$}}
!CHECK: include-line-provenance.F90:27:1: warning: included here
!CHECK-NEXT: {{^}}  include HEA&{{$}}

!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (3 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (38 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (4 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (5 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (14 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (17 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (19 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (20 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (8 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (8 bytes)
!PROV: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (19 bytes)
