=========================

CLOCK (100 MHz)

=========================

set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -name sys_clk -period 10.0 [get_ports clk]

=========================

RESET (CPU RESET)

=========================

set_property PACKAGE_PIN C12 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]
set_property PULLUP true [get_ports rst]

=========================

LEDS

=========================

set_property PACKAGE_PIN T8 [get_ports led_done]
set_property IOSTANDARD LVCMOS33 [get_ports led_done]

set_property PACKAGE_PIN V9 [get_ports led_ok]
set_property IOSTANDARD LVCMOS33 [get_ports led_ok]

=========================

SAFETY

=========================

set_property BITSTREAM.CONFIG.UNUSEDPIN PULLDOWN [current_design]
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

set_property PACKAGE_PIN L3 [get_ports {seg[0]}]
set_property PACKAGE_PIN N1 [get_ports {seg[1]}]
set_property PACKAGE_PIN L5 [get_ports {seg[2]}]
set_property PACKAGE_PIN L4 [get_ports {seg[3]}]
set_property PACKAGE_PIN K3 [get_ports {seg[4]}]
set_property PACKAGE_PIN M2 [get_ports {seg[5]}]
set_property PACKAGE_PIN L6 [get_ports {seg[6]}]

set_property IOSTANDARD LVCMOS33 [get_ports seg[*]]

set_property PACKAGE_PIN M1 [get_ports {an[0]}]
set_property PACKAGE_PIN L1 [get_ports {an[1]}]
set_property PACKAGE_PIN N4 [get_ports {an[2]}]
set_property PACKAGE_PIN N2 [get_ports {an[3]}]
set_property PACKAGE_PIN N5 [get_ports {an[4]}]
set_property PACKAGE_PIN M3 [get_ports {an[5]}]
set_property PACKAGE_PIN M6 [get_ports {an[6]}]
set_property PACKAGE_PIN N6 [get_ports {an[7]}]

set_property IOSTANDARD LVCMOS33 [get_ports an[*]]