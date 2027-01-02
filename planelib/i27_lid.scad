// i27: push-on battery lid and a separate rear hood.
// Front lid: the nose with camera, pan servo, video transmitter and antennas is part of it.
//   Place it "slide" mm too far forward, drop it in, push it back until the nose meets the bulkhead,
//   then secure it with one M3 screw from below the nose.
// Rear hood (flight controller, GPS, ESCs): rear tongue below the fuselage, two M3 screws at the front.
// The bulkhead and the nose have no printed pins: glue two short GFK rods into the bulkhead, and the "tab" from behind.
// x = flight direction, y = up, z = right wing. CG is at x=-30.

include <inspectoer.scad>
include <fuselage2.scad>
use <../scad_files/ws_servo_cam.scad>
module boom(){}                 // fuselage2.scad draws the boom, switch it off here

part = "both";                  // "front", "rear", "tub", "tab", "both", or a print part, see printParts
move = 0;                       // front lid position: 0 = locked, slide = drop in position
lift = 0;                       // front lid lifted by this height
batteries = 1;                  // 1 or 2, for display and checks
show_parts = true;

// hook geometry, same as in lid_test.scad
clr    = 0.3;                   // 0.3 worked for the test print (ABS)
lipT   = 3;
hookT  = 3.5;
hookL  = 20;
pitch  = 45;
slide  = pitch/2;
tongue = 2.7;
ySplit = 20;                    // parting line, above the wing root (max. y=18.2)
xi     = 42.6;                  // smallest inner half width in the hook area
lipX   = xi-3.5;
hookTop = ySplit-lipT-clr;
xHooks = [for(i=[0:3]) -13+i*pitch];   // no hook at the joints x=30 and xCut
xH0    = xHooks[0]-3;            // tongue start and end
xH1    = xHooks[3]+hookL+9;
xCut   = 104;                   // joint of the two front lid parts
xTip   = 263;                   // joint of the nose tip, in front of the camera
// print parts, max. height 200mm: name, x from, x to. They are printed with the front side down, only the tab,
// the nose tip and tub1 stand on their rear side.
printParts = [ ["print_tip",xTip,300], ["print_nose",xCut,xTip], ["print_lid",-100,xCut], ["print_hood",-200,0],
               ["print_tub0",-300,-140], ["print_tub1",-150,30], ["print_tub2",20,300], ["print_tab",200,300] ];

xRear  = -115;                  // rear end of the rear hood
xSplit = -20;                   // front lid / rear hood
xBulk  = 213;                   // rear side of the bulkhead
bulkT  = 3;
gap    = 0.2;
xNose  = xBulk+bulkT+gap;       // start of the nose
wallT  = 5;

// components
// FT90M, data sheet: body 23.2x12, 32.5 with ears, ears 16.8 above the bottom, total height 25.5
servoX  = 234;
servoBottom = -2;               // also sets the camera height
earY    = servoBottom+16.8;
shaftX  = servoX+23.2/2-5.5;
hornTop = servoBottom+29;       // top of the servo horn, measured
hornT   = 1.5;                  // thickness of the arms, measured
camR    = 18.5;                 // free turning radius for fork and camera
camY    = servoBottom+22;       // floor of the camera recess, below the horn
vtxX    = 160;  vtxFloor = 25;
tray    = [135,187,21];         // transmitter recess: x from, x to, half width. Leaves space for the plugs on all sides
// battery bed: the inner shape is only 50mm wide here and has a flat floor for two strips of 25mm velcro side by side.
// The space around it is solid, the slicer fills it with little infill.
bedX    = [-22,xBulk-0.5];      // from, to
bedY    = -25.3;                // top of the floor
bedW    = 50;                   // inner width
bedTop  = 5;                    // top of the sides: guides the battery, leaves space for cables below the hooks
bedEnd  = 186;                  // the sides end here, free space for the plugs at the bulkhead
// pocket for the XT60 battery connector in the left side of the bed, a 3mm wall to the battery remains
xtX     = [56,101];             // flat part. 45 degree ramps at both ends: for the cables, printed without support
xtZ     = [28,45];              // from, to (left side, z is negative)
xtD     = 20;                   // depth below bedTop
velcro  = 3;                    // hook and loop together, estimated
battY   = bedY+velcro+45/2;     // center of the battery
// flight controller SpeedyBee F405 Wing (52x32x19), long side in flight direction
fcX     = -80;  fcY = -15;      // center, lower side of the board
fcHoles = [31,22];              // x,z
fcScrew = 2.5;                  // M3 cuts its own thread
plug    = [6,13];               // the 4 pin Dubox plug (10.2 x 2.6mm) of the video system passes the bulkhead (y,z)
plugServo = [6,10];             // same for the 3 pin servo plug
xAnt    = 122;
antFin  = 13;                   // length of the fin in front of the antenna holders, ends behind the transmitter recess
// ventilation: NACA inlets in both sides of the fuselage, above the battery bed and the rods. The air leaves through the holes in the tail
ventX   = [166,206];            // throat, tip
ventY   = [5.5,16.5];
// the transmitter stands on 3mm pads, two NACA inlets in front of it blow below and above it, outlet behind it
vtxGap  = 3;
vtxIn   = [187,219];            // throat, tip
vtxInZ  = [9,20];               // outside of the channel for the camera cable
vtxOutZ = 9;                    // half width of the outlet, between the antenna holders
pinD    = 2;                    // guide pins, cut from the same 1.5mm GFK rod as the long rods
screwX  = -30; screwZ = 43;     // screws of the rear hood

