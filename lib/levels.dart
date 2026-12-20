import 'models.dart';

GridVehicleDef _car(int r, int c, int len, Direction d, Animal a) =>
    GridVehicleDef(row: r, col: c, length: len, dir: d, animal: a);

GridVehicleDef _truck(
        int r, int c, int len, Direction d, Animal a, int cap) =>
    GridVehicleDef(
      row: r,
      col: c,
      length: len,
      dir: d,
      animal: a,
      isTruck: true,
      capacity: cap,
    );

const _D = Direction.down;
const _R = Direction.right;

final List<LevelDef> levels = [
  LevelDef(
    rows: 7,
    cols: 7,
    waitingSlots: 5,
    initialBays: [
      TruckSpec(Animal.cow, 3),
      TruckSpec(Animal.pig, 3),
    ],
    vehicles: [
      _car(0, 0, 2, _R, Animal.cow),
      _truck(0, 4, 2, _D, Animal.sheep, 3),
      _truck(2, 0, 2, _R, Animal.duck, 3),
      _truck(2, 4, 2, _D, Animal.pig, 3),
      _car(4, 0, 2, _R, Animal.sheep),
      _car(4, 4, 2, _D, Animal.duck),
    ],
    queue: [
      Animal.duck, Animal.cow, Animal.sheep, Animal.pig,
      Animal.duck, Animal.cow, Animal.sheep, Animal.pig,
      Animal.duck, Animal.cow, Animal.sheep, Animal.pig,
    ],
  ),
  LevelDef(
    rows: 7,
    cols: 7,
    waitingSlots: 5,
    initialBays: [
      TruckSpec(Animal.horse, 4),
      TruckSpec(Animal.chicken, 3),
    ],
    vehicles: [
      _car(0, 0, 2, _R, Animal.horse),
      _truck(0, 3, 2, _D, Animal.duck, 4),
      _truck(2, 0, 2, _R, Animal.cat, 3),
      _car(2, 3, 2, _D, Animal.chicken),
      _car(4, 0, 2, _R, Animal.horse),
      _car(4, 3, 2, _D, Animal.duck),
    ],
    queue: [
      Animal.horse, Animal.duck, Animal.chicken, Animal.cat,
      Animal.horse, Animal.duck, Animal.chicken, Animal.cat,
      Animal.horse, Animal.duck, Animal.chicken, Animal.cat,
      Animal.horse, Animal.duck,
    ],
  ),
  LevelDef(
    rows: 7,
    cols: 7,
    waitingSlots: 5,
    initialBays: [
      TruckSpec(Animal.sheep, 3),
      TruckSpec(Animal.pig, 4),
    ],
    vehicles: [
      _car(0, 0, 3, _R, Animal.sheep),
      _truck(0, 4, 2, _D, Animal.cow, 5),
      _truck(2, 0, 2, _R, Animal.dog, 3),
      _car(2, 3, 2, _D, Animal.pig),
      _car(4, 0, 2, _R, Animal.sheep),
      _car(4, 3, 2, _D, Animal.cow),
      _car(5, 5, 2, _D, Animal.pig),
    ],
    queue: [
      Animal.sheep, Animal.cow, Animal.pig, Animal.dog,
      Animal.sheep, Animal.cow, Animal.pig, Animal.cow,
      Animal.sheep, Animal.cow, Animal.pig, Animal.cow,
      Animal.pig, Animal.cow, Animal.cow,
    ],
  ),
  LevelDef(
    rows: 7,
    cols: 7,
    waitingSlots: 5,
    initialBays: [
      TruckSpec(Animal.chicken, 5),
      TruckSpec(Animal.duck, 3),
    ],
    vehicles: [
      _car(0, 0, 2, _R, Animal.chicken),
      _truck(0, 3, 2, _D, Animal.horse, 4),
      _truck(0, 5, 3, _D, Animal.cow, 6),
      _car(2, 0, 2, _D, Animal.duck),
      _car(2, 2, 2, _R, Animal.cow),
      _car(3, 2, 2, _D, Animal.chicken),
      _car(4, 4, 2, _R, Animal.horse),
      _car(5, 0, 2, _R, Animal.duck),
      _car(6, 3, 2, _R, Animal.chicken),
    ],
    queue: [
      Animal.chicken, Animal.horse, Animal.duck, Animal.cow,
      Animal.chicken, Animal.horse, Animal.duck, Animal.cow,
      Animal.chicken, Animal.horse, Animal.duck, Animal.cow,
      Animal.chicken, Animal.horse, Animal.duck, Animal.cow,
      Animal.chicken, Animal.cow,
    ],
  ),
  LevelDef(
    rows: 7,
    cols: 7,
    waitingSlots: 5,
    initialBays: [
      TruckSpec(Animal.cat, 5),
      TruckSpec(Animal.dog, 4),
    ],
    vehicles: [
      _car(0, 0, 2, _R, Animal.cat),
      _truck(0, 3, 2, _D, Animal.pig, 6),
      _truck(2, 0, 2, _R, Animal.sheep, 3),
      _car(2, 3, 2, _D, Animal.dog),
      _car(4, 0, 2, _R, Animal.cat),
      _car(4, 3, 2, _D, Animal.pig),
      _car(5, 5, 2, _D, Animal.sheep),
    ],
    queue: [
      Animal.cat, Animal.pig, Animal.dog, Animal.sheep,
      Animal.cat, Animal.pig, Animal.dog, Animal.sheep,
      Animal.cat, Animal.pig, Animal.dog, Animal.sheep,
      Animal.cat, Animal.pig, Animal.dog, Animal.pig,
      Animal.cat, Animal.pig,
    ],
  ),
  LevelDef(
    rows: 7,
    cols: 7,
    waitingSlots: 5,
    initialBays: [
      TruckSpec(Animal.cow, 4),
      TruckSpec(Animal.horse, 3),
    ],
    vehicles: [
      _car(0, 0, 2, _R, Animal.cow),
      _truck(0, 3, 2, _D, Animal.chicken, 5),
      _truck(2, 0, 2, _R, Animal.duck, 3),
      _car(2, 3, 2, _D, Animal.horse),
      _car(4, 0, 2, _R, Animal.cow),
      _car(4, 3, 2, _D, Animal.chicken),
    ],
    queue: [
      Animal.cow, Animal.chicken, Animal.horse, Animal.duck,
      Animal.cow, Animal.chicken, Animal.horse, Animal.duck,
      Animal.cow, Animal.chicken, Animal.horse, Animal.duck,
      Animal.cow, Animal.chicken, Animal.chicken,
    ],
  ),
  LevelDef(
    rows: 7,
    cols: 7,
    waitingSlots: 5,
    initialBays: [
      TruckSpec(Animal.pig, 5),
      TruckSpec(Animal.sheep, 4),
    ],
    vehicles: [
      _car(0, 0, 2, _R, Animal.pig),
      _truck(0, 3, 2, _D, Animal.dog, 6),
      _truck(2, 0, 2, _R, Animal.cat, 3),
      _car(2, 3, 2, _D, Animal.sheep),
      _car(4, 0, 2, _R, Animal.pig),
      _car(4, 3, 2, _D, Animal.dog),
      _car(5, 5, 2, _D, Animal.cat),
    ],
    queue: [
      Animal.pig, Animal.dog, Animal.sheep, Animal.cat,
      Animal.pig, Animal.dog, Animal.sheep, Animal.cat,
      Animal.pig, Animal.dog, Animal.sheep, Animal.cat,
      Animal.pig, Animal.dog, Animal.sheep, Animal.dog,
      Animal.pig, Animal.dog,
    ],
  ),
  LevelDef(
    rows: 7,
    cols: 7,
    waitingSlots: 5,
    initialBays: [
      TruckSpec(Animal.duck, 4),
      TruckSpec(Animal.chicken, 4),
    ],
    vehicles: [
      _car(0, 0, 2, _R, Animal.duck),
      _truck(0, 3, 2, _D, Animal.cow, 7),
      _truck(2, 0, 2, _R, Animal.horse, 3),
      _car(2, 3, 2, _D, Animal.chicken),
      _car(4, 0, 2, _R, Animal.duck),
      _car(4, 3, 2, _D, Animal.cow),
      _car(5, 5, 2, _D, Animal.horse),
    ],
    queue: [
      Animal.duck, Animal.cow, Animal.chicken, Animal.horse,
      Animal.duck, Animal.cow, Animal.chicken, Animal.horse,
      Animal.duck, Animal.cow, Animal.chicken, Animal.horse,
      Animal.duck, Animal.cow, Animal.chicken, Animal.cow,
      Animal.cow, Animal.cow,
    ],
  ),
];
