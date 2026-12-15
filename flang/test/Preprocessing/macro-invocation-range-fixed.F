! RUN: not %flang_fc1 -fsyntax-only %s 2>&1 | FileCheck --strict-whitespace %s
! RUN: %flang_fc1 -fdebug-dump-provenance %s 2>&1 | FileCheck --check-prefix=PROV %s
! In fixed form, the blanks within a token are also part of the range of a
! macro invocation.
#define F(x) (x+.true.)
      integer x
      x = F(1 2)
      end

!CHECK: error: Operands of + must be numeric; have INTEGER(4) and LOGICAL(4)
!CHECK-NEXT: {{^}}        x = F(1 2){{$}}
!CHECK-NEXT: {{^}}            ^^^^^^{{$}}

!PROV: -> macro (12+.true.) replaces [{{[0-9]+}}..{{[0-9]+}}] (6 bytes)
