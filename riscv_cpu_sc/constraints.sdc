set EXTCLK "clk" ;
set_units -time 1.0ns ;

set_units -capacitance 1.0pF ;
set EXTCLK_PERIOD 1.0 ;

create_clock -name "$EXTCLK" -period "$EXTCLK_PERIOD" -waveform "0 [expr $EXTCLK_PERIOD/2]" [get_ports $EXTCLK]

set SETUP 0.100
set HOLD 0.100
set INDELAY 0.100
set OUTDELAY 0.100

set_clock_uncertainty -setup $SETUP [get_clocks $EXTCLK]
set_clock_uncertainty -hold $HOLD [get_clocks $EXTCLK]a

### DELAY DEFINITIONS
set_input_delay -clock [get_clocks $EXTCLK] -add_delay $INDELAY [get_ports reset]
set_input_delay -clock [get_clocks $EXTCLK] -add_delay $INDELAY [get_ports Ext_MemWrite]
set_input_delay -clock [get_clocks $EXTCLK] -add_delay $INDELAY [get_ports Ext_WriteData]
set_input_delay -clock [get_clocks $EXTCLK] -add_delay $INDELAY [get_ports Ext_DataAdr]

set_output_delay -clock [get_clocks $EXTCLK] -add_delay $OUTDELAY [get_ports MemWrite]
set_output_delay -clock [get_clocks $EXTCLK] -add_delay $OUTDELAY [get_ports WriteData]
set_output_delay -clock [get_clocks $EXTCLK] -add_delay $OUTDELAY [get_ports DataAdr]
set_output_delay -clock [get_clocks $EXTCLK] -add_delay $OUTDELAY [get_ports ReadData]
set_output_delay -clock [get_clocks $EXTCLK] -add_delay $OUTDELAY [get_ports PC]
set_output_delay -clock [get_clocks $EXTCLK] -add_delay $OUTDELAY [get_ports Result]
