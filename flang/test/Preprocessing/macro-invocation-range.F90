! RUN: not %flang_fc1 -fsyntax-only %s 2>&1 | FileCheck --strict-whitespace %s
! RUN: %flang_fc1 -fdebug-dump-provenance %s 2>&1 | FileCheck --check-prefix=PROV %s
! A message about the expansion of a function-like macro locates the whole
! invocation, through its closing parenthesis, including blanks within it,
! like the non-breaking space after the last F(.
#define F(x) (x+.true.)
#define FUNC(x) (x+.true.)
#define ALIAS FUNC
integer :: a, b, x
x = F(a) + b
x = F(  a  ) + b
x = ALIAS(a) + b
x = F( a) + b
end

!CHECK: error: Operands of + must be numeric; have INTEGER(4) and LOGICAL(4)
!CHECK-NEXT: {{^}}  x = F(a) + b{{$}}
!CHECK-NEXT: {{^}}      ^^^^{{$}}
!CHECK: error: Operands of + must be numeric; have INTEGER(4) and LOGICAL(4)
!CHECK-NEXT: {{^}}  x = F(  a  ) + b{{$}}
!CHECK-NEXT: {{^}}      ^^^^^^^^{{$}}
! The name FUNC comes from the definition of ALIAS, not from the line of the
! invocation, so the range does not extend from there to the arguments.
!CHECK: error: Operands of + must be numeric; have INTEGER(4) and LOGICAL(4)
!CHECK-NEXT: {{^}}  #define ALIAS FUNC{{$}}
!CHECK-NEXT: {{^}}                ^^^^{{$}}

!PROV: -> macro (a+.true.) replaces [{{[0-9]+}}..{{[0-9]+}}] (4 bytes)
!PROV-NEXT: -> macro (a+.true.) replaces [{{[0-9]+}}..{{[0-9]+}}] (8 bytes)
!PROV: -> macro (a+.true.) replaces [{{[0-9]+}}..{{[0-9]+}}] (6 bytes)
