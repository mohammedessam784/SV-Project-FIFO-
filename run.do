vlib work
vlog +define+SIM +cover  *.sv
#vlog *v  +cover
vsim -voptargs=+acc FIFO_top -cover
add wave *
add wave -position insertpoint sim:/FIFO_top/F_if/*
add wave -position insertpoint sim:/shared_pkg/*

coverage save FIFO_top.ucdb -onexit
run 0
add wave -position insertpoint  \
sim:/FIFO_top/MONITOR/F_sb

add wave -position insertpoint  \
sim:/FIFO_top/MONITOR/F_mon_txn
run -all
#vcover report FIFO_top.ucdb -details -annotate -all -output coverage_rpt.txt