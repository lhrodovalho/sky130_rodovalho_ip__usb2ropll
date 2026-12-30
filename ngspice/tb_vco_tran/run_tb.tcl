#!/usr/bin/tclsh

if {[catch {file mkdir out} err opts] != 0} {
    puts $err
}

set spiceList [lsort -dictionary [glob ./spice/*.sp*]]
puts ">>> spiceList: $spiceList"

foreach spice $spiceList {
  puts ">>> spice: $spice"
  set num [lindex [split $spice "."] end]
  regsub -all {[[:alpha:]]+} $num {} num ;
  if {[expr $num < 10]} {continue}
  puts ">>> num: $num"
  catch {exec ngspice -b -r ./out/${num}.raw -o ./out/${num}.log $spice}
}
