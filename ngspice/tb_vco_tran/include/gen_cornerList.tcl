#!/usr/bin/tclsh

proc combine {paramList} {
  proc combine0 {a b} {
    set c {}
    foreach a_ $a {
      foreach b_ $b {lappend c "${a_},${b_}"}
    }
    return $c
  }

  set l [llength $paramList]
  set c [lindex $paramList [expr $l-1]]
  for {set i 0} {$i < [expr $l-1]} {incr i} {
    set a [lindex $paramList [expr $l-$i-2]]
    set b $c
    set c [combine0 $a $b]   
  }
  
  return $c
}

set paramNames {vdd    temp      corner                   }
set paramList0 {{1.8}  {25}      {tt}                     }
set paramList1 {{1.8}  {-40 125} {ss_ll ss_lh ss_hl ss_hh}}
set paramList2 {{1.8}  {-40 125} {sf_ll sf_lh sf_hl sf_hh}}
set paramList3 {{1.8}  {-40 125} {fs_ll fs_lh fs_hl fs_hh}}
set paramList4 {{1.8}  {-40 125} {ff_ll ff_lh ff_hl ff_hh}}

set c0 [combine $paramList0]
set c1 [combine $paramList1]
set c2 [combine $paramList2]
set c3 [combine $paramList3]
set c4 [combine $paramList4]
set c "$c0 $c1 $c2 $c3 $c4"

set d {}
for {set i 0} {$i < [llength $c]} {incr i} {
  lappend d $i,[lindex $c $i]
}

set header [string map {" " ,} [join $paramNames]]
set header num,$header
set fp [open "cornersList" w]
puts $fp $header
foreach d_ $d {puts $fp $d_}
close $fp

