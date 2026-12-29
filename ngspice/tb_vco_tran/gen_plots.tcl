#!/usr/bin/tclsh

proc plot {name fnList xlabel ylabel} {
  set fp [open "plots/${name}.gnplot" w]
  puts $fp "set xlabel '$xlabel'"
  puts $fp "set ylabel '$ylabel'"
  puts $fp "set grid"
  puts $fp "set key off"
  puts $fp "set term png"
  puts $fp "set output '${name}.png'"
  puts $fp "set datafile separator ','"
  puts $fp "plot \\"
  foreach fn $fnList {
    puts $fp "'../${fn}' using 1:(\$2*1e-6) skip 1 with lines lt rgb 'blue',\\"
  }
  close $fp
  cd plots
  exec gnuplot ${name}.gnplot
  cd ..
}

set fnList_f_vs_v   [lsort -dictionary [glob data/f_vs_v.csv*]]

plot f_vs_v $fnList_f_vs_v  "Voltage (V)" "Frequency (Hz)"

