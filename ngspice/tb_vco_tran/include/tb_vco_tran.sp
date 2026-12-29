* ring oscillator testbench

* Include SkyWater sky130 device models
.lib $PDK_ROOT/sky130A/libs.tech/combined/sky130.lib.spice #corner
.temp #temp

.include ../../netlists/array.spice
.include ../../netlists/rosc.spice
.include ../../netlists/vco.spice

*i_ib ib vss 10u
f_ib ib_ vss v_r -1
v_ib ib_ ib dc 0
v_r r 0 dc 1.2
xr4 vss r vss sky130_fd_pr__res_xhigh_po_0p69 l=38

.param pvdd = 1.8
v_vddh vddh 0 5
vdd vdd 0 {pvdd}
vss vss 0 0
.param pvctl = 0.9

*.subckt vco vctl ib op om vdd vss 
xdut vctl ib op om vdd vss vco
v_vctl vctl vss {pvctl}

.ic v(xdut.xrosc.ap_0)={pvdd}
*.option gmin=1e-15
.option method="Gear" klu
.save v(op)
.save i(v_ib)
.save i(v_r)

.control
  let v_curr = 0.0
  let v_stop = 1.8
  let v_step = 0.1

  op  
  print abs(1.2/i(v_r))
  print i(v_ib)

  echo "v,f" > ./data/f_vs_v.csv#num
  dowhile v_curr <= (v_stop+0.1)
    alterparam pvctl = $&v_curr
    reset
    tran 10p 0.50u 0.45u uic
    meas tran period TRIG v(op) val=0.9 rise=1 TARG v(op) val=0.9 rise=2
    let freq = 1 / period
    print freq
    echo "$&v_curr,$&freq" >> ./data/f_vs_v.csv#num
    let v_curr = v_curr + v_step
  end

  exit
.endc
