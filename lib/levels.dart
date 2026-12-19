import 'models.dart';

// Truk memiliki kapasitas 3 sampai 7 hewan.
// Semakin besar kapasitas, semakin panjang truk di antrian.

const List<LevelDef> levels = [
  // LEVEL 1 - Truk Mini 3 & 3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.cow, 3),
      TruckSpec(Animal.pig, 3),
    ],
    pens: [
      [Animal.cow, Animal.pig, Animal.cow],
      [Animal.pig, Animal.cow, Animal.pig],
    ],
  ),

  // LEVEL 2 - Truk 4 & 3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.sheep, 4),
      TruckSpec(Animal.horse, 3),
    ],
    pens: [
      [Animal.horse, Animal.sheep, Animal.horse],
      [Animal.sheep, Animal.sheep, Animal.horse],
      [Animal.sheep],
    ],
  ),

  // LEVEL 3 - Truk 5 & 3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.chicken, 5),
      TruckSpec(Animal.duck, 3),
    ],
    pens: [
      [Animal.duck, Animal.chicken, Animal.duck],
      [Animal.chicken, Animal.chicken, Animal.chicken],
      [Animal.duck, Animal.chicken],
    ],
  ),

  // LEVEL 4 - Truk Jumbo 6 & Mini 3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.cow, 6),
      TruckSpec(Animal.pig, 3),
    ],
    pens: [
      [Animal.pig, Animal.cow, Animal.cow, Animal.pig],
      [Animal.cow, Animal.cow, Animal.cow],
      [Animal.pig, Animal.cow],
    ],
  ),

  // LEVEL 5 - Truk Trailer 7 & Mini 3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.dog, 7),
      TruckSpec(Animal.cat, 3),
    ],
    pens: [
      [Animal.cat, Animal.dog, Animal.dog, Animal.cat],
      [Animal.dog, Animal.dog, Animal.dog],
      [Animal.cat, Animal.dog, Animal.dog],
    ],
  ),

  // LEVEL 6 - 3 Truk 3,3,3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.horse, 3),
      TruckSpec(Animal.sheep, 3),
      TruckSpec(Animal.duck, 3),
    ],
    pens: [
      [Animal.sheep, Animal.horse, Animal.duck],
      [Animal.duck, Animal.horse, Animal.sheep],
      [Animal.duck, Animal.sheep, Animal.horse],
    ],
  ),

  // LEVEL 7 - 3 Truk 4,4,4
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.pig, 4),
      TruckSpec(Animal.cow, 4),
      TruckSpec(Animal.chicken, 4),
    ],
    pens: [
      [Animal.cow, Animal.pig, Animal.chicken, Animal.pig],
      [Animal.chicken, Animal.pig, Animal.cow, Animal.cow],
      [Animal.cow, Animal.chicken, Animal.chicken, Animal.pig],
    ],
  ),

  // LEVEL 8 - Truk 5,4,3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.horse, 5),
      TruckSpec(Animal.cat, 4),
      TruckSpec(Animal.dog, 3),
    ],
    pens: [
      [Animal.dog, Animal.horse, Animal.cat, Animal.horse, Animal.cat],
      [Animal.cat, Animal.horse, Animal.dog, Animal.cat],
      [Animal.horse, Animal.dog, Animal.horse],
    ],
  ),

  // LEVEL 9 - Truk 6,5,3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.duck, 6),
      TruckSpec(Animal.sheep, 5),
      TruckSpec(Animal.cow, 3),
    ],
    pens: [
      [Animal.cow, Animal.duck, Animal.duck, Animal.sheep, Animal.cow],
      [Animal.sheep, Animal.duck, Animal.duck, Animal.cow, Animal.sheep],
      [Animal.sheep, Animal.duck, Animal.duck, Animal.sheep],
    ],
  ),

  // LEVEL 10 - Truk Trailer 7, 4, 3
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.chicken, 7),
      TruckSpec(Animal.horse, 4),
      TruckSpec(Animal.pig, 3),
    ],
    pens: [
      [Animal.pig, Animal.chicken, Animal.chicken, Animal.pig],
      [Animal.horse, Animal.chicken, Animal.chicken, Animal.horse],
      [Animal.chicken, Animal.chicken, Animal.chicken, Animal.horse],
      [Animal.pig, Animal.horse],
    ],
  ),

  // LEVEL 11 - 4 Truk 3,4,5,6
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.cow, 3),
      TruckSpec(Animal.dog, 4),
      TruckSpec(Animal.cat, 5),
      TruckSpec(Animal.duck, 6),
    ],
    pens: [
      [Animal.cat, Animal.cow, Animal.cow, Animal.dog, Animal.duck],
      [Animal.duck, Animal.dog, Animal.cat, Animal.dog],
      [Animal.dog, Animal.cat, Animal.cow, Animal.duck, Animal.duck, Animal.cat],
      [Animal.duck, Animal.cat, Animal.duck],
    ],
  ),

  // LEVEL 12 - 4 Truk 3,4,5,6
  LevelDef(
    waitingSlots: 5,
    trucks: [
      TruckSpec(Animal.sheep, 3),
      TruckSpec(Animal.pig, 4),
      TruckSpec(Animal.horse, 5),
      TruckSpec(Animal.chicken, 6),
    ],
    pens: [
      [Animal.horse, Animal.sheep, Animal.pig, Animal.chicken, Animal.horse],
      [Animal.chicken, Animal.sheep, Animal.pig, Animal.horse, Animal.chicken],
      [Animal.pig, Animal.sheep, Animal.chicken, Animal.horse, Animal.chicken],
      [Animal.chicken, Animal.horse, Animal.pig],
    ],
  ),

  // LEVEL 13 - Truk 3,4,5,6,7 (Total 25 hewan)
  LevelDef(
    waitingSlots: 6,
    trucks: [
      TruckSpec(Animal.duck, 3),
      TruckSpec(Animal.cat, 4),
      TruckSpec(Animal.dog, 5),
      TruckSpec(Animal.cow, 6),
      TruckSpec(Animal.pig, 7),
    ],
    pens: [
      [Animal.dog, Animal.duck, Animal.cow, Animal.pig, Animal.pig],
      [Animal.cat, Animal.duck, Animal.dog, Animal.cow, Animal.pig],
      [Animal.pig, Animal.cat, Animal.cow, Animal.cow, Animal.dog],
      [Animal.cow, Animal.cat, Animal.pig, Animal.dog, Animal.pig],
      [Animal.dog, Animal.duck, Animal.cat, Animal.cow, Animal.pig],
    ],
  ),

  // LEVEL 14 - 5 Truk 4,5,6,7,3
  LevelDef(
    waitingSlots: 6,
    trucks: [
      TruckSpec(Animal.horse, 4),
      TruckSpec(Animal.sheep, 5),
      TruckSpec(Animal.chicken, 6),
      TruckSpec(Animal.pig, 7),
      TruckSpec(Animal.dog, 3),
    ],
    pens: [
      [Animal.dog, Animal.horse, Animal.chicken, Animal.pig, Animal.sheep],
      [Animal.sheep, Animal.horse, Animal.pig, Animal.chicken, Animal.chicken],
      [Animal.chicken, Animal.horse, Animal.sheep, Animal.pig, Animal.dog],
      [Animal.pig, Animal.horse, Animal.chicken, Animal.pig, Animal.sheep],
      [Animal.sheep, Animal.dog, Animal.chicken, Animal.pig, Animal.chicken],
    ],
  ),

  // LEVEL 15 - GRAND FINALE: 6 Truk (3,4,5,6,7,5 = 30 hewan)
  LevelDef(
    waitingSlots: 6,
    trucks: [
      TruckSpec(Animal.duck, 3),
      TruckSpec(Animal.cat, 4),
      TruckSpec(Animal.dog, 5),
      TruckSpec(Animal.cow, 6),
      TruckSpec(Animal.pig, 7),
      TruckSpec(Animal.horse, 5),
    ],
    pens: [
      [Animal.horse, Animal.duck, Animal.cow, Animal.pig, Animal.cat, Animal.dog],
      [Animal.dog, Animal.duck, Animal.cat, Animal.cow, Animal.pig, Animal.horse],
      [Animal.pig, Animal.duck, Animal.dog, Animal.cow, Animal.horse, Animal.cat],
      [Animal.cow, Animal.cat, Animal.pig, Animal.horse, Animal.dog, Animal.cow],
      [Animal.dog, Animal.horse, Animal.chicken_fal