module outer() xmove(fl-260) xflip() vnf_polyhedron( fvnf_0 );
module inner() xmove(fl-260) xflip() vnf_polyhedron( vnf_small_offset( fvnf_0, -wallT ) );
module sides() { children(); mirror([0,0,1]) children(); }
module box(x0,x1,y0,y1,z0,z1) translate([x0,y0,z0]) cube([x1-x0,y1-y0,z1-z0]);

// outline of a NACA inlet: throat at x=0 (extended by e to the rear), tip at x=l, width w
module nacaOutline(l,w,e=0) let( h=[.5,.49,.45,.41,.365,.31,.24,.155,.1,.08,.083] ) polygon([
    [-e,-w/2], for(i=[0:10]) [l*i/10,-w*h[i]], for(i=[10:-1:0]) [l*i/10,w*h[i]], [-e,w/2] ]);

// inlet in the right side of the fuselage, the rear edge is sloped to the inside
module sideVent() intersection(){
    translate([ventX[0],(ventY[0]+ventY[1])/2,30]) linear_extrude(40) nacaOutline(ventX[1]-ventX[0], ventY[1]-ventY[0], e=8);
    translate([0,30,0]) xrot(90) linear_extrude(40) polygon([[ventX[1]+1,42.9],[ventX[0],40.5],[ventX[0]-5.5,40.5],[ventX[0]+1.5,48],[ventX[0]+1.5,70],[ventX[1]+1,70]]);
}

// air guides of the transmitter. wall>0: the material below them
module vtxDucts(wall=0) {
    sides() intersection(){
        if(wall>0) box(tray[1],vtxIn[1],0,100,vtxInZ[0]-wall,vtxInZ[1]+wall);
        else translate([vtxIn[0],100,(vtxInZ[0]+vtxInZ[1])/2]) xrot(90) linear_extrude(100) nacaOutline(vtxIn[1]-vtxIn[0], vtxInZ[1]-vtxInZ[0], e=2);
        translate([0,0,-50]) linear_extrude(100) polygon([[vtxIn[0]-2,vtxFloor-wall],[vtxIn[0],vtxFloor-wall],[vtxIn[1]+1,31-wall],[vtxIn[1]+1,100],[vtxIn[0]-2,100]]);
    }
    // outlet, 45 degree: no support needed
    translate([0,0,-vtxOutZ-wall]) linear_extrude(2*(vtxOutZ+wall)) polygon([[tray[0]+1,vtxFloor-wall],[tray[0]-wall/2,vtxFloor-wall],[tray[0]-30-wall/2,vtxFloor+30-wall],[tray[0]+1,vtxFloor+30]]);
}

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

