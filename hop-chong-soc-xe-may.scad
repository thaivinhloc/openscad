// ==========================================
// SHOCKPROOF MOTORCYCLE CAMERA HOUSING
// ==========================================

// WHICH PART TO GENERATE?
// Options: "housing", "backplate", "mount", "assembly"
part_to_print = "assembly"; 

// --- DIMENSIONS (mm) ---
camera_w = 100;
camera_d = 35;
camera_h = 60;

wall_thickness = 4;      // Thick TPU walls for shock absorption
window_margin = 5;       // How much material holds the glass on the front
screw_d = 3.2;           // For M3 screws
handlebar_d = 22.2;      // Standard 7/8" handlebar

// Tolerance for 3D printing fit
tolerance = 0.4; 

// --- RENDER LOGIC ---

if (part_to_print == "housing") {
    housing();
} else if (part_to_print == "backplate") {
    backplate();
} else if (part_to_print == "mount") {
    handlebar_mount();
} else if (part_to_print == "assembly") {
    // Show everything together for visualization
    color("orange", 0.5) housing();
    color("gray") translate([0, -camera_d/2 - wall_thickness, 0]) rotate([90,0,0]) backplate();
    color("dimgray") translate([0, -camera_d - 40, 0]) rotate([90,0,0]) handlebar_mount();
}

// ==========================================
// MODULES
// ==========================================

module housing() {
    outer_w = camera_w + (wall_thickness * 2);
    outer_h = camera_h + (wall_thickness * 2);
    outer_d = camera_d + wall_thickness; // Open at back, so only 1 wall depth
    
    difference() {
        // 1. Main Block (Rounded)
        hull() {
            translate([-outer_w/2 + 2, -outer_d/2, -outer_h/2 + 2]) sphere(r=2);
            translate([outer_w/2 - 2, -outer_d/2, -outer_h/2 + 2]) sphere(r=2);
            translate([-outer_w/2 + 2, outer_d/2, -outer_h/2 + 2]) sphere(r=2);
            translate([outer_w/2 - 2, outer_d/2, -outer_h/2 + 2]) sphere(r=2);
            translate([-outer_w/2 + 2, -outer_d/2, outer_h/2 - 2]) sphere(r=2);
            translate([outer_w/2 - 2, -outer_d/2, outer_h/2 - 2]) sphere(r=2);
            translate([-outer_w/2 + 2, outer_d/2, outer_h/2 - 2]) sphere(r=2);
            translate([outer_w/2 - 2, outer_d/2, outer_h/2 - 2]) sphere(r=2);
        }
        
        // 2. Camera Void (Hollow out the inside)
        // Shifted to be open at the back
        translate([0, wall_thickness/2 + 0.1, 0]) 
            cube([camera_w, camera_d, camera_h], center=true);
            
        // 3. Front Window Cutout
        // Smaller than camera to create the lip
        translate([0, -outer_d, 0])
            cube([camera_w - (window_margin*2), 20, camera_h - (window_margin*2)], center=true);
            
        // 4. Back opening (for inserting camera)
        translate([0, outer_d/2, 0])
            cube([camera_w, wall_thickness*2, camera_h], center=true);
            
        // 5. Screw Holes for Backplate
        // Four corners
        hole_offset_x = (camera_w/2) + (wall_thickness/2) - 2;
        hole_offset_z = (camera_h/2) + (wall_thickness/2) - 2;
        
        for (x = [-1, 1]) {
            for (z = [-1, 1]) {
                translate([x * hole_offset_x, outer_d/2 - 5, z * hole_offset_z])
                    rotate([90, 0, 0])
                    cylinder(h=15, d=screw_d*0.9, center=true, $fn=20); // Undersized for self-tapping
            }
        }
    }
}

module backplate() {
    plate_w = camera_w + (wall_thickness * 2);
    plate_h = camera_h + (wall_thickness * 2);
    plate_thick = 4;
    
    union() {
        difference() {
            // Main Plate
            cube([plate_w, plate_h, plate_thick], center=true);
            
            // Screw Holes
            hole_offset_x = (camera_w/2) + (wall_thickness/2) - 2;
            hole_offset_z = (camera_h/2) + (wall_thickness/2) - 2;
            
            for (x = [-1, 1]) {
                for (z = [-1, 1]) {
                    translate([x * hole_offset_x, z * hole_offset_z, 0])
                        cylinder(h=10, d=screw_d, center=true, $fn=20);
                }
            }
        }
        
        // Add GoPro Mount (2-prong)
        translate([0, 0, plate_thick/2])
            rotate([0, 0, 90])
            gopro_mount_2prong();
    }
}

module handlebar_mount() {
    clamp_w = 20;
    clamp_r = (handlebar_d / 2) + 3; // 3mm wall thickness
    
    difference() {
        union() {
            // C-Clamp Body
            rotate([90,0,0])
                cylinder(h=clamp_w, r=clamp_r, center=true, $fn=60);
            
            // Mounting Block
            translate([0, clamp_r, 0])
                cube([clamp_r*2, 10, clamp_w], center=true);
                
            // GoPro 3-prong interface on top
            translate([0, clamp_r + 5, 0])
                rotate([0,0,90])
                gopro_mount_3prong();
        }
        
        // Handlebar Hole
        rotate([90,0,0])
            cylinder(h=clamp_w+1, r=handlebar_d/2, center=true, $fn=60);
            
        // Slit to allow clamping
        translate([0, -clamp_r, 0])
            cube([2, clamp_r*2, clamp_w+1], center=true);
            
        // Bolt Hole for tightening clamp
        translate([0, -clamp_r/1.5, 0])
            rotate([0, 90, 0])
            cylinder(h=50, d=5.2, center=true, $fn=20); // M5 Bolt
    }
}

// --- UTILITY MODULES (GoPro Style) ---

module gopro_mount_2prong() {
    prong_w = 3;
    gap = 3;
    h_offset = 15;
    
    difference() {
        union() {
            for(i=[-1, 1]) {
                translate([i * (prong_w + gap)/2 + i*prong_w/2 - i*1.5, 0, h_offset/2])
                hull() {
                    cylinder(h=h_offset, d=15, center=true, $fn=30);
                    translate([0, -8, 0]) cube([3, 1, h_offset], center=true);
                }
            }
        }
        // Bolt hole
        rotate([0, 90, 0]) cylinder(h=30, d=5.2, center=true, $fn=30);
    }
}

module gopro_mount_3prong() {
    prong_w = 3;
    gap = 3.2; // Slightly wider for fit
    h_offset = 15;
    
    difference() {
        union() {
            for(i=[-1, 0, 1]) {
                translate([i * (prong_w + gap), 0, h_offset/2])
                hull() {
                    cylinder(h=h_offset, d=15, center=true, $fn=30);
                    translate([0, -8, 0]) cube([3, 1, h_offset], center=true);
                }
            }
        }
        // Bolt hole
        rotate([0, 90, 0]) cylinder(h=30, d=5.2, center=true, $fn=30);
    }
}