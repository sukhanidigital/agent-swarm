// TPU protective cover for an earbud charging case (2-piece: base sleeve + lid cap)
// All dimensions in mm. Measure your case and adjust the "CASE" section.
// Render one part at a time: set PART = "base", "lid", or "preview".

PART = "preview";

/* ---------- CASE (the bare earbuds case) ---------- */
case_w  = 52;    // width  (left-right, looking at the display)
case_h  = 59;    // height (bottom to top of lid)
case_d  = 25;    // depth  (front to back)
corner_r = 9;    // corner radius seen from the front
edge_r   = 5;    // rounding where the front/back faces meet the sides (the "bevel")
lid_h    = 14;   // height of the lid, from the top down to the seam line

// Display window (front) - off by default for a clean, solid-white front
disp_window = false;
disp_d   = 20;   // window diameter (display is ~17 mm; a bit bigger leaves margin)
disp_z   = 26;   // height of display centre, measured from the bottom of the case

// Charging port (bottom face)
port_w   = 12;   // slot width (USB-C plug overmold is ~11 mm)
port_t   = 7;    // slot depth (front-back)
port_y   = 0;    // offset from centre front-back (+ = toward the back)

/* ---------- COVER ---------- */
wall     = 1.2;  // TPU wall thickness (thinner = slimmer, closer to a stock case)
fit      = 0.15; // clearance per side (0 = tight stretch fit, 0.3 = loose)
seam_gap = 0.4;  // how far each cover part stops short of the seam (small = thin seam line)
hinge_relief = 2.5; // extra drop of base's back wall so the lid can swing open
thumb_w  = 0;    // finger notch in the base's front edge (0 = none, clean look)
thumb_dp = 3;
lanyard  = false; // loop on the lid's side

$fn = 64;

/* ---------- helpers ---------- */
// Rounded "pillow box": X = width, Y = depth, Z = height, z from 0 to h
module rbox(w, d, h, rc, re) {
    rc2 = max(rc, re + 0.01);
    hull() for (sx = [-1, 1], sz = [-1, 1])
        translate([sx * (w/2 - rc2), 0, h/2 + sz * (h/2 - rc2)])
            rotate([90, 0, 0])
                rotate_extrude($fn = $fn)
                    intersection() {
                        translate([0, -d/2]) square([rc2, d]);
                        hull() {
                            translate([0, -d/2]) square([0.01, d]);
                            for (sy = [-1, 1])
                                translate([rc2 - re, sy * (d/2 - re)]) circle(re);
                        }
                    }
}

module inner_shape() {
    translate([0, 0, -fit])
        rbox(case_w + 2*fit, case_d + 2*fit, case_h + 2*fit, corner_r + fit, edge_r + fit);
}
module outer_shape() {
    translate([0, 0, -fit - wall])
        rbox(case_w + 2*(fit + wall), case_d + 2*(fit + wall), case_h + 2*(fit + wall),
             corner_r + fit + wall, edge_r + fit + wall);
}
module shell() difference() { outer_shape(); inner_shape(); }

big = 200;
seam_z = case_h - lid_h;

/* ---------- BASE SLEEVE ---------- */
module base() {
    difference() {
        shell();
        // cut everything above the seam (minus gap)
        translate([-big/2, -big/2, seam_z - seam_gap]) cube(big);
        // hinge relief on the back wall
        translate([-big/2, 0, seam_z - seam_gap - hinge_relief]) cube(big);
        // display window, chamfered outward
        if (disp_window) translate([0, -case_d/2 - fit - wall - 0.01, disp_z])
            rotate([-90, 0, 0])
                cylinder(d1 = disp_d + 2*wall, d2 = disp_d, h = wall + 0.02 + fit);
        if (disp_window) translate([0, 0, disp_z]) rotate([90, 0, 0]) cylinder(d = disp_d, h = big);
        // charging port slot
        hull() for (sx = [-1, 1])
            translate([sx * (port_w - port_t)/2, port_y, -big/2]) cylinder(d = port_t, h = big/2 + 1);
        // thumb notch at the front edge
        if (thumb_w > 0)
            translate([0, -case_d/2, seam_z - seam_gap])
                scale([1, 1, 2*thumb_dp/thumb_w])
                    rotate([90, 0, 0]) cylinder(d = thumb_w, h = 20, center = true);
    }
}

/* ---------- LID CAP ---------- */
module lid() {
    difference() {
        shell();
        translate([-big/2, -big/2, seam_z + seam_gap - big]) cube(big);
    }
    if (lanyard) {
        // closed loop on the right side, ~4 mm hole
        translate([case_w/2 + fit + wall - 0.5, 0, case_h - lid_h/2 + seam_gap/2])
            rotate([90, 0, 0])
                difference() {
                    hull() {
                        cylinder(r = 4, h = 6, center = true);
                        translate([-3, 0, 0]) cylinder(r = 4, h = 6, center = true);
                    }
                    translate([1, 0, 0]) cylinder(d = 3.5, h = 10, center = true);
                    translate([-10, 0, 0]) cube([10, 20, 20], center = true);
                }
    }
}

/* ---------- output (print-ready orientation) ---------- */
if (PART == "base") {
    translate([0, 0, fit + wall]) base();               // floor down
} else if (PART == "lid") {
    translate([0, 0, case_h + fit + wall]) rotate([180, 0, 0]) lid();  // top down
} else {
    color("White") base();
    color("WhiteSmoke") translate([0, 0, 0]) lid();
}
