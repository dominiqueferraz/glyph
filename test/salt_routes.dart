import 'package:glyph/shaft.dart';

// Two distinct star routes and a failed comparison per room.
const routes = {
  Level.saltLine: ('Kl M', 'Kl M Cx', 'Kr M'),
  Level.shallows: ('Kr M', 'Kr M 2', 'Kd M'),
  Level.splitPan: ('Kz Ml', 'Kz Mr', 'Kc Ml'),
  Level.firstWash: ('Cr D Kl M', 'Cl D Kr M', 'Cr D Kr M'),
  Level.saltWheel: ('Kx M PHx Kx', 'Kx M PHq', 'Kx M'),
  Level.whiteMortar: ('Cl Cr D Cl', 'Cl Cr D Kr', 'Cl Cl D'),
  Level.brineLock: ('Kl M', 'THM Kx M', 'Kl Md'),
  Level.saltMarsh: ('Kl Cr D M', 'Kl Cr D M Cz D', 'Cr D Kx M'),
  Level.doubleWash: ('Cl Cl D Kr M', 'Cl Cr D Kr M', 'Cr D Kl M'),
  Level.motherLiquor: ('Cr Cr D Kr M', 'Cr D Kl M', 'Cr D Kx M'),
};
const lower = 'Cr D Kz Kc Md';
