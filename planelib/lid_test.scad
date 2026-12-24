// i27: test piece for the push-on lid (nose + lid are one part, fuselage tub is the other)
// The lid is placed "slide" mm too far forward, dropped in, then pushed back until it hits the stop.
// Print both parts standing as exported (z = flight direction, the rear side is down), no support needed.

include <BOSL2/std.scad>

part  = "both";     // "tub", "lid", "both" (assembled), "clash" (overlap of both, for checks)
move  = 0;          // lid position: 0 = locked, slide = drop in position
lift  = 0;          // lid lifted by this height
clr   = 0.3;        // clearance between hook and lip, change this if the fit is too tight or loose

$fn = 50;

secW  = 110;        // fuselage section, same as fuselage2.scad at x=20..45
secH  = 80;
wall  = 5;
ySplit = 10;        // height of the parting line
yFloor = -12;       // the tub is cut here to save material
len   = 95;         // length of the test piece

lipX  = 46.5;       // inner edge of the lip
lipT  = 3;          // lip thickness
hookT = 3.5;        // hook thickness
hookL = 20;         // hook and lip length
pitch = 45;         // distance between two hooks
slide = pitch/2;    // push distance
z0    = 5;          // first hook
tongue = 2.7;       // thickness of the lid part inside the tub
stopL = 4;           // length of the closed ring at the rear end, it stops the lid
stopGap = 0.2;

xi    = secW/2 - wall;              // inner side of the wall
hookTop = ySplit - lipT - clr;
zList = [z0, z0+pitch];

module section(r=0) offset(delta=r) polygon( scale([secW,secH], p=squircle(1,squareness=0.5,$fn=100)) );
module ring() difference(){ section(); section(-wall); }
module both_sides() { children(); mirror([1,0,0]) children(); }

// block growing from x0 to x1, with 45 degree ends (printable, and a lead-in when pushing)
module nub( x0, x1, y0, y1, l, lead=0 )
{
    d = abs(x1-x0);
    hull(){
        translate([min(x0,x1), y0, d]) cube([d, y1-y0, l-2*d]);
        translate([x0-0.05, y0, 0]) cube([0.1, y1-y0-lead, l]);
    }
}

module tub()
{
    linear_extrude(len) intersection(){
        union(){
            ring();
            intersection(){ section(); translate([-secW/2,yFloor]) square([secW,3]); }
        }
        translate([-secW/2,yFloor]) square([secW, ySplit-yFloor]);
    }
    both_sides()
        for(z=zList) translate([0,0,z]) nub( xi+0.5, lipX, ySplit-lipT, ySplit, hookL );
    // closed ring at the rear end: the whole lid edge pushes against it
    translate([0,0,-stopL]) {
        linear_extrude(stopL-stopGap) intersection(){ ring(); translate([-secW/2,yFloor]) square([secW,secH]); }
        linear_extrude(stopL+0.1) intersection(){ ring(); translate([-secW/2,yFloor]) square([secW,ySplit-yFloor]); }
        linear_extrude(stopL+0.1) intersection(){ section(); translate([-secW/2,yFloor]) square([secW,3]); }
    }
}

module lid()
{
    xt = lipX - clr;                // outer side of the tongue
    linear_extrude(len) {
        intersection(){ ring(); translate([-secW/2,ySplit]) square([secW,secH]); }
        both_sides() {
            intersection(){
                section();
                polygon([[xt-tongue,ySplit],[xi+1,ySplit],[xi+1,ySplit+10],[xi-1,ySplit+10],[xt-tongue,ySplit+4]]);
            }
            translate([xt-tongue, hookTop-hookT]) square([tongue, ySplit-hookTop+hookT+0.1]);
        }
    }
    both_sides() for(z=zList) translate([0,0,z])
        nub( xt-0.1, xi-clr, hookTop-hookT, hookTop, hookL, lead=0.8 );
}

module lid_placed() translate([0,lift,move]) lid();

if( part=="tub" ) tub();
if( part=="lid" ) lid();
if( part=="both" ) { color("DimGray") tub(); color("Orange") lid_placed(); }
if( part=="clash" ) intersection(){ tub(); lid_placed(); }
