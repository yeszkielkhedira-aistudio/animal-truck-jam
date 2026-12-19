import 'models.dart';

TruckDef _t(int r, int c, int l, Direction d, Animal a) =>
    TruckDef(r, c, l, d, a);

const _R = Direction.right;
const _D = Direction.down;
const _L = Direction.left;
const _U = Direction.up;

final List<LevelDef> levels = [
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(2, 0, 2, _R, Animal.pig),
    _t(4, 0, 2, _R, Animal.sheep),
  ]),
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(3, 0, 2, _R, Animal.sheep),
    _t(4, 0, 2, _R, Animal.horse),
  ]),
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 3, 2, _D, Animal.sheep),
    _t(4, 0, 2, _R, Animal.horse),
  ]),
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 0, 2, _R, Animal.sheep),
    _t(2, 3, 2, _D, Animal.horse),
  ]),
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 3, 2, _D, Animal.sheep),
    _t(4, 3, 2, _D, Animal.horse),
    _t(4, 0, 2, _R, Animal.duck),
  ]),
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(1, 0, 2, _R, Animal.sheep),
    _t(3, 3, 2, _D, Animal.horse),
    _t(4, 0, 2, _R, Animal.duck),
  ]),
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 0, 2, _R, Animal.sheep),
    _t(2, 3, 2, _D, Animal.horse),
    _t(4, 0, 2, _R, Animal.duck),
  ]),
  LevelDef(rows: 6, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 3, 2, _D, Animal.sheep),
    _t(4, 3, 2, _D, Animal.horse),
    _t(2, 0, 2, _R, Animal.duck),
    _t(4, 0, 2, _R, Animal.cat),
  ]),
  LevelDef(rows: 6, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 0, 2, _R, Animal.sheep),
    _t(2, 3, 2, _D, Animal.horse),
    _t(4, 0, 2, _R, Animal.duck),
    _t(4, 3, 2, _D, Animal.cat),
  ]),
  LevelDef(rows: 6, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 0, 2, _R, Animal.sheep),
    _t(2, 3, 2, _D, Animal.horse),
    _t(4, 0, 2, _R, Animal.duck),
    _t(4, 3, 2, _R, Animal.cat),
  ]),
  LevelDef(rows: 6, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 3, _D, Animal.pig),
    _t(3, 3, 2, _D, Animal.sheep),
    _t(3, 0, 2, _R, Animal.horse),
    _t(5, 0, 2, _R, Animal.duck),
  ]),
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(2, 0, 2, _R, Animal.pig),
    _t(4, 0, 2, _R, Animal.sheep),
    _t(1, 3, 2, _D, Animal.horse),
    _t(3, 3, 2, _D, Animal.duck),
  ]),
  LevelDef(rows: 5, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(1, 0, 2, _R, Animal.sheep),
    _t(2, 0, 2, _R, Animal.horse),
    _t(3, 0, 2, _R, Animal.duck),
    _t(4, 0, 2, _R, Animal.cat),
  ]),
  LevelDef(rows: 6, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 3, 2, _D, Animal.sheep),
    _t(4, 3, 2, _D, Animal.horse),
    _t(1, 0, 2, _R, Animal.duck),
    _t(3, 0, 2, _R, Animal.cat),
    _t(5, 0, 2, _R, Animal.dog),
  ]),
  LevelDef(rows: 6, cols: 5, trucks: [
    _t(0, 0, 2, _R, Animal.cow),
    _t(0, 3, 2, _D, Animal.pig),
    _t(2, 3, 2, _D, Animal.sheep),
    _t(4, 3, 2, _D, Animal.horse),
    _t(1, 0, 2, _R, Animal.duck),
    _t(3, 0, 2, _R, Animal.cat),
    _t(5, 0, 2, _R, Animal.dog),
  ]),
];
