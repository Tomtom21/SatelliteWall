// Case for Adafruit 64x32 2.5mm matrix (#5036) + Matrix Portal S3 (#5778)
// Two printed parts: frame and lid. Units: mm. No supports needed.
// Coordinates: looking at the BACK of the display, arrows up and right.
// z = 0 is the LED face, +z goes toward the back.

part = "lid";   // "frame", "lid" or "preview"

/* [Fit] */
clear      = 0.5;   // gap around the panel, per side
wall       = 2;
cavity     = 22;    // room behind the panel for board and cables
lid_t      = 2.4;
cable_d    = 4.5;   // MEASURE your USB-C cable

/* [Panel, from Adafruit CAD] */
panel_w    = 160;
panel_h    = 80;
panel_d    = 14.5;  // LED face to the screw inserts
top_x      = [16.7, 93.3, 143.3];   // inserts, top row
bot_x      = [16.7, 66.7, 143.3];   // inserts, bottom row
top_y      = 72.3;
bot_y      = 7.3;

/* [Screws] */
m3_clear   = 3.6;   // display screws are M3
m3_head    = 6.8;
seat       = 3.5;   // plastic under each M3 head (use M3x6)
m25_clear  = 2.9;
m25_pilot  = 2.1;   // M2.5 self-taps into this
m25_head   = 5.2;

/* [Matrix Portal position] */
mp_x       = 50;    // left edge of board
mp_y       = (panel_h - 44.45) / 2;
mp_post    = 6.5;   // clears the 5.55mm socket under the board
mp_post_d  = 5.5;
mp_flare_d = 8;     // standoff base width at the lid
mp_flare_h = 2.5;   // keep small so it clears parts under the board
clamp_x    = 146;   // zip-tie anchor; move if your USB plug is very long

$fn = 48;
depth  = panel_d + cavity;
in_x0  = -clear;  in_x1 = panel_w + clear;
in_y0  = -clear;  in_y1 = panel_h + clear;
boss   = 6.5;
lid_screws = [for (x = [in_x0 + boss/2 - 0.5, in_x1 - boss/2 + 0.5],
                   y = [in_y0 + boss/2 - 0.5, in_y1 - boss/2 + 0.5]) [x, y]];
// Portal mounting holes (board is flipped: components face the panel)
mp_holes = [for (bx = [7.62, 48.26], by = [15.875, 35.56])
                [mp_x + 63.5 - bx, mp_y + by]];
usb_y  = mp_y + 8.255;
usb_h  = mp_post + 2.67;        // cable centre, measured down from the lid
usb_z  = depth - usb_h;

module outline() {
    offset(r = wall)
        translate([in_x0, in_y0]) square([in_x1 - in_x0, in_y1 - in_y0]);
}

// Wedge-shaped tab for one display screw. dir: +1 bottom wall, -1 top wall.
module display_tab(x, y, dir) {
    wall_y = dir > 0 ? in_y0 : in_y1;
    reach  = abs(y - wall_y) + 4.5;
    difference() {
        translate([x - 6, wall_y, panel_d])
            rotate([90, 0, 90])
                linear_extrude(12)
                    polygon([[-dir * 0.1, 0],
                             [ dir * reach, 0],
                             [ dir * reach, seat],
                             [-dir * 0.1, seat + reach]]);
        translate([x, y, panel_d - 1]) cylinder(d = m3_clear, h = seat + 2);
        translate([x, y, panel_d + seat]) cylinder(d = m3_head, h = 30);
    }
}

module frame() {
    difference() {
        union() {
            // thin outer wall
            difference() {
                linear_extrude(depth) outline();
                translate([in_x0, in_y0, -1])
                    cube([in_x1 - in_x0, in_y1 - in_y0, depth + 2]);
            }
            for (x = top_x) display_tab(x, top_y, -1);
            for (x = bot_x) display_tab(x, bot_y,  1);
            // lid screw bosses
            for (p = lid_screws)
                translate([p.x - boss/2, p.y - boss/2, depth - 10])
                    cube([boss, boss, 10]);
        }
        for (p = lid_screws)
            translate([p.x, p.y, depth - 9]) cylinder(d = m25_pilot, h = 10);
        // USB cable slot, open toward the lid so the cable drops in
        hull() {
            for (z = [usb_z, depth + 2])
                translate([in_x1 - 1, usb_y, z]) rotate([0, 90, 0])
                    cylinder(d = cable_d + 0.6, h = wall + 2);
        }
    }
}

// Lid, carrying the Portal and the cable anchor
module lid() {
    saddle_h = usb_h - cable_d/2 + 1;   // +1 gives the cable a shallow groove
    difference() {
        union() {
            translate([0, 0, depth]) linear_extrude(lid_t) outline();
            for (p = mp_holes) {
                translate([p.x, p.y, depth - mp_post])
                    cylinder(d = mp_post_d, h = mp_post + 0.1);
                translate([p.x, p.y, depth - mp_flare_h])
                    cylinder(d1 = mp_post_d, d2 = mp_flare_d, h = mp_flare_h + 0.1);
            }
            translate([clamp_x, usb_y - 5, depth - saddle_h])
                cube([8, 10, saddle_h + 0.1]);
        }
        for (p = mp_holes)
            translate([p.x, p.y, depth - mp_post - 1])
                cylinder(d = m25_pilot, h = mp_post + 1);
        for (p = lid_screws) {
            translate([p.x, p.y, depth - 1]) cylinder(d = m25_clear, h = lid_t + 2);
            translate([p.x, p.y, depth + lid_t - 1.4]) cylinder(d = m25_head, h = 2);
        }
        // zip-tie tunnel and cable groove
        translate([clamp_x + 1.75, usb_y - 6, depth - saddle_h + 2.5])
            cube([4.5, 12, 2.2]);
        translate([clamp_x - 1, usb_y, usb_z]) rotate([0, 90, 0])
            cylinder(d = cable_d, h = 10);
    }
}

if (part == "frame")        // printed with the back rim on the bed
    translate([0, panel_h, depth]) rotate([180, 0, 0]) frame();
else if (part == "lid")     // printed with the outside face on the bed
    translate([0, panel_h, depth + lid_t]) rotate([180, 0, 0]) lid();
else {
    color("dimgray") frame();
    translate([0, 0, 30]) color("orange") lid();
}