// solid material around the battery. The teeth of the fuselage joint (x=25 to 30) stay free, there it only touches the inner wall
module bed() difference(){
    intersection(){
        union(){
            intersection(){ inner(); union(){ box(-100,24,-100,100,-48,48); box(24,300,-100,100,-100,100); } }  // not into the recess of the wing root
            intersection(){ xmove(fl-260) xflip() vnf_polyhedron( vnf_small_offset( fvnf_0, -wallT+1 ) ); union(){ box(-100,24,-100,100,-48,48); box(31,300,-100,100,-100,100); } }
        }
        union(){
            // 45 degree at the ends: printed without support (tub1 stands on its rear side, tub2 on the front side)
            translate([0,0,-60]) linear_extrude(120) polygon([[bedX[0],bedY],[xBulk+1,bedY],[xBulk+1,-60],[bedX[0]-35,-60]]);
            sides() translate([0,-60,0]) xrot(-90) linear_extrude(bedTop+60) polygon([[bedX[0],-bedW/2],[bedEnd,-bedW/2],[bedEnd+35,-bedW/2-35],[bedX[0]-35,-bedW/2-35]]);
        }
    }
    sides() fuse2Finger(0);     // keep the finger grips
    wingElectric();             // keep the tunnels for the cables to the wings
    box(-28,-8,3,20,-60,60);    // the front tunnel is open at the top here
    xTube(diameter=dBar1, tubeoffset=tubeOffset1);
    xtPocket();
}

module xtPocket() translate([0,0,-xtZ[1]]) linear_extrude(xtZ[1]-xtZ[0]) polygon([[xtX[0],bedTop-xtD],[xtX[1],bedTop-xtD],
    [xtX[1]+xtD+1,bedTop+1],[xtX[1]+xtD+1,hookTop],[xtX[0]-xtD-1,hookTop],[xtX[0]-xtD-1,bedTop+1]]);

// four posts for the flight controller, 45 degree on the rear side: printed without support
module fcPosts() for(x=[-1,1]*fcHoles.x/2, z=[-1,1]*fcHoles.y/2) translate([fcX+x,0,z]) hull(){
    translate([0,-26.5,0]) xrot(-90) cylinder(d=7,h=fcY+26.5,$fn=40);
    translate([-fcY-26.5,-26.5,0]) xrot(-90) cylinder(d=7,h=0.1,$fn=40);
}

// segs: segments of the fuselage, they have teeth at the joints x=-140, 30 and 200
module tub(segs=[0,1,2,3]) {
    x0 = min(segs)==0 ? -300 : min(segs)==1 ? -140 : 30;
    x1 = max(segs)==0 ? -140 : max(segs)==1 ? 30 : 300;
    difference(){
        union(){
            difference(){
                union(){
                    fuse2Segment(segs);
                    // segments 2 and 3 are one part, close the gap of the joint
                    if(max(segs)==3) difference(){ intersection(){ outer(); box(192,xBulk+1,-100,100,-100,100); } inner(); }
                }
                lidSpace(gap);
                box(xBulk-10,300,ySplit-0.01,100,-100,100);
                // free way for the hooks (the wing root recess bulges into the fuselage)
                sides() box(xH0-1, xH1+slide+1, hookTop-hookT-0.5, ySplit, lipX-clr-tongue-0.5, xi);
            }
            if(x1>xBulk) intersection(){ outer(); box(xBulk,xBulk+bulkT,-100,ySplit,-100,100); }
            intersection(){ bed(); box(x0,x1,-100,100,-100,100); }
            if(min(segs)<=1 && max(segs)>=1) intersection(){ outer(); fcPosts(); }
            // lips
            intersection(){
                outer();
                box(x0,x1,-100,100,-100,100);
                sides() for(x=xHooks) translate([x,0,0]) {
                    nub( xi+0.5, lipX, ySplit-lipT, ySplit, hookL );
                    box(0,hookL,ySplit-lipT,ySplit,xi,xi+5);
                }
            }
            // blocks for the guide rods and for the screws of the rear hood
            intersection(){
                outer();
                box(x0,x1,-100,100,-100,100);
                union(){
                    sides() box(xBulk-8, xBulk+1, -5, 5, 31, 100);
                    sides() translate([0,ySplit,0]) xrot(90) linear_extrude(ySplit-11)     // 45 degree on the rear side
                        polygon([[screwX+6,screwZ-5],[screwX-6,screwZ-5],[screwX-16,48],[screwX+6,48]]);
                }
            }
        }
        if(max(segs)>=2) sides() sideVent();
        if(max(segs)>=2) xtPocket();       // also cut into the inner side of the wall, 3mm remain
        // the battery bed is cut into the lower wall at the front
        if(x1>xBulk) box(150,bedX[1],bedY,-12,-bedW/2,bedW/2);
        for(x=[-1,1]*fcHoles.x/2, z=[-1,1]*fcHoles.y/2) translate([fcX+x,fcY-8,z]) xrot(-90) cylinder(d=fcScrew,h=20,$fn=30);
        // keep the holes for the long GFK rods open, also in the bulkhead and the blocks
        fuse2Tubes();
        sides() box(-14,-8.5,-0.5,3,46,53);         // splinters between the side rod and the front cable tunnel
        // the long rods leave the bulkhead at an angle of about 15 degree, the nose needs straight guide pins
        sides() translate([xBulk-7,0,36]) yrot(90) cylinder(d=pinD,h=20,$fn=30);
        sides() translate([screwX,12,screwZ]) xrot(-90) cylinder(d=insertM3,h=20,$fn=30); // M3 insert
        box(xBulk-1,xBulk+bulkT+1,-19.7,-13.9,-7.1,7.1);                        // slot for the tab
        box(xBulk-1,xBulk+1.5,-21.2,-12.4,-9.1,9.1);                            // recess for its flange
        box(xBulk-1,xBulk+bulkT+1,-9,-9+plug.x,18,18+plug.y);                   // video connector
        box(xBulk-1,xBulk+bulkT+1,-9,-9+plugServo.x,-18-plugServo.y,-18);       // servo connector
    }
}

