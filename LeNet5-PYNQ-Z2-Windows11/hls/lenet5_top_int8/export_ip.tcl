open_project lenet5_top_int8_proj
open_solution solution1
# Package the existing RTL. The board project runs Vivado synthesis after import.
export_design -rtl verilog -format ip_catalog
exit
