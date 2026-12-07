// Quick TPU test (~5-8 min): mini version of the cover shape + a stringing pin.
// Checks: 1.2 mm wall quality, curved edges, flexibility, stringing (filament dryness).
use <earbud_case_tpu.scad>
$fn = 48;
wall = 1.2;
w = 20; d = 10; h = 6; rc = 4; re = 3;
difference() {
    rbox(w, d, h*2, rc, re);                       // rounded outer, bottom half used
    translate([0, 0, wall]) rbox(w - 2*wall, d - 2*wall, h*2, rc - wall, re - wall);
    translate([-50, -50, h]) cube(100);            // open top
}
translate([w/2 + 8, 0, 0]) cylinder(d = 3, h = h);  // stringing pin
