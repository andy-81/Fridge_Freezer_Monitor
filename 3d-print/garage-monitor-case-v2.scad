// Garage cold storage monitor, revision 2. Dimensions in mm.
// Based on photographs: verify physical fit before soldering or committing final assembly.
// Render part = "front", "rear", "diffuser", or "fit_test".
// Front and rear are printed flat, outside face on the print bed.
part = "front";
$fn = 48;
W=90; H=54; D=21; wall=2.0; face=2.0; lid=2.4;
radius=3.0;
screen_w=72; screen_h=30;
// Front is viewed from opposite side to CAD: +X moves PCB left in use.
screen_mount_shift=2.5;
screen_x=(W-screen_w)/2+screen_mount_shift; screen_y=18;
window_w=50.5; window_h=25.1;
// Centre aperture on enclosure/LED. Combined correction is 5 mm:
 // PCB moves 2.5 mm left and aperture moves 2.5 mm right as viewed from front.
window_x=W/2; window_y=screen_y+15;
display_z=4.3;
display_holes=[[screen_x+3,screen_y+3],[screen_x+69,screen_y+3],
               [screen_x+3,screen_y+27],[screen_x+69,screen_y+27]];
led_w=17.6; led_h=12.8;
led_x=W/2; led_y=8.0;  // physical LED centre, not board centre
led_board_y=led_y-4.1;
led_hole_dx=12.8; led_hole_y=led_board_y+10.2;
led_z=5.1;
case_holes=[[5.5,5.5],[W-5.5,5.5],[5.5,H-5.5],[W-5.5,H-5.5]];
pcb_w=18.0; pcb_h=22.5;
pcb_x=W/2; pcb_y=2.0;
cable_y=15; cable_width=5.5;
usb_width=12.5;

module roundbox(w,h,z,r) {
    hull() for(x=[r,w-r],y=[r,h-r])
        translate([x,y,0]) cylinder(r=r,h=z);
}
module boss(x,y,d,h,pilot,base=face) {
    translate([x,y,base-0.05])
    difference() {
        cylinder(d=d,h=h-base+0.05);
        translate([0,0,0.3]) cylinder(d=pilot,h=h-base+0.1);
    }
}
module screen_bosses() {
    for(p=display_holes) boss(p[0],p[1],5.0,display_z,2.0);
}
module led_bosses() {
    for(x=[led_x-led_hole_dx/2,led_x+led_hole_dx/2])
        boss(x,led_hole_y,4.8,led_z,2.0);
}
module front_face() {
    difference() {
        roundbox(W,H,face,radius);
        translate([window_x-window_w/2,window_y-window_h/2,-0.1])
            cube([window_w,window_h,face+0.2]);
        translate([led_x,led_y,-0.1]) cylinder(d=6.2,h=face+0.2);
    }
}
module case_bosses() {
    difference() {
        union() {
            for(p=case_holes) boss(p[0],p[1],7.2,D,2.6);
            // Reinforce upper-right rear screw boss to both adjacent walls;
            // retain access to the unchanged rear screw and bracket holes.
            translate([84.5,47.2,face-0.05])
                cube([4,2.6,D-face+0.05]);
            translate([83.2,48.5,face-0.05])
                cube([2.6,4,D-face+0.05]);
        }
        // Relief for rounded PCB corner, across full insertion direction.
        // Nominal PCB corner radius ~3 mm; clearance 0.35 mm.
        translate([screen_x-0.35,screen_y-0.35,face-0.1])
            roundbox(screen_w+0.7,screen_h+0.7,D-face+0.3,3.35);
        // Reinforcement must not fill the existing screw pilot.
        translate([84.5,48.5,face+0.25])
            cylinder(d=2.6,h=D-face+0.1);
    }
}
module front() {
    difference() {
        union() {
            front_face();
            difference() {
                // Ring starts slightly inside face for robust intersection.
                translate([0,0,face-0.05]) roundbox(W,H,D-face+0.05,radius);
                translate([wall,wall,face-0.10]) roundbox(W-2*wall,H-2*wall,D-face+0.3,max(radius-wall,0.6));
            }
            screen_bosses();
            led_bosses();
            case_bosses();
        }
        // Rear-open notches for two probe cables; no supports required.
        for(x=[-0.2,W-wall-0.1])
            translate([x,cable_y-cable_width/2,D-7])
                cube([wall+0.4,cable_width,7.2]);
        // USB-C plug opening at bottom edge, aligned to rear cradle.
        translate([W/2-usb_width/2,-0.2,D-8.5])
            cube([usb_width,wall+0.4,8.7]);
    }
}
// Rear is viewed from the inside in CAD, symmetric in x to assemble by
// turning the part over side-to-side. USB opening remains on y=0.
module rear() {
    difference() {
        union() {
            roundbox(W,H,lid,radius);
            // Open locator cradle: board rests on 1.5 mm insulating foam tape.
            // Keep the antenna end free of hardware and allow solder wires.
            for(x=[pcb_x-pcb_w/2-1.5,pcb_x+pcb_w/2+0.5], y=[pcb_y+3,pcb_y+13])
                translate([x,y,lid-0.05]) cube([1.0,3.0,3.2]);
            // Two end stops leave road for USB plug and antenna.
            for(x=[pcb_x-pcb_w/2-0.5,pcb_x+pcb_w/2-2])
                translate([x,pcb_y-0.4,lid-0.05]) cube([2.5,1.1,3.2]);
            // Mounting pads for adhesive strips or magnets; no holes through rear.
            // Cable tie anchors are raised bridges with open sides.
            for(x=[13,W-13]) {
                for(dx=[-3,1.5])
                    translate([x+dx,cable_y-2,lid-0.05]) cube([1.5,4,3.1]);
                translate([x-3,cable_y-2,lid+1.8]) cube([6,4,1.25]);
            }
        }
        for(p=case_holes)
            translate([p[0],p[1],-0.1]) cylinder(d=3.3,h=lid+0.2);
    }
}
module diffuser() {
    // Print translucent PETG; flange glues to inside, stem fills front opening.
    union() {
        cylinder(d=8.0,h=0.8);
        translate([0,0,0.75]) cylinder(d=5.9,h=1.9);
    }
}
module fit_test() {
    // Low-material first-fit panel checks window, mounts and indicator alignment.
    union() { front_face(); screen_bosses(); led_bosses(); }
}
if (part=="front") front();
else if (part=="rear") rear();
else if (part=="diffuser") diffuser();
else if (part=="fit_test") fit_test();
