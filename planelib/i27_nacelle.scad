// i27: nacelle between inner and outer wing, threaded on both spars, not glued.
// It carries the motor plate (4 M3 screws from the front) and the socket for the removable tail boom (see boom_test.scad).
// ESC with XT30 goes in from the front with the motor plate removed, then through the open inner side into the wing tunnel.
// x = flight direction, y = up, z = right wing (right nacelle; mirror z for the left one).

include <inspectoer.scad>
use <boom_test.scad>            // section(), alongX()

part = "both";          // "nacelle", "plate", "both", for printing: also "boom", "tail" (left, with cable channel), "tail_right"

nW     = nacelleW;      // width, both wing parts end flat at zBoom +-nW/2
axisY  = 12;            // motor and boom axis, same as i26
xFace  = 8;             // motor mounting face, same as i26
plateT = 4;
motorD = 34.8;          // largest diameter of a 2807 motor (Anoel X2807 1500kv, 58g), holes on a 19mm circle
propX  = 18.5;          // motor plate to propeller, measured
frontH = 48;            // height of the front section, the plate screws must stay clear of the turning motor
nWall  = 2.5;
// tail boom joint, values proven with boom_test.scad
jW = 22; jCham = 4; jL = 50; jClr = 0.1; jStop = 4; jScrews = [12,38];
xSock  = -178;          // rear end of the socket
xCav   = -33;           // rear end of the cavity, main spar is behind it
plateScrew = [20,9];    // y and z distance of the plate screws from the axis

// tail boom: plug and four 1.5mm GFK rods in the corners. They are 250mm long, half of a 500mm rod.
// The rear part (tailMount) is glued on the rods. It replaces the 8mm tube and its flange (tubeFlansh2) of the i26,
// the horizontal tail is unchanged, the vertical tail got holes for two M2 screws (tailScrews).
rodD   = 2;  rodP = 7.5;
rodL   = 250;
cabD   = 8.5; cabY = 3.5;       // channel for the servo cable with its plug
xMid   = -318;                  // joint between boom and tail mount
xTail  = -530;                  // rear end of the tail mount
hrX    = -420; hrY = tailz0+10; // nose of the horizontal tail, see HRuder1()
hrClr  = 0.2;
xHrCab = -485;                  // opening for the servo cable in the lower side of the horizontal tail (left side only)

module atAxis() translate([0,axisY,zBoom]) children();
module frontSection(l,x0) atAxis() alongX(x0,l) polygon([for(a=[[-1,-1],[1,-1],[1,1],[-1,1]]) each
    a[0]*a[1]>0 ? [[a[0]*nW/2,a[1]*(frontH/2-3)],[a[0]*(nW/2-3),a[1]*frontH/2]]
                : [[a[0]*(nW/2-3),a[1]*frontH/2],[a[0]*nW/2,a[1]*(frontH/2-3)]]]);

module nacelleSolid() {
    intersection(){             // wing profile
        wingSolid(r=0);
        translate([-400,-100,zBoom-nW/2]) cube([800,200,nW]);
    }
    hull(){
        frontSection(37,xFace-plateT-37);
        atAxis() alongX(xSock,jL+jStop) section(nW,5.8);
    }
}

module nacelle() difference(){
    nacelleSolid();
    // nothing in front of the plate seat
    translate([xFace-plateT,-100,0]) cube([100,200,400]);
    // cavity, open to the inner wing
    // rear end like a roof with 45 degree slopes: it is the ceiling when printed standing. Main spar keeps 2.5mm wall
    translate([0,axisY,zBoom-nW/2-1]) linear_extrude(nW-nWall+1)
        polygon([[xFace-plateT+1,-14],[xCav+8,-14],[xCav-3.5,-2.5],[xCav-3.5,2.5],[xCav+8,14],[xFace-plateT+1,14]]);
    // motor cables between the lower plate screws
    // 45 degree slope at the rear end, printed standing it needs no support
    translate([0,axisY,zBoom-5.5]) linear_extrude(11) polygon([[20,-21],[-5,-21],[-12,-14],[-12,-9],[20,-9]]);
    // screws of the motor plate, M3 inserts
    for(y=[-1,1]*plateScrew[0], z=[-1,1]*plateScrew[1]) atAxis() translate([xFace-plateT-9,y,z]) rotate([0,90,0]) cylinder(d=insertM3,h=20,$fn=30);
    // tail boom socket
    atAxis(){
        alongX(xSock-100,jL+101.5) section(jW+2*jClr,jCham+jClr*0.6);
        hull(){ alongX(xSock-0.01,0.01) section(jW+2*jClr+1.6,jCham+1); alongX(xSock+1,0.01) section(jW+2*jClr,jCham+jClr*0.6); }
        for(x=jScrews) translate([xSock+x,0,0]) rotate([90,0,0]){
            cylinder(d=3.4,h=40,$fn=30);
            translate([0,0,jW/2+jClr+3]) cylinder(d=6.5,h=30,$fn=30);
        }
    }
    // servo cable from the boom to the cavity, above both spars
    translate([xSock+jL,axisY+cabY,zBoom]) rotate([0,90,0]) cylinder(d=cabD,h=xCav-xSock-jL+1,$fn=30);
    // spars, rods and wing tunnels
    xTube(diameter=dBar1, tubeoffset=tubeOffset1);
    xTube(diameter=dBar2, tubeoffset=tubeOffset2);
    wingPolyLine(d=dPoly, pt=ptWingNose, off=[+2,+0.5]);
    wingPolyLine(d=dPoly, pt=ptQRuder, off=[0,0]);
    wingElectric();
}

