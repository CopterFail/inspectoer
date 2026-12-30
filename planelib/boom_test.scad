// i27: test piece for the joint between the nacelle (socket) and the removable tail boom (plug)
// Two M3 screws from below pull the plug down onto the 45 degree faces of the socket: this centers it and removes the play.
// x = flight direction, y = up, z = right wing. The boom is pushed in from behind, the socket ends at x=0.

part = "both";          // "socket", "plug", "both"
pull = 0;               // plug pulled out by this length

boomW  = 22;            // width and height of the boom
cham   = 4;             // 45 degree corners
plugL  = 50;
stub   = 70;            // piece of the boom behind the socket
clr    = 0.1;           // play at each side. 0.2 was too loose, one layer of paper (0.1) around the plug was good
seat   = 0.6;           // the lower side of the plug is cut by this, so that only the 45 degree faces touch
wall   = 3;
stop   = 4;             // closed end of the socket, with an opening for cables
rodD   = 2;             // hole for the 1.5mm GFK rods, same as in the fuselage
rodP   = 7.5;           // rod position in y and z
screws = [12,38];       // distance from the rear end of the socket
insertD = 4.7;          // hole for M3 insert, 5.3mm diameter and 4.9mm long

module section(w,c,low=0) polygon([   // drawn in z,y
    [-w/2+c-low,-w/2+low],[w/2-c+low,-w/2+low],[w/2,-w/2+c],[w/2,w/2-c],[w/2-c,w/2],[-w/2+c,w/2],[-w/2,w/2-c],[-w/2,-w/2+c]]);
// extrude along +x from x0
module alongX(x0,l) translate([x0,0,0]) multmatrix([[0,0,1,0],[0,1,0,0],[1,0,0,0],[0,0,0,1]]) linear_extrude(l) children();

module socket() difference(){
    alongX(0,plugL+stop+0.5) section(boomW+2*clr+2*wall, cham+wall*0.6);
    alongX(-1,plugL+1.5) section(boomW+2*clr, cham+clr*0.6);
    alongX(plugL,20) circle(d=12,$fn=40);
    // lead in
    hull(){ alongX(-0.01,0.01) section(boomW+2*clr+1.6, cham+1); alongX(1,0.01) section(boomW+2*clr, cham+clr*0.6); }
    for(x=screws) translate([x,-30,0]) rotate([-90,0,0]) cylinder(d=3.4,h=25,$fn=30);
}

module plug() difference(){
    union(){
        alongX(-stub,stub) section(boomW,cham);
        alongX(-0.01,plugL-1.5) section(boomW,cham,seat);
        hull(){ alongX(plugL-1.52,0.01) section(boomW,cham,seat); alongX(plugL-0.01,0.01) section(boomW-2,cham-0.5,seat); }
    }
    for(y=[-1,1]*rodP, z=[-1,1]*rodP) translate([-stub-1,y,z]) rotate([0,90,0]) cylinder(d=rodD,h=stub+plugL-1,$fn=24);
    for(x=screws) translate([x,-boomW/2-1,0]) rotate([-90,0,0]) cylinder(d=insertD,h=9,$fn=30);
}

if(part=="both"){ color("SteelBlue") socket(); color("Orange") translate([-pull,0,0]) plug(); }
if(part=="socket") translate([0,0,plugL+stop+0.5]) rotate([0,90,0]) socket();  // closed end down
if(part=="plug") translate([0,0,stub]) rotate([0,-90,0]) plug();               // boom end down
