// fork for a 19mm camera (Walksnail), mounted on the round servo horn, tilt adjustable

$fn=50;
camsize=19;

servocam();

module servocam()
{
    translate([0,0,-0.5])
    intersection()
    {
        difference()
        {
            union(){
                resize([20,35,3])
                    cylinder( d=14, h=3 );
            }
            union(){
                translate([0,0,+3-1]) cylinder( d=16, h=2 );
                translate([0,0,-3]) cylinder( d=6.5, h=20 );
                translate([0,+5,-3]) cylinder( d=1.5, h=20 );
                translate([0,-5,-3]) cylinder( d=1.5, h=20 );
                translate([+5,0,-3]) cylinder( d=1.5, h=20 );
                translate([-10,0,-3]) cylinder( d=6, h=20 );
                
            }
        }
        translate([0,0,14])cube([30,26.2,30], center=true);    
    }
        
    translate([-36,0,10])
    {
        CamMountR(d=camsize/2);
        mirror([0,1,0]) CamMountR(d=camsize/2);
    }
}

module CamMountR(d=10) // vgl cad/dji/vista.scad
{
    difference()
    {
    translate([36,-d-3/2-0.1,3])
        cube([13,3,22],center=true);

    translate([36,-d+2,3])
        rotate([90,0,0])
            cylinder(d=2.5,h=10);
    translate([36,-d-2,3])
        rotate([90,0,0])
            rotate([0,0,-55/2+90])
                rotate_extrude(angle=55){
                    translate([6,0,0])
                    square([2.5,4], center=true);
                    }
                }
}