// separate part, glued into the bulkhead from behind, holds the M3 locking screw
module tab() difference(){
    union(){
        box(xBulk,xBulk+14,-19.6,-14,-7,7);
        box(xBulk,xBulk+1.4,-21,-12.6,-9,9);
    }
    translate([xBulk+9,-30,0]) xrot(-90) cylinder(d=insertM3,h=20,$fn=30);     // M3 insert
}

module shell(x0,x1) difference(){ intersection(){ outer(); lidSpace(); box(x0,x1,-100,100,-100,100); } inner(); }

// flat tongue at the rear end of a lid, slides below the part behind it
module rearTongue(x, y, w) {
    box(x-8, x+10, y-2.2, y, -w, w);
    box(x+0.5, x+10, y-2.2, y+3, -w, w);
}

module rearHood() difference(){
    union(){
        shell(xRear,xSplit-gap);
        intersection(){ outer(); rearTongue(xRear, 18.7, 15); }
        intersection(){ outer(); sides() box(screwX-6, screwX+6, ySplit, 60, screwZ-5, 100); }
    }
    sides() translate([screwX,10,screwZ]) xrot(-90) cylinder(d=3.4,h=40,$fn=30);
    sides() translate([screwX,ySplit+3.5,screwZ]) xrot(-90) cylinder(d=6.5,h=40,$fn=30);
}

