
// alternative to wing_3_left: 45 degree wing tip
include <../planelib/inspectoer.scad>

mirror([0,0,1])
union(){
    RuderWingCut( zList=zQList, ptRuder=ptQRuder, hRuder=hQRuder, dSpace=0.4, positiv=true ){
        intersection(){
            wingSegment( [s(zRuder1+zRuderDist),s(zBow)], [o(zRuder1+zRuderDist),o(zBow)] );
            RuderCutBox( p1 = QRPoints(zRuder2, ptQRuder)[0], p2 = QRPoints(zBow+100, ptQRuder)[0] ); // cut lower side only
            }
        }
    wingBowUp();    // outside of the cut box, the tip is higher than the box
}
