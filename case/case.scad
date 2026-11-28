// Protective case for the bridge exactly as built: D1 mini on stacking headers, the
// CC1101 module (E07-M1101D-SMA) on dupont jumpers, antenna screwed on. Nothing is
// soldered, unplugged or mounted; the box only keeps the parts from being knocked,
// touched or dusted.
//
// The radio stands on its edge in two card guides with the antenna up through the lid,
// so the antenna stays vertical and outside the box. The D1 mini lies flat on its pins
// with its USB end at the hole in the -x wall; the cable plugs in through that hole.
//
// Export:  openscad -D 'part="base"' -o base.stl case.scad   (also "lid", "plate")
// Preview: "assembly", "exploded", "section" draw stand-ins for the electronics, and
//          "fit" is their intersection with the case: it must render empty.
//          "lid_in_place" and each e_* part export one mesh in assembled position.

part = "assembly";

$fn = 64;

// Case
wall    = 2;
floor_t = 2;
inner   = [70, 42, 44];   // x: board then radio, y: across, z: up
r_out   = 3;
r_in    = 1;

// Lid: a plate with a lip that friction-fits inside the walls.
lid_t   = 2;
lip_gap = 0.2;
lip_t   = 1.2;
lip_h   = 4;
ant_hole = 13;            // antenna rubber and nut are about 9 mm across

// D1 mini, measured from the board: 34.2 x 25.6, pin tails 9.3 below the PCB,
// stacking header 9.0 and dupont housings 14.1 above it.
d1       = [34.2, 25.6];
d1_x     = 2;             // USB edge to the -x wall
pin_len  = 9.3;
pcb_t    = 1.0;
hdr_h    = 9.0;
dup_h    = 14.1;
row_gap  = 22.86;         // the two header rows are 0.9 in apart
row_x0   = 10.5;          // first pin from the USB edge
usb_hole = [14, 14];      // tall, because how high the port sits depends on how the bent pins rest
usb_z0   = 1;

// Radio: PCB 30 x 15.5, SMA and antenna nut 14 above it, rubber about 41.
radio_x  = 62;            // PCB centre plane
radio    = [1.6, 15.5, 30];
housing  = [16.6, 10.2, 5.1];   // 2x4 dupont housing plus header plastic, on the -x face
guide    = [6.8, 4.0, 5]; // card guide block per side; low enough to clear the parts above
guide_y0 = 6.4;           // starts clear of the dupont housing
slot_w   = 2.2;
slot_y1  = 8.3;           // takes a board up to 16.6 wide

cy = inner.y / 2;
outer = [inner.x + 2 * wall, inner.y + 2 * wall];

module rbox(size, r) {
  hull() for (x = [r, size.x - r], y = [r, size.y - r])
    translate([x, y, 0]) cylinder(r = r, h = size.z);
}

module card_guide(s) {
  y_block = s > 0 ? cy + guide_y0 : cy - guide_y0 - guide.y;
  y_slot  = s > 0 ? cy + guide_y0 - 1 : cy - slot_y1;
  difference() {
    translate([radio_x - guide.x / 2, y_block, 0]) cube(guide);
    translate([radio_x - slot_w / 2, y_slot, -1]) cube([slot_w, slot_y1 - guide_y0 + 1, guide.z + 2]);
  }
}

module base() {
  difference() {
    translate([-wall, -wall, -floor_t]) rbox([outer.x, outer.y, inner.z + floor_t], r_out);
    rbox(inner + [0, 0, 1], r_in);
    translate([-wall - 1, cy - usb_hole[0] / 2, usb_z0]) cube([wall + 2, usb_hole[0], usb_hole[1]]);
  }
  for (s = [-1, 1]) card_guide(s);
}

// Assembled orientation: the plate sits on the walls at z = 0, the lip hangs below.
module lid() {
  lip = [inner.x - 2 * lip_gap, inner.y - 2 * lip_gap];
  difference() {
    union() {
      translate([-wall, -wall, 0]) rbox([outer.x, outer.y, lid_t], r_out);
      translate([lip_gap, lip_gap, -lip_h]) difference() {
        rbox([lip.x, lip.y, lip_h], r_in);
        translate([lip_t, lip_t, -1]) rbox([lip.x - 2 * lip_t, lip.y - 2 * lip_t, lip_h + 2], r_in);
      }
    }
    translate([radio_x, cy, -lip_h - 1]) cylinder(d = ant_hole, h = lid_t + lip_h + 2);
  }
}

// Stand-ins for the electronics, for previews and the fit check only.
pcb_z = pin_len;

// One module per material, so each exports as its own mesh: -D 'part="e_pins"' etc.
usb_z = pcb_z - 1.3;