module frontLid() {
    zt = lipX-clr;
    difference(){
        union(){
            shell(xSplit,300);
            intersection(){
                outer();
                union(){
                    // tray for the video transmitter
                    box(tray[0]-1.5, tray[1]+1.5, vtxFloor-1.5, 100, -tray[2]-1.5, tray[2]+1.5);
                    // 45 degree below the front wall of the recess, no support needed
                    hull(){
                        box(tray[1], tray[1]+1.5, vtxFloor-1.5, 40, -tray[2]-1.5, tray[2]+1.5);
                        box(tray[1], tray[1]+12, vtxFloor+9, 40, -tray[2]-1.5, tray[2]+1.5);
                    }
                    vtxDucts(wall=1.5);
                    // material below the channel for the camera cable
                    camCable(d=9, dy=0);
                    // servo shelf
                    box(xNose, 252, earY-3, earY, -100, 100);
                    // floor of the camera recess
                    translate([shaftX,camY-3,0]) xrot(-90) cylinder(r=camR+2,h=3);
                    // blocks for the pins of the nose tip
                    sides() box(xTip-8, xTip+12, -1, 7, 12.5, 40);
                    // sockets for the guide rods
                    sides() box(xNose, xNose+9, -5, 5, 31, 100);
                }
            }
            // tongue and hooks
            sides() {
                intersection(){
                    outer();
                    union(){
                        box(xH0, xH1, ySplit, ySplit+4, zt-tongue, 100);
                        hull(){
                            box(xH0, xH1, ySplit+3.9, ySplit+4, zt-tongue, 60);
                            box(xH0, xH1, ySplit+3.9, ySplit+9, zt+2, 60);
                        }
                    }
                }
                hull(){  // 45 degree at the front end, no support needed
                    box(xH0, xH1, ySplit, ySplit+0.1, zt-tongue, zt);
                    box(xH0, xH1-(ySplit-hookTop+hookT), hookTop-hookT, ySplit, zt-tongue, zt);
                }
                for(x=xHooks) translate([x,0,0]) nub( zt-0.1, xi-clr, hookTop-hookT, hookTop, hookL, lead=0.8 );
            }
            rearTongue(xSplit, 26.8, 15);
            // antenna holders, they end at the inner side of the lid. Fin in front: printed without support
            difference(){
                sides() antenna() hull(){ cylinder(d=8,h=26,$fn=40); translate([antFin,0,0]) cylinder(d=2,h=6.5,$fn=20); }
                inner();
            }
        }
        // transmitter: open at the top, cooled by the air stream
        difference(){
            box(tray[0], tray[1], vtxFloor, 100, -tray[2], tray[2]);
            // pads for both hole patterns, 45 degree on the front side
            for(x=[-1,1], z=[-1,1]) hull() for(a=[10,12.75]) translate([vtxX+x*a,vtxFloor-0.1,z*a]) xrot(-90) {
                cylinder(d=5,h=vtxGap+0.1,$fn=30);
                translate([vtxGap,0,0]) cylinder(d=5,h=0.1,$fn=30);
            }
        }
        vtxDucts();
        for(a=[10,12.75], x=[-a,a], z=[-a,a]) translate([vtxX+x,vtxFloor-3,z]) xrot(-90) cylinder(d=2.2,h=6+vtxGap,$fn=20);
        box(tray[1]-1, tray[1]+15, vtxFloor, vtxFloor+5, -8, 8);                // cables to the nose
        // antenna holders like on the i26: both cables leave the transmitter to the rear, cross in a wide arc and get to the
        // opposite holder from the inside. They are laid in through the slit, the antenna (3.3mm) is clamped in the bore.
        sides() antenna() translate([0,0,5]) { cylinder(d=3.25,h=60,$fn=30); translate([-1,0,0]) cube([2,10,60]); }
        // sunk channel with round bottom, the thin cable does not run over edges
        camCable(d=5.5, dy=40);
        // camera and servo, mounted from the top
        translate([shaftX,camY,0]) xrot(-90) cylinder(r=camR,h=60,$fn=80);
        box(servoX-17, servoX+17, earY, 60, -6.6, 6.6);
        box(servoX-12, servoX+12, earY-10, earY+1, -6.4, 6.4);
        for(x=[-14.3,14.3]) hull() for(dx=[-0.4,0.4]) translate([servoX+x+dx,earY-4,0]) xrot(-90) cylinder(d=1.6,h=6,$fn=20); // ear screws, 28 to 29.4mm
        sides() box(xNose+3, xNose+20, earY-4, earY+1, 14, 28);                 // cables pass the shelf
        // holes for short GFK rods to align the two parts of the lid
        intersection(){
            xmove(fl-260) xflip() tubes( angs=[180,148,-148], path=fuse_path );
            box(xCut-12, xCut+12, -100, 100, -100, 100);
        }
        // two 12mm pieces of GFK rod align the nose tip
        sides() translate([xTip-6.5,3,16]) yrot(90) cylinder(d=pinD,h=13,$fn=30);
        // guide rods and locking screw
        sides() translate([xNose-1,0,36]) yrot(90) cylinder(d=pinD+0.3,h=8.5,$fn=30);
        translate([xBulk+9,-60,0]) xrot(-90) cylinder(d=3.4,h=50,$fn=30);
        translate([xBulk+9,-60,0]) xrot(-90) cylinder(d=6.5,h=60-25,$fn=30);
    }
}

