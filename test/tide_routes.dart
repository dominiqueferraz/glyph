import 'package:glyph/shaft.dart';

// Two escapes and a nearby miss. Undertow also has a third, upper exit.
const routes = {
  Level.buoyancy: ('Kc Kl M', 'Kl M', '2 Kc Kl M'),
  Level.ballast: ('Kd M PHx LHe', 'Kd M LHe', 'Kd M PHx LHr'),
  Level.competingSupply: ('Kr Cl D M', 'Kr Cr D M', 'Kx Cl D M'),
  Level.crossCurrent: ('Ku M', 'Kx Mr', 'Kd M'),
  Level.hotSpring: ('Kr Ml', 'THM Ml', 'THM'),
  Level.slipstream: ('Kl M Cx', 'Kl M LHe', 'Kl M'),
  Level.twinBells: ('Kl Mr', 'Kr M', 'Kl M'),
  Level.theKeel: ('Kd THF THF B Mu', 'Ku Mr', 'Kd THF B Mu'),
  Level.theLoom: ('Kr Cl D M Cc D', 'Kr Cl D M Cq D', 'Kr Cl D M'),
  Level.undertow: ('Ku Md', 'Kx Mr', 'Kl Mr'),
};
const upper = 'Kx M M';
