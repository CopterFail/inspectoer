// i27: nacelle between inner and outer wing, threaded on both spars, not glued.
// It carries the motor plate (4 M3 screws from the front) and the socket for the removable tail boom (see boom_test.scad).
// ESC with XT30 goes in from the front with the motor plate removed, then through the open inner side into the wing tunnel.
// x = flight direction, y = up, z = right wing (right nacelle; mirror z for the left one).

include <inspectoer.scad>
use <boom_test.scad>            // section(), alongX()

part = "both";          // "nacelle", "plate", "both", for printing: also "boom0" (front), "boom1" (rear)

nW     = nacelleW;      // width, both wing parts end flat at zBoom +-nW/2
axisY  = 12;            // motor and boom axis, same as i26
xFace  = 8;             // motor mounting face, same as i26
plateT = 4;
frontH = 44;            // height of the front section
nWall  = 2.5;
// tail boom joint, values proven with boom_test.scad
jW = 22; jCham = 4; jL = 50; jClr = 0.2; jStop = 4; jScrews = [12,38];
xSock  = -178;          // rear end of the socket
xCav   = -33;           // rear end of the cavity, main spar is behind it
plateScrew = [18,9];    // y and z distance of the plate screws from the axis

// tail boom: plug, four 1.5mm GFK rods in the corners, a short piece of 8mm tube at the rear end for the unchanged i26 tail
rodD   = 2;  rodP = 7.5;
cabD   = 8.5; cabY = 3.5;       // channel for the servo cable with its plug
xEnd   = -418;                  // rear end, the horizontal tail starts at -420
xMid   = -273;                  // joint of the two printed parts, glued on the rods
tubeL  = 50;                    // the 8mm tube is glued into the boom by this length ...
xTubeEnd = -490;                // ... and ends here, same as on the i26
xCable = -352;                  // the cable leaves the boom at the top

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
    translate([xCav,axisY-14,zBoom-nW/2-1]) cube([xFace-plateT-xCav+1,28,nW-nWall+1]);
    // motor cables between the lower plate screws
    translate([-12,axisY-19,zBoom-5.5]) cube([30,10,11]);
    // screws of the motor plate, M3 inserts
    for(y=[-1,1]*plateScrew[0], z=[-1,1]*plateScrew[1]) atAxis() translate([xFace-plateT-9,y,z]) rotate([0,90,0]) cylinder(d=4,h=20,$fn=30);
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

module motorPlate() difference(){
    frontSection(plateT,xFace-plateT);
    atAxis(){
        translate([xFace-plateT,0,0]) rotate([0,90,0]) translate([0,0,6]) ScrewMotorPlate(screwlen=20);
        for(y=[-1,1]*plateScrew[0], z=[-1,1]*plateScrew[1]) translate([-10,y,z]) rotate([0,90,0]) cylinder(d=3.4,h=40,$fn=30);
        translate([-10,-30,-5.5]) cube([40,15,11]);     // motor cables
    }
}

module tailBoom() atAxis() difference(){
    union(){
        alongX(xEnd,xSock-xEnd) section(jW,jCham);
        alongX(xSock-0.01,jL-1.5) section(jW,jCham,0.6);
        hull(){ alongX(xSock+jL-1.52,0.01) section(jW,jCham,0.6); alongX(xSock+jL-0.01,0.01) section(jW-2,jCham-0.5,0.6); }
    }
    for(y=[-1,1]*rodP, z=[-1,1]*rodP) translate([xEnd-1,y,z]) rotate([0,90,0]) cylinder(d=rodD,h=xSock+jL-xEnd,$fn=24);
    for(x=jScrews) translate([xSock+x,-jW/2-1,0]) rotate([-90,0,0]) cylinder(d=4,h=9,$fn=30);     // M3 inserts
    // servo cable, 45 degree exit
    translate([xCable,cabY,0]) rotate([0,90,0]) cylinder(d=cabD,h=200+jL,$fn=40);
    hull() for(a=[0,30]) translate([xCable+cabD/2-a+4,cabY+a,0]) sphere(d=cabD,$fn=40);
    translate([xEnd-1,0,0]) rotate([0,90,0]) cylinder(d=8.2,h=tubeL+1,$fn=50);
}
module boomTube() atAxis() translate([xTubeEnd,0,0]) rotate([0,90,0]) cylinder(d=8,h=xEnd+tubeL-xTubeEnd,$fn=50);

module boomPart(n) intersection(){ tailBoom(); translate([n==0?xMid:-600,-100,0]) cube([n==0?300:600+xMid,300,400]); }

module show_nacelle(){
    if(part=="both"){ color("SteelBlue") render() nacelle(); color("Orange") render() motorPlate(); color("Silver") render() tailBoom(); color("DimGray") boomTube(); }
    if(part=="nacelle") translate([0,0,zBoom+nW/2]) rotate([180,0,0]) nacelle();    // outer side down
    if(part=="boom0") translate([0,0,-xMid]) rotate([0,-90,0]) translate([0,-axisY,-zBoom]) boomPart(0);   // joint down, plug up
    if(part=="boom1") translate([0,0,xMid]) rotate([0,90,0]) translate([0,-axisY,-zBoom]) boomPart(1);    // joint down
    if(part=="plate") translate([0,0,-xFace+plateT]) rotate([0,-90,0]) translate([0,-axisY,-zBoom]) motorPlate();
}
show_nacelle();