// cable channel, open at the top: transmitter - camera
module channel(p,q,d,dy) hull() for(a=[p,q]) translate(a) { sphere(d=d,$fn=30); if(dy>0) xrot(-90) cylinder(d=d,h=dy,$fn=30); }
module camCable(d,dy) channel([tray[1]-1,34.3,0], [shaftX-camR+1,29.3,0], d, dy);

module antenna() translate([xAnt,34,14]) xrot(35) yrot(0) xrot(-90) yrot(-15) children();

module battery() for(i=[0:batteries-1])
    translate([batteries==1 ? 172 : 31+80*i, battY, 0]) cube([batteries==1?80:79.9,45,45],center=true);

module lidParts() {   // components carried by the lid
    box(vtxX-33.5/2, vtxX+33.5/2, vtxFloor+vtxGap+0.1, vtxFloor+vtxGap+10.6, -33.5/2, 33.5/2);
    box(servoX-11.6, servoX+11.6, servoBottom, servoBottom+23, -6.05, 6.05);
    horn();
    box(servoX-16.3, servoX+16.3, earY+0.05, earY+2.5, -6.05, 6.05);
    camera();
}
// servo cross: 3 arms are kept and shortened, it lies in the 16mm recess of the fork (from the top) and is screwed to it.
// Then fork and cross are put on the servo and secured with the regular screw in the center.
module horn() translate([shaftX,hornTop,0]) {
    translate([0,-hornT,0]) for(a=[0,90,-90]) yrot(a) box(0,7.8,0,hornT,-2,2);
    translate([0,-hornT-2.5,0]) xrot(-90) cylinder(d=6,h=hornT+2.5,$fn=40);
}
// fork from ws_servo_cam.scad (its recess starts at 1.5) and a simple camera (19x19x24), looking forward
module camera() translate([shaftX,hornTop-hornT-1.5,0]) xrot(-90) {
    servocam();
    translate([-9.5,-9.5,3.5]) cube([19,19,19]);
    translate([9.4,0,13]) yrot(90) cylinder(d=14,h=5,$fn=40);
}

module fc() translate([fcX,fcY,0]) box(-26,26,0.05,19,-16,16);

// mated XT60 pair with solder joints
module xt60() box((xtX[0]+xtX[1])/2-21,(xtX[0]+xtX[1])/2+21,bedTop-xtD+0.1,bedTop-xtD+8.3,-(xtZ[0]+xtZ[1])/2-8.1,-(xtZ[0]+xtZ[1])/2+8.1);

module front_placed() translate([move,lift,0]) children();

// render() is needed for the preview (F5), otherwise the CSG tree gets too large and nothing is shown
if( part=="front" ) render(convexity=6) frontLid();
if( part=="rear" ) render(convexity=6) rearHood();
if( part=="tub" ) render(convexity=6) tub();
if( part=="tab" ) render(convexity=6) tab();
if( part=="both" ) {
    color("LightGray") render(convexity=6) tub();
    color("Silver") render(convexity=6) tab();
    color("SteelBlue") render(convexity=6) rearHood();
    front_placed() color("Orange") render(convexity=6) frontLid();
    if(show_parts) { color("RoyalBlue") battery(); color("Green") fc(); color("Yellow") xt60(); front_placed() color("DimGray") render(convexity=6) camera(); }
}

// print parts standing on the print bed
module printPart(name) {
    p = [for(q=printParts) if(q[0]==name) q][0];
    lowest = name=="print_hood" ? xSplit-gap : name=="print_tub2" ? xBulk+bulkT : p[2];
    rearDown = name=="print_tab" ? xBulk : name=="print_tip" ? xTip : name=="print_tub1" ? -145 : undef;   // x of the rear end
    translate([0,0, is_undef(rearDown) ? lowest : -rearDown]) yrot( is_undef(rearDown) ? 90 : -90 ) intersection(){
        union(){
            if(name=="print_tip" || name=="print_nose" || name=="print_lid") frontLid();
            if(name=="print_hood") rearHood();
            if(name=="print_tab") tab();
            if(name=="print_tub0") tub([0]);
            if(name=="print_tub1") tub([1]);
            if(name=="print_tub2") tub([2,3]);
        }
        box(p[1],p[2],-100,100,-100,100);
    }
}
if( [for(q=printParts) if(q[0]==part) 1] != [] ) render(convexity=6) printPart(part);
