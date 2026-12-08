create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]
derive_clock_uncertainty
# Game and video counters use CLOCK_50 only. VGA_CLK is an output.
