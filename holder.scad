// OpenSCAD code for the Modern Gridfinity Case bracket for Skadis

/* [--- Global Parameters ---] */
// Number of bracket units to create
num_brackets = 3; 
bracket_depth = 30;     
bracket_width = 20;    
bracket_base_height = 3;     
bracket_thickness = 2;        
hole_diameter = 3; 
countersink_depth = 2;

skadis_hole_spacing = 40; // Spacing between Skadis holes
chamfer_offset = 6.3;           // The offset distance for the 45-degree inner chamfer from the sharp inner corner

GRIDFINITY_UNIT_HEIGHT = 7;
GRIDFINITY_UNIT_SIZE = 42;
GRIDFINITY_TOLERANCE = 3.5;


// User parameters - only one of these groups should be specified
// Option 1: Gridfinity units (preferred method)
gridfinity_units_width = 2; // Set to 0 to use millimeter input instead
gridfinity_units_height = 1; // Set to 0 to use millimeter input instead

// Option 2: Direct millimeter measurements
width_mm = 0; // Only used if gridfinity_units_width = 0
height_mm = 0; // Only used if gridfinity_units_height = 0


/* [--- Modern Gridfinity Case box params ---] */
/* [Input Mode 1: Gridfinity Units (Primary)] */
// Number of Gridfinity units for the box width.
u_w = 3; // [1:20]
// Number of Gridfinity units for the box depth (Y-axis).
// u_h = 2; // [1:20]

/* [Input Mode 2: Millimeters (Secondary - Overrides Units if > 0)] */
// Custom box width in millimeters. Only used if u_w and u_h are 0.
size_width = 0; // [0:500]
// Custom box depth (Y-axis) in millimeters. Only used if u_w and u_h are 0.
// size_x = 0; // [0:500]


// Height of the GF case in GF units or mm
case_height = 55.5;     
// Width of the Modern Gridfinity Case in GF units or mm
// case_width = 175;  

// Calculated footprint of the L-bracket along the Y-axis.
l_bracket_y_footprint = case_height + bracket_thickness; 
l_bracket_x_footprint = bracket_width + bracket_thickness; 


// ===================================================================
// Internal Constants & Logic
// ===================================================================

// --- Input Validation and Dimension Calculation Utility ---
// Function to calculate final width based on input parameters
function calculate_width(units_w, direct_mm) = 
    units_w > 0 ? 
        units_w * GRIDFINITY_UNIT_SIZE + GRIDFINITY_TOLERANCE * 2 :
    direct_mm > 0 ? 
        direct_mm :
        -1; // Error indicator

// Early parameter validation and conversion
final_width = calculate_width(gridfinity_units_width, width_mm);
final_height = calculate_height(gridfinity_units_height, height_mm);

// Validation and user feedback
module validate_parameters() {
    if (final_width <= 0) {
        echo("ERROR: Invalid width parameters. Specify either gridfinity_units_width > 0 or width_mm > 0.");
        color("red") cube(5);
    }
    else if (final_height <= 0) {
        echo("ERROR: Invalid height parameters. Specify either gridfinity_units_height > 0 or height_mm > 0.");
        color("red") cube(5);
    }
    else {
        // Display selected configuration
        if (gridfinity_units_width > 0) {
            echo(str("Width Mode: Gridfinity Units (", gridfinity_units_width, " units = ", final_width, " mm)"));
        } else {
            echo(str("Width Mode: Direct Millimeters (", final_width, " mm)"));
        }
        
        if (gridfinity_units_height > 0) {
            echo(str("Height Mode: Gridfinity Units (", gridfinity_units_height, " units = ", final_height, " mm)"));
        } else {
            echo(str("Height Mode: Direct Millimeters (", final_height, " mm)"));
        }
    }
}

// Execute validation at script start
validate_parameters();

case_width = final_width; // Set the case height based on user input

bracket_x_hole_position = (case_width - floor((case_width - 1) / skadis_hole_spacing) * skadis_hole_spacing)/2;

