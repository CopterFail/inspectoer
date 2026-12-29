// complete i27. The i26 is shown in complete_plane.scad
include <../planelib/i27_lid.scad>
include <../planelib/i27_nacelle.scad>
use <../planelib/document.scad>     // wing()

part = "none";          // no print parts
props = true;           // show 7 inch propellers and motors

module bothSides() { children(); mirror([0,0,1]) children(); }

// render() is needed for the preview (F5)
color("LightGray") render(convexity=6) tub();
color("SteelBlue") render(convexity=6) rearHood();
color("Orange") render(convexity=6) frontLid();
color("DimGray") render(convexity=6) camera();
bothSides() {
    color("GhostWhite") render(convexity=6) wing();
    color("SteelBlue") render(convexity=6) nacelle();
    color("Orange") render(convexity=6) motorPlate();
    color("Silver") render(convexity=6) tailBoom();
    color("SteelBlue") render(convexity=6) tailMount();
    if(props) atAxis() {
        color("DimGray") translate([xFace,0,0]) rotate([0,90,0]) cylinder(d=28.5,h=20);
        color("Red",0.35) translate([xFace+22,0,0]) rotate([0,90,0]) cylinder(d=177.8,h=2,$fn=80);
    }
}
color("GhostWhite") render(convexity=6) tail();