// standing on the motor side: lying on the outer side the long part warped too much (ABS)
module printNacelle() translate([-zBoom,-axisY,xFace-plateT]) rotate([0,90,0]) nacelle();

module motorPlate() difference(){
    frontSection(plateT,xFace-plateT);
    atAxis(){
        translate([xFace-plateT,0,0]) rotate([0,90,0]) translate([0,0,6]) ScrewMotorPlate(screwlen=20);
        for(y=[-1,1]*plateScrew[0], z=[-1,1]*plateScrew[1]) translate([-10,y,z]) rotate([0,90,0]) cylinder(d=4,h=40,$fn=30);   // M3 with play, the inserts are placed by hand
        translate([-10,-30,-5.5]) cube([40,15,11]);     // motor cables
    }
}

module boomRods(d=rodD, extra=1) for(y=[-1,1]*rodP, z=[-1,1]*rodP)
    translate([xSock+jL-1-rodL-extra,y,z]) rotate([0,90,0]) cylinder(d=d,h=rodL+extra,$fn=24);

module tailBoom() atAxis() difference(){
    union(){
        alongX(xMid,xSock-xMid) section(jW,jCham);
        alongX(xSock-0.01,jL-1.5) section(jW,jCham,0.6);
        hull(){ alongX(xSock+jL-1.52,0.01) section(jW,jCham,0.6); alongX(xSock+jL-0.01,0.01) section(jW-2,jCham-0.5,0.6); }
    }
    boomRods();
    for(x=jScrews) translate([xSock+x,-jW/2-1,0]) rotate([-90,0,0]) cylinder(d=insertM3,h=9,$fn=30);     // M3 inserts
    translate([xMid-1,cabY,0]) rotate([0,90,0]) cylinder(d=cabD,h=300,$fn=40);
}

// runs below the horizontal tail. The tongue goes through its slot into the vertical tail, same size as tubeFlansh2()
module tailMount(cable=true) difference(){
    union(){
        difference(){
            atAxis() hull(){
                alongX(-496,496+xMid) section(jW,jCham);
                translate([0,5,0]) alongX(xTail,0.01) section(8,2);
            }
            translate([hrX,hrY,0]) heigtSolid(r=hrClr);
            translate([hrX-300,hrY,zBoom-50]) cube([301,50,100]);
        }
        // fills the cutouts for the old flange in the horizontal tail
        atAxis() translate([-500,0,0]) rotate([0,90,0]) cylinder(d=11,h=60,$fn=50);
        atAxis() intersection(){
            hull() for(x=[-450,-460]) translate([x,-5,-4]) cylinder(d=20,h=7);
            translate([-500,-5,-10]) cube([100,20,20]);
        }
        atAxis() hull(){
            translate([-460,40,0]) cube([40,1,3],center=true);
            translate([-460,0,0]) cube([40,1,9],center=true);
        }
    }
    tailScrews();
    atAxis() {
        boomRods();
        // servo cable: goes down below the horizontal tail and leaves the mount at the inner side
        if(cable) {
            p = [[xMid+1,cabY,0],[-383,cabY,0],[-428,-5,0],[-462,-5,-2],[xHrCab+2,-3.5,-9]];
            for(i=[0:len(p)-2]) hull() for(q=[p[i],p[i+1]]) translate(q) sphere(d=cabD,$fn=40);
            translate([xHrCab-6,-5,-20]) cube([12,30,13]);
        }
    }
}

module show_nacelle(){
    if(part=="both"){ color("SteelBlue") render() nacelle(); color("Orange") render() motorPlate(); color("Silver") render() tailBoom(); color("Orange") render() tailMount(); }
if(part=="nacelle") printNacelle();   // right nacelle, mirror y for the left one
    if(part=="boom") translate([0,0,-xMid]) rotate([0,-90,0]) translate([0,-axisY,-zBoom]) tailBoom();   // joint down, plug up
    // lying on the outer side
    if(part=="tail") mirror([0,1,0]) translate([-xMid,-axisY,zBoom+jW/2]) rotate([180,0,0]) tailMount();
    if(part=="tail_right") translate([-xMid,axisY,zBoom+jW/2]) rotate([180,0,0]) tailMount(cable=false);
    if(part=="plate") translate([0,0,-xFace+plateT]) rotate([0,-90,0]) translate([0,-axisY,-zBoom]) motorPlate();
}
show_nacelle();
