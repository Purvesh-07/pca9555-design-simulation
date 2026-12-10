quit -sim

if {[file exists work]}
{
    vdel -lib work -all
}

vlib work
vmap work work

vlog -work work ../rtl/i2c_front_end.v
vlog -work work ../rtl/reg_file.v
vlog -work work ../rtl/io_ports.v
vlog -work work ../rtl/int_logic.v
vlog -work work ../rtl/i2c_slave.v
vlog -work work ../rtl/pca9555.v

vlog -work work ../tb/tb_pca9555.v

vsim -voptargs=+acc work.tb_pca9555

add wave -divider "CLOCK_RESET"
add wave sim:/tb_pca9555/clk
add wave sim:/tb_pca9555/rst_n

add wave -divider "I2C_BUS"
add wave sim:/tb_pca9555/scl_r
add wave sim:/tb_pca9555/sda
add wave sim:/tb_pca9555/int_n

add wave -divider "PORTS"
add wave -radix hex sim:/tb_pca9555/p0
add wave -radix hex sim:/tb_pca9555/p1

add wave -divider "FSM"
add wave sim:/tb_pca9555/dut0/u_slave/state
add wave sim:/tb_pca9555/dut0/u_slave/bitcnt
add wave sim:/tb_pca9555/dut0/u_slave/cmd
add wave sim:/tb_pca9555/dut0/u_slave/sh

add wave -divider "REGISTERS"
add wave -radix hex sim:/tb_pca9555/dut0/u_regs/out0
add wave -radix hex sim:/tb_pca9555/dut0/u_regs/out1
add wave -radix hex sim:/tb_pca9555/dut0/u_regs/pol0
add wave -radix hex sim:/tb_pca9555/dut0/u_regs/pol1
add wave -radix hex sim:/tb_pca9555/dut0/u_regs/cfg0
add wave -radix hex sim:/tb_pca9555/dut0/u_regs/cfg1
add wave -radix hex sim:/tb_pca9555/dut0/u_regs/rd_data

add wave -divider "INTERRUPT"
add wave sim:/tb_pca9555/dut0/u_int/int_active
add wave -radix hex sim:/tb_pca9555/dut0/u_int/snap0
add wave -radix hex sim:/tb_pca9555/dut0/u_int/snap1

add wave -divider "SECOND_DEVICE"
add wave -radix hex sim:/tb_pca9555/p0_b
add wave sim:/tb_pca9555/int_n_b

configure wave -timelineunits us

run -all

wave zoom full
