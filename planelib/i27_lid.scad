// i27: one push-on lid from behind the flight controller to the nose tip.
// The nose with camera, pan servo, video transmitter and antennas is part of the lid.
// Place the lid "slide" mm too far forward, drop it in, push it back until the nose meets the bulkhead,
// then secure it with one M3 screw from below the nose.
// x = flight direction, y = up, z = right wing. CG is at x=-30.

include <inspectoer.scad>
include <fuselage2.scad>
module boom(){}                 // fuselage2.scad draws the boom, switch it off here

part = "both";                  // "lid", "tub", "both", "clash" (overlap lid/tub), "parts" (overlap lid/components)
move = 0;                       // lid position: 0 = locked, slide = drop in position
lift = 0;                       // lid lifted by this height
batteries = 1;                  // 1 or 2, for display and checks
show_parts = true;

// hook geometry, same as in lid_test.scad
clr    = 0.3;                   // copy the value that worked for the test print
lipT   = 3;
hookT  = 3.5;
hookL  = 20;
pitch  = 45;
slide  = pitch/2;
tongue = 2.7;
ySplit = 20;                    // parting line, above the wing root (max. y=18.2)
xi     = 47.6;                  // smallest inner half width in the hook area
lipX   = xi-3.5;
hookTop = ySplit-lipT-clr;
xHooks = [8, 8+pitch, 8+2*pitch];

xRear  = -115;                  // rear end of the lid
xBulk  = 213;                   // rear side of the bulkhead
bulkT  = 3;
gap    = 0.2;
xNose  = xBulk+bulkT+gap;       // start of the nose
wallT  = 5;

// components
servoX  = 234;  servoBottom = -12;  earY = servoBottom+15.9;  // check the ear height on the real servo
shaftX  = servoX+23.2/2-5.9;
ballC   = [shaftX, servoBottom+25.5+15.5, 0];
ballD   = 35;
vtxX    = 160;  vtxFloor = 24.5;  vtxS = 34.5;
battY   = -0.7;
plug    = [9,16];               // cutout for the video connector in the bulkhead (y,z)
plugServo = [4,9];              // cutout for the servo connector
xAnt    = 122;

module outer() xmove(fl-260) xflip() vnf_polyhedron( fvnf_0 );
module inner() xmove(fl-260) xflip() vnf_polyhedron( vnf_small_offset( fvnf_0, -wallT ) );
module sides() { children(); mirror([0,0,1]) children(); }
module box(x0,x1,y0,y1,z0,z1) translate([x0,y0,z0]) cube([x1-x0,y1-y0,z1-z0]);

// space of the lid without the hooks
module lidSpace(g=0) {
    box(xRear-g, 300, ySplit, 100, -100, 100);
    box(xNose-g, 300, -100, 100, -100, 100);
}

// block growing from z0 to z1 with 45 degree ends
module nub( z0, z1, y0, y1, l, lead=0 ) {
    d = abs(z1-z0);
    hull(){
        translate([d, y0, min(z0,z1)]) cube([l-2*d, y1-y0, d]);
        translate([0, y0, z0-0.05]) cube([l, y1-y0-lead, 0.1]);
    }
}

module tub() {
    difference(){
        union(){
            difference(){
                fuse2Segment([0,1,2,3]);
                lidSpace(gap);
                box(xBulk-10,300,ySplit-0.01,100,-100,100);
            }
            intersection(){ outer(); box(xBulk,xBulk+bulkT,-100,ySplit,-100,100); }
            // lips
            intersection(){
                outer();
                sides() for(x=xHooks) translate([x,0,0]) {
                    nub( xi+0.5, lipX, ySplit-lipT, ySplit, hookL );
                    box(0,hookL,ySplit-lipT,ySplit,xi,xi+5);
                }
            }
            // pins hold the nose in height and sideways
            sides() translate([xBulk+bulkT-1,0,36]) yrot(90) { cylinder(d=4,h=5,$fn=30); translate([0,0,5]) cylinder(d1=4,d2=2,h=2,$fn=30); }
            // tab for the M3 locking screw
            intersection(){ inner(); box(xBulk+1,xBulk+14,-19.6,-14,-7,7); }
        }
        translate([xBulk+9,-30,0]) xrot(-90) cylinder(d=4,h=20,$fn=30);        // M3 insert
        box(xBulk-1,xBulk+bulkT+1,-9,-9+plug.x,18,18+plug.y);                   // video connector
        box(xBulk-1,xBulk+bulkT+1,-9,-9+plugServo.x,-18-plugServo.y,-18);       // servo connector
    }
}