// This module contains the core logic for determining the final dimensions.
// It prioritizes Gridfinity units and falls back to millimeter inputs.
// function process_inputs() = (
//     // Check if valid Gridfinity units are provided
//     if (u_w > 0) {
//         final_x = u_w * GRIDFINITY_UNIT_SIZE + 3.5 * 2;
//         echo(str("Mode: Gridfinity Units. Calculated Size [X, Y]: [", final_x, "] mm"));
//     }
//     // Else, check if valid millimeter sizes are provided
//     else if (size_x > 0 && size_z > 0) {
//         final_x = size_width;
//         echo(str("Mode: Millimeters. Using Provided Size [X, Y]: [", final_x, "] mm"));
//     }
//     // Else, the inputs are invalid
//     else {
//         // Display an error message in the console
//         echo("ERROR: Invalid parameters. Please specify either Gridfinity units (u_w and u_h > 0) or metric dimensions (size_x and size_y > 0).");
//         // Display a small cube in the preview to indicate an error
//         color("red") cube(5);
//     }
//     case_width = final_x;
//     // case_width = final_x;
// )


// --- L-Bracket Module Definition ---
module l_bracket_component(is_last_bracket = false) {
    union() {
        points = [
            [0, 0], // P0: Bottom-left point of the overall L-bracket profile (on the base plane)
            [bracket_width + bracket_thickness, 0], // P1: Bottom-right point (end of horizontal arm at base level)
            [bracket_width + bracket_thickness, bracket_thickness], // P2: Top-right point of the horizontal arm (outer edge)
            [bracket_thickness + chamfer_offset, bracket_thickness], // P3: Point on the horizontal arm side of the 45-degree inner chamfer
            [bracket_thickness, bracket_thickness + chamfer_offset], // P4: Point on the vertical arm side of the 45-degree inner chamfer
            [bracket_thickness, case_height + bracket_thickness], // P5: Top-right point of the vertical arm (inner edge)
            [0, case_height + bracket_thickness] // P6: Top-left point of the entire L-bracket profile (outer edge of vertical arm)
        ];

        linear_extrude(height = bracket_depth) { 
            polygon(points = points);
        }

        // Conditionally add the top arm if this is the last bracket
        if (is_last_bracket) {
            translate([0, case_height + bracket_thickness, 0]) {
                cube(size = [l_bracket_x_footprint, bracket_thickness, bracket_depth]);
            }
        }
    }
}

module single_bracket_assembly_unit(is_last_bracket = false) {
    difference() {
        union() {
            // 1. Create the "back wall" segment of the base.
            cube(size = [l_bracket_x_footprint, l_bracket_y_footprint+bracket_thickness, bracket_base_height]);

            // 2. Place the L-bracket component directly on top of this base segment.
            translate([0, 0, bracket_base_height]) {
                l_bracket_component(is_last_bracket = is_last_bracket);
            }
        }

        echo("Creating holes for Skadis mounting in distance ", bracket_x_hole_position);

        translate([bracket_thickness+bracket_x_hole_position, l_bracket_y_footprint/2, bracket_base_height / 2]) {
            countersink_hole(
                hole_radius = hole_diameter/2, 
                total_height = bracket_base_height, 
                countersink_depth = countersink_depth
            );
        }
    }
}

module countersink_hole(hole_radius, total_height, countersink_depth) {
    // Calculate the radius of the countersink's top edge.
    // This assumes a standard 90-degree countersink angle.
    countersink_top_radius = hole_radius + countersink_depth;
    
    // The height of the straight shaft is the remainder.
    shaft_height = total_height - countersink_depth;

    // This single translate command centers the entire object vertically.
    translate([0, 0, -total_height / 2]) {
        union() {
            // 1. Create the straight shaft, starting from Z=0.
            color("blue") 
            cylinder(h = shaft_height, r = hole_radius, $fn=32);

            // 2. Create the cone and place it directly on top of the shaft.
            color("red") 
            translate([0, 0, shaft_height]) {
                cylinder(h = countersink_depth, r1 = hole_radius, r2 = countersink_top_radius); 
            }
        }
    }
}

process_inputs(); // Process the inputs to determine the final dimensions

// --- Main Assembly ---
for (i = [0 : num_brackets - 1]) {
    is_current_bracket_last = (i == num_brackets - 1);
    translate([0, i * l_bracket_y_footprint, 0]) {
        single_bracket_assembly_unit(is_last_bracket = is_current_bracket_last);
    }
}
