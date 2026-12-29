* inverter testbench

* Include SkyWater sky130 device models
.lib $PDK_ROOT/sky130A/libs.tech/combined/sky130.lib.spice tt
.temp 25

.include ../../netlists/array.spice
.include ../../netlists/cpump.spice

.param pvdd = 3
vdd vdd 0 {pvdd}
vss vss 0 0

.subckt buf up upb dn dnb up_ upb_ dn_ dnb_ vdd vss
xup  up  upb_ vdd vss inv
xupb upb up_  vdd vss inv
xdn  dn  dnb_ vdd vss inv
xdnb dnb dn_  vdd vss inv
.ends

.param xctl = 1.5
v_ref ref vss {xctl}
*.subckt cpump0 up upb dn dnb ib ref ctl vdd vss

xbuf up upb dn dnb up_ upb_ dn_ dnb_            vdd vss buf
xdut               up_ upb_ dn_ dnb_ ib ref ctl vdd vss cpump6
i_ib  ib  vss 20u
v_ctl ctl vss {xctl}

.param tdel0 = 10n
.param tdel  = 0
.param tup_del = {tdel0 - (abs(tdel) + tdel)/2}
.param tdn_del = {tdel0 - (abs(tdel) - tdel)/2}
.param tup_pw  = {5n + (abs(tdel) + tdel)/2}
.param tdn_pw  = {5n + (abs(tdel) - tdel)/2}

.param xup = 1
.param xdn = 1
.param tstop = 5n
v_up  up  vss dc {xup*pvdd}     pulse(0      {pvdd} {tup_del} 1n 1n {tup_pw})
v_upb upb vss dc {(1-xup)*pvdd} pulse({pvdd} 0      {tup_del} 1n 1n {tup_pw})
v_dn  dn  vss dc {xdn*pvdd}     pulse(0      {pvdd} {tdn_del} 1n 1n {tdn_pw})
v_dnb dnb vss dc {(1-xdn)*pvdd} pulse({pvdd} 0      {tdn_del} 1n 1n {tdn_pw})


*.option gmin=1e-15
.option method="Gear"
.control
	alterparam tdel = -5n
	reset
	tran 0.01n 20n
	let io = i(v_ctl)
	
	alterparam tdel = 0
	reset
	tran 0.01n 20n
	let io = i(v_ctl)

	alterparam tdel = 5n
	reset
	tran 0.01n 20n
	let io = i(v_ctl)
	
	plot tran1.io tran2.io tran3.io

	plot integ(tran1.io)
	plot tran1.io

.endc