module lid() {
    zt = lipX-clr;
    difference(){
        union(){
            difference(){
                intersection(){ outer(); lidSpace(); }
                inner();
            }
            intersection(){
                outer();
                union(){
                    // tray for the video transmitter
                    box(vtxX-vtxS/2-1.5, vtxX+vtxS/2+1.5, vtxFloor-1.5, 100, -vtxS/2-1.5, vtxS/2+1.5);
                    // servo shelf
                    box(xNose, 252, earY-3, earY, -100, 100);
                    // sockets for the pins
                    sides() box(xNose, xNose+9, -5, 5, 31, 100);
                }
            }
            // tongue and hooks
            sides() {
                intersection(){
                    outer();
                    union(){
                        box(xHooks[0]-3, xHooks[2]+hookL+3, ySplit, ySplit+4, zt-tongue, 100);
                        hull(){
                            box(xHooks[0]-3, xHooks[2]+hookL+3, ySplit+3.9, ySplit+4, zt-tongue, 60);
                            box(xHooks[0]-3, xHooks[2]+hookL+3, ySplit+3.9, ySplit+9, zt+2, 60);
                        }
                    }
                }
                box(xHooks[0]-3, xHooks[2]+hookL+3, hookTop-hookT, ySplit+0.1, zt-tongue, zt);
                for(x=xHooks) translate([x,0,0]) nub( zt-0.1, xi-clr, hookTop-hookT, hookTop, hookL, lead=0.8 );
            }
            // rear tongue, slides below the closed fuselage
            intersection(){
                outer();
                union(){
                    box(xRear+0.5, xRear+12, 16.5, ySplit+1, -15, 15);
                    box(xRear-8, xRear+1, 16.5, 18.7, -15, 15);
                }
            }
            // antenna holders
            sides() antenna() cylinder(d=8,h=26,$fn=40);
        }
        // transmitter: open at the top, cooled by the air stream
        box(vtxX-vtxS/2, vtxX+vtxS/2, vtxFloor, 100, -vtxS/2, vtxS/2);
        for(a=[10,12.75], x=[-a,a], z=[-a,a]) translate([vtxX+x,vtxFloor-3,z]) xrot(-90) cylinder(d=2.2,h=6,$fn=20);
        box(vtxX+vtxS/2-1, vtxX+vtxS/2+20, vtxFloor, vtxFloor+5, -8, 8);        // cables to the nose
        sides() translate([xAnt+6,vtxFloor+1.5,10]) box(0,vtxX-vtxS/2-xAnt,0,4,0,5); // antenna cables
        sides() antenna() translate([0,0,-12]) cylinder(d=3.25,h=60,$fn=30);
        // camera ball and servo, mounted from the top
        translate(ballC) sphere(d=ballD+1.4,$fn=80);
        box(servoX-17, servoX+17, earY, 60, -6.6, 6.6);
        box(servoX-12, servoX+12, earY-10, earY+1, -6.4, 6.4);
        for(x=[-14,14]) translate([servoX+x,earY-4,0]) xrot(-90) cylinder(d=1.6,h=6,$fn=20);
        sides() box(xNose+3, xNose+20, earY-4, earY+1, 14, 28);                 // cables pass the shelf
        // pins and locking screw
        sides() translate([xNose-1,0,36]) yrot(90) cylinder(d=4.4,h=8.5,$fn=30);
        translate([xBulk+9,-60,0]) xrot(-90) cylinder(d=3.4,h=50,$fn=30);
        translate([xBulk+9,-60,0]) xrot(-90) cylinder(d=6.5,h=60-25,$fn=30);
    }
}

module antenna() translate([xAnt,34,14]) xrot(35) yrot(0) xrot(-90) yrot(-15) children();

module battery() for(i=[0:batteries-1])
    translate([batteries==1 ? 172 : 31+80*i, battY, 0]) cube([batteries==1?80:79.9,45,45],center=true);

module lidParts() {   // components carried by the lid
    box(vtxX-33.5/2, vtxX+33.5/2, vtxFloor+0.1, vtxFloor+10.6, -33.5/2, 33.5/2);
    box(servoX-11.6, servoX+11.6, servoBottom, servoBottom+22.5, -6.05, 6.05);
    box(servoX-16.3, servoX+16.3, earY+0.05, earY+2.5, -6.05, 6.05);
    translate(ballC) sphere(d=ballD,$fn=80);
}
module lid_placed() translate([move,lift,0]) children();

if( part=="lid" ) lid();
if( part=="tub" ) tub();
if( part=="both" ) {
    color("LightGray") tub();
    lid_placed() { color("Orange") lid(); if(show_parts) color("DimGray") lidParts(); }
    if(show_parts) color("RoyalBlue") battery();
}
if( part=="clash" ) intersection(){ union(){ tub(); battery(); } lid_placed() { lid(); lidParts(); } }
if( part=="parts" ) intersection(){ lid(); lidParts(); }
if( part=="battery" ) intersection(){ tub(); battery(); }
