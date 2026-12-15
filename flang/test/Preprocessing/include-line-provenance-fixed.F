! RUN: %flang_fc1 -fdebug-dump-provenance %s 2>&1 | FileCheck %s
! An INCLUDE line that results from macro expansion is replaced through the
! end of its source line.  The blanks that pad a Hollerith literal are not
! source text, and a multi-byte character in one is located at its first
! byte.
#define INC include "include-line-provenance.h"
      subroutine s
      INC,4HX
      INC,4Hé
      end

!CHECK: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (13 bytes)
!CHECK: include-line-provenance.h replaces [{{[0-9]+}}..{{[0-9]+}}] (14 bytes)
