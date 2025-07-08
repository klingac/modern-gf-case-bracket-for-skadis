// OpenSCAD code for the Modern Gridfinity Case bracket for Skadis

// Number of bracket units to create

num_brackets = 3; 

// --- Global Parameters ---

bracket_depth = 30;     // X-axis dimension (also width of the L-bracket extrusion)
bracket_width = 20;    // Length of the horizontal lip of the L-bracket (extending outwards)
bracket_base_height = 3;     // Z-axis dimension (thickness of the base segment)
bracket_thickness = 2;        // Thickness of the L-bracket's wall (material thickness)

// Parameters for the L-shaped brackets

gf_case_height = 55.5;     // Height of the GF case in mm
gf_case_width = 175;  // Width of the Modern Gridfinity Case

skadis_hole_spacing = 40; // Spacing between Skadis holes

hole_diameter = 3; 

chamfer_offset = 6.3;           // The offset distance for the 45-degree inner chamfer from the sharp inner corner
countersink_depth = 2;

// Calculated footprint of the L-bracket along the Y-axis.

l_bracket_y_footprint = gf_case_height + bracket_thickness; 
l_bracket_x_footprint = bracket_width + bracket_thickness; 

bracket_x_hole_position = (gf_case_width - floor((gf_case_width - 1) / skadis_hole_spacing) * skadis_hole_spacing)/2;

// --- L-Bracket Module Definition ---
module l_bracket_component(is_last_bracket = false) {
    union() {
        points = [
            [0, 0], // P0: Bottom-left point of the overall L-bracket profile (on the base plane)
            [bracket_width + bracket_thickness, 0], // P1: Bottom-right point (end of horizontal arm at base level)
            [bracket_width + bracket_thickness, bracket_thickness], // P2: Top-right point of the horizontal arm (outer edge)
            [bracket_thickness + chamfer_offset, bracket_thickness], // P3: Point on the horizontal arm side of the 45-degree inner chamfer
            [bracket_thickness, bracket_thickness + chamfer_offset], // P4: Point on the vertical arm side of the 45-degree inner chamfer
            [bracket_thickness, gf_case_height + bracket_thickness], // P5: Top-right point of the vertical arm (inner edge)
            [0, gf_case_height + bracket_thickness] // P6: Top-left point of the entire L-bracket profile (outer edge of vertical arm)
        ];

        linear_extrude(height = bracket_depth) { 
            polygon(points = points);
        }

        // Conditionally add the top arm if this is the last bracket
        if (is_last_bracket) {
            translate([0, gf_case_height + bracket_thickness, 0]) {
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

// --- Main Assembly ---
for (i = [0 : num_brackets - 1]) {
    is_current_bracket_last = (i == num_brackets - 1);
    translate([0, i * l_bracket_y_footprint, 0]) {
        single_bracket_assembly_unit(is_last_bracket = is_current_bracket_last);
    }
}
