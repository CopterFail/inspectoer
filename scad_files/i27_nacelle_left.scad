include <../planelib/i27_nacelle.scad>

part = "none";
mirror([0,1,0]) translate([0,0,zBoom+nW/2]) rotate([180,0,0]) nacelle();
