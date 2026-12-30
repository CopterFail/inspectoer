// complete i27. The i26 is shown in complete_plane.scad
include <../planelib/i27_lid.scad>
include <../planelib/i27_nacelle.scad>

part = "none";          // no print parts
wingTipUp = true;       // true: 45 degree wing tips (wing_3_up_*), false: standard wing tips (wing_3_*)
props = true;           // show 7 inch propellers and motors

// wing and aileron with the same cuts and gaps as the print parts
module outerWing() wingSegment( [s(zBoom),s(zBow)], [o(zBoom),o(zBow)] );
module wingFixed() {
    wingSegment( [s(zBase),s(zBoom)], [o(zBase),o(zBoom)] );
    RuderWingCut( zList=zQList, ptRuder=ptQRuder, hRuder=hQRuder, dSpace=0.4, positiv=true ) outerWing();
    wingConnect();
    if(wingTipUp) wingBowUp(); else wingBow( draw=true );
}
module aileron() {
    RuderCut( zList=zQList, ptRuder=ptQRuder, hRuder=hQRuder, dSpace=0.4, positiv=true ) outerWing();
    RuderHorn( dbase=hQRuder*s(zQList[1]), rot=[0,9.58,0], h=2,
        pos=o(zQList[1]) + [-ptQRuder.x*s(zQList[1]), ptQRuder.y*s(zQList[1]), -2-0.4] );
}

module bothSides() { children(); mirror([0,0,1]) children(); }

// render() is needed for the preview (F5)
color("LightGray") render(convexity=6) tub();
color("SteelBlue") render(convexity=6) rearHood();
color("Orange") render(convexity=6) frontLid();
color("DimGray") render(convexity=6) camera();
bothSides() {
    color("GhostWhite") render(convexity=6) wingFixed();
    color("Orange") render(convexity=6) aileron();
    color("SteelBlue") render(convexity=6) nacelle();
    color("Orange") render(convexity=6) motorPlate();
    color("Silver") render(convexity=6) tailBoom();
    color("SteelBlue") render(convexity=6) tailMount();
    if(props) atAxis() {
        color("DimGray") translate([xFace,0,0]) rotate([0,90,0]) cylinder(d=motorD,h=propX);
        color("Red",0.35) translate([xFace+propX,0,0]) rotate([0,90,0]) cylinder(d=177.8,h=2,$fn=80);
    }
}
color("GhostWhite") render(convexity=6) tail();
