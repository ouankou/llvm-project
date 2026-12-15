! RUN: bbc -sentinel-test=$ --pft-test %s -o - 2>&1 | FileCheck %s --check-prefixes=CHECK,OMP,NOACC,NOCUF
! RUN: bbc -sentinel-test=@acc --pft-test %s -o - 2>&1 | FileCheck %s --check-prefixes=CHECK,NOOMP,ACC,NOCUF
! RUN: bbc -sentinel-test=@cuf --pft-test %s -o - 2>&1 | FileCheck %s --check-prefixes=CHECK,NOOMP,NOACC,CUF
! RUN: bbc --pft-test %s -o - 2>&1 | FileCheck %s --check-prefixes=CHECK,NOOMP,NOACC,NOCUF

! A free form source line can be continued onto a conditional compilation
! line whose sentinel is registered as an additional compiler directive
! sentinel, even when OpenMP, OpenACC, and CUDA are not enabled.  When the
! sentinel is not registered, the conditional line is a comment.

! CHECK-LABEL: Subroutine omp
! OMP: CallStmt: call omp_sub(a, b)
! NOOMP: CallStmt: call omp_sub(b)
subroutine omp(a, b)
  integer a, b
  call omp_sub( &
!$ a, &
  b)
end

! CHECK-LABEL: Subroutine acc
! ACC: CallStmt: call acc_sub(a, b)
! NOACC: CallStmt: call acc_sub(b)
subroutine acc(a, b)
  integer a, b
  call acc_sub( &
!@acc a, &
  b)
end

! CHECK-LABEL: Subroutine cuf
! CUF: CallStmt: call cuf_sub(a, b)
! NOCUF: CallStmt: call cuf_sub(b)
subroutine cuf(a, b)
  integer a, b
  call cuf_sub( &
!@cuf a, &
  b)
end