module e_d1_pcb() { translate([d1_x, cy - d1.y / 2, pcb_z]) cube([d1.x, d1.y, pcb_t]); }

module e_pins() {
  for (s = [-1, 1], i = [0 : 7])
    translate([d1_x + row_x0 + i * 2.54, cy + s * row_gap / 2, 0.01]) cylinder(d = 0.64, h = pin_len, $fn = 8);
}

module header_row(z, h) {
  for (s = [-1, 1])
    translate([d1_x + row_x0 - 1.27, cy + s * row_gap / 2 - 1.27, z]) cube([8 * 2.54, 2.54, h]);
}
module e_headers() { header_row(pcb_z + pcb_t, hdr_h); }
module e_duponts() { header_row(pcb_z + pcb_t + hdr_h, dup_h); }

// USB receptacle on the underside, then the plug and its cable out through the wall.
module e_usb_socket() { translate([d1_x, cy - 3.75, pcb_z - 2.6]) cube([5.5, 7.5, 2.6]); }
module e_usb_plug() {
  translate([d1_x - 18, cy - 5.25, usb_z - 3.5]) cube([18, 10.5, 7]);
  translate([d1_x - 18, cy, usb_z]) rotate([0, -90, 0]) cylinder(d = 3.5, h = 30);
}

module e_radio_pcb() { translate([radio_x - radio.x / 2, cy - radio.y / 2, 0.01]) cube(radio); }
module e_radio_housing() {
  translate([radio_x - radio.x / 2 - housing.x, cy - housing.y / 2, 0.01]) cube(housing);
}
// SMA jack and the antenna's nut, then the rubber.
module e_sma() {
  translate([radio_x, cy, radio.z]) cylinder(d = 6.4, h = 7);
  translate([radio_x, cy, radio.z + 7]) cylinder(d = 9.2, h = 7, $fn = 6);
}
module e_antenna() {
  translate([radio_x, cy, radio.z + 14]) cylinder(d = 9, h = 40);
  translate([radio_x, cy, radio.z + 54]) sphere(d = 9);
}

module e_wires() {
  x_end = radio_x - radio.x / 2 - housing.x;
  top = pcb_z + pcb_t + hdr_h + dup_h;
  pts = [[x_end, 3.1], [x_end - 4, 5], [x_end - 5, 20], [x_end - 7, 36],
         [x_end - 15, 39], [d1_x + 20, 37], [d1_x + 20, top]];
  for (i = [0 : len(pts) - 2]) hull() {
    translate([pts[i][0], cy, pts[i][1]]) sphere(d = 6, $fn = 16);
    translate([pts[i + 1][0], cy, pts[i + 1][1]]) sphere(d = 6, $fn = 16);
  }
}

module electronics() {
  color("royalblue") e_d1_pcb();
  color("gold") e_pins();
  color("dimgray") e_headers();
  color("black") e_duponts();
  color("silver") e_usb_socket();
  color("white") e_usb_plug();
  color("teal") e_radio_pcb();
  color("black") e_radio_housing();
  color("goldenrod") e_sma();
  color("#222") e_antenna();
  color("orange") e_wires();
}

module case_closed() { base(); translate([0, 0, inner.z]) lid(); }

if (part == "base") base();
else if (part == "lid") rotate([180, 0, 0]) translate([0, 0, -lid_t]) lid();
else if (part == "plate") {
  base();
  translate([0, -outer.y - 12, lid_t]) rotate([180, 0, 0]) lid();
}
else if (part == "assembly") { color("lightgray") case_closed(); electronics(); }
else if (part == "exploded") {
  color("lightgray") base();
  color("lightgray", 0.85) translate([0, 0, inner.z + 28]) lid();
  electronics();
}
else if (part == "section") {
  color("lightgray") intersection() {
    case_closed();
    translate([-50, cy, -50]) cube([200, 100, 200]);
  }
  electronics();
}
else if (part == "fit") intersection() { case_closed(); electronics(); }
else if (part == "lid_in_place") translate([0, 0, inner.z]) lid();
else if (part == "e_d1_pcb") e_d1_pcb();
else if (part == "e_pins") e_pins();
else if (part == "e_headers") e_headers();
else if (part == "e_duponts") e_duponts();
else if (part == "e_usb_socket") e_usb_socket();
else if (part == "e_usb_plug") e_usb_plug();
else if (part == "e_radio_pcb") e_radio_pcb();
else if (part == "e_radio_housing") e_radio_housing();
else if (part == "e_sma") e_sma();
else if (part == "e_antenna") e_antenna();
else if (part == "e_wires") e_wires();
