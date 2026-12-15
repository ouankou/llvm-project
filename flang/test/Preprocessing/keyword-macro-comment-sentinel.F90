! A keyword macro whose expansion is "!" followed by another keyword macro
! name is classified by expanding that name as well.  The expansion's text is
! not part of the source, so the provenance of that name must come from the
! expansion rather than from its address; a heap layout that placed the
! expansion below the source tripped a CHECK.
!RUN: %flang_fc1 -fdebug-unparse -fopenmp %s 2>&1 | FileCheck %s
!RUN: %flang_fc1 -fdebug-dump-provenance %s 2>&1 | FileCheck %s --check-prefix=PROV
#define OMP_BANG $OMP
#define BANG_OMP !OMP_BANG
#define SELF SELF
#define BANG_SELF !SELF
!CHECK-LABEL: SUBROUTINE s
subroutine s
  !CHECK-NEXT: !$OMP DECLARE TARGET
  BANG_OMP declare target
  BANG_SELF
  !CHECK-NEXT: END SUBROUTINE
end

! The nested SELF replaces the SELF in the expansion "!SELF".
!PROV: {{\[}}[[#BANG:]]..[[#END:]]] (5 bytes) -> macro !SELF replaces
!PROV-NEXT: -> macro SELF replaces {{\[}}[[#BANG+1]]..[[#END]]]
