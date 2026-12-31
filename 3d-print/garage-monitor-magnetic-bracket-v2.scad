// Garage cold storage monitor — V2 four-magnet right-angle mount.
// mm. Prints in exported orientation: enclosure attachment flange on bed.
// Original screw locations, side offset and cable clearance are retained.
// Mount on either side by rotating 180 degrees in the rear-cover plane.
$fn=80;
case_h=54;
screw_inset=5.5;
screw_d=3.6;
mount_t=3.5;
mount_width=15;
side_gap=8;
mag_flange_t=4.5;
mag_flange_depth=34;
mag_d=10.4;       // nominal 10 mm diameter magnet + fit tolerance
mag_depth=1.8;    // nominal 2 mm thickness leaves 0.2 mm proud before glue
mag_positions=[10,44];
mag_depth_centres=[10,25];
grip_width=26;    // along the flange projection (z)
grip_height=16;   // vertical direction (y)
grip_recess=0.8;  // target 1 mm rubber including adhesive; adjust to actual stock
grip_z=4;
grip_y=(case_h-grip_height)/2;
cable_clear=8;
gusset_t=3.2;
gusset_height=25;
eps=0.05;

assert(mag_depth<mag_flange_t);
assert(grip_recess<mag_flange_t);
assert(side_gap>mag_flange_t);
assert(min(mag_depth_centres)-mag_d/2>mount_t);
assert(max(mag_depth_centres)+mag_d/2<mag_flange_depth);
assert(mag_depth_centres[1]-mag_depth_centres[0]>mag_d+2);
assert(mag_positions[0]+mag_d/2<grip_y-2);
assert(mag_positions[1]-mag_d/2>grip_y+grip_height+2);
assert(grip_z>mount_t && grip_z+grip_width<mag_flange_depth);

module gusset(y) {
  translate([0,y+gusset_t,0]) rotate([90,0,0])
    linear_extrude(height=gusset_t)
      polygon([[-side_gap+mag_flange_t-0.2,mount_t-0.2],
               [mount_width-1,mount_t-0.2],
               [-side_gap+mag_flange_t-0.2,gusset_height]]);
}
module bracket() {
 difference() {
  union() {
   // Original flat attachment flange and extended perpendicular magnet face.
   translate([-side_gap,0,0]) cube([side_gap+mount_width,case_h,mount_t]);
   translate([-side_gap,0,0]) cube([mag_flange_t,case_h,mag_flange_depth]);
   gusset(0);
   gusset(case_h-gusset_t);
  }
  // Original enclosure screw centres: 5.5 mm inset; 43 mm apart.
  for(y=[screw_inset,case_h-screw_inset])
    translate([screw_inset,y,-eps]) cylinder(d=screw_d,h=mount_t+2*eps);
  // Original side cable relief, reversible left/right.
  for(y=[15,case_h-15])
    translate([-side_gap+mag_flange_t,y-cable_clear/2,-eps])
      cube([side_gap-mag_flange_t+mount_width+eps,cable_clear,mount_t+2*eps]);
  // Four blind recesses on the freezer-facing surface, 15 x 34 mm spacing.
  for(y=mag_positions,z=mag_depth_centres)
    translate([-side_gap-eps,y,z])
      rotate([0,90,0]) cylinder(d=mag_d,h=mag_depth+eps);
  // Shallow rubber-pad pocket midway between both magnet rows.
  // Nominal 26 x 16 x 0.8. Rubber must not lift magnets away from steel.
  translate([-side_gap-eps,grip_y,grip_z])
    cube([grip_recess+eps,grip_height,grip_width]);
 }
}
translate([side_gap,0,0]) bracket();
