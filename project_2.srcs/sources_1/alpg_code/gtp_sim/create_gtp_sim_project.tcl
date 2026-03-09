# Vivado Tcl script to create a project for alpg_gtp_core simulation
# This script creates a new Vivado project and configures it for simulation

# Set project name and directory
set project_name "alpg_gtp_core_sim"
set project_dir "./vivado_project"

# Create new project
# Changed to a more common Artix-7 part that is available in most Vivado installations
create_project $project_name $project_dir -part xc7a100tcsg324-1 -force

# Set project properties
set_property target_language Verilog [current_project]
set_property simulator_language Verilog [current_project]

# Add source files
add_files -fileset sources_1 [list 
  ./alpg_gtp_core.v
  ./alpg_gtp_defrm.v
  ./alpg_gtp_frming.v
]

# Add testbench files
add_files -fileset sim_1 [list 
  ./alpg_gtp_core_tb.v
]

# Set top module for simulation
set_property top alpg_gtp_core_tb [get_filesets sim_1]

# Set simulation runtime
set_property -name {xsim.simulate.runtime} -value {100us} -objects [get_filesets sim_1]

# Generate behavioral simulation files
update_compile_order -fileset sim_1

# Launch simulation
# Comment out the next line if you want to launch the simulation manually
# launch_simulation

# Save project
save_project_as -force $project_dir/$project_name.xpr

puts "Project creation completed successfully!"
puts "To launch the simulation, open the project in Vivado and run the simulation."