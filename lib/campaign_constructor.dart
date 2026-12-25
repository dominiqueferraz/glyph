part of 'shaft.dart';

/// Bind map destinations to outward grid cells. Route search stays in the engine.
final class CampaignRoom extends _Proposal {
  CampaignRoom(
    this.address,
    String title,
    Level profile,
    Grid rows, {
    super.startCharge,
    this.seedBed,
    List<CubePassage> passages = const [],
  }) : passages = List.unmodifiable(passages),
       super(profile, rows, title: title) {
    seedBed?.validate(grid);
    final ports = gridOutlets(grid);
    for (final link in passages) {
      final (x, y) = link.cell;
      final port = ports.where((p) => p.x == x && p.y == y).firstOrNull;
      if (port == null ||
          _links.containsKey(port) ||
          _ports.containsKey(link.side) ||
          (x + port.dx >= 0 &&
              x + port.dx < grid.first.length &&
              y + port.dy >= 0 &&
              y + port.dy < grid.length)) {
        throw ArgumentError(
          'Expected one outward opening at ($x, $y) for ${link.side}',
        );
      }
      _links[port] = link;
      _ports[link.side] = port;
    }
    if (ports.length != passages.length) {
      throw ArgumentError('Every opening needs a destination');
    }
    final shutters = passages.where((link) => link.gate == CubeGate.shoot);
    final bed = seedBed;
    if (bed != null || shutters.isNotEmpty) {
      if (bed == null ||
          bed.row < 2 ||
          bed.soil != grid.first.length - 1 ||
          shutters.length != 2 ||
          shutters.any((link) => port(link.side).dy != -1) ||
          !shutters.any((link) => link.cell == (bed.soil, 0)) ||
          grid.skip(2).take(bed.row - 2).any((row) => row[bed.soil] != '#')) {
        throw ArgumentError(
          'The seed needs a solid right bank up to the twin shutters.',
        );
      }
    }
  }

  CampaignRoom.channels(
    String address,
    String title,
    Level profile,
    int width,
    int height,
    List<(int, int, String)> cuts, {
    int? startCharge,
    SeedBed? seedBed,
    List<CubePassage> passages = const [],
  }) : this(
         address,
         title,
         profile,
         rockChannels(width, height, cuts),
         startCharge: startCharge,
         seedBed: seedBed,
         passages: passages,
       );

  final SeedBed? seedBed;
  final String address;

  final List<CubePassage> passages;
  final _links = <Outlet, CubePassage>{};
  final _ports = <CubeSide, Outlet>{};
  Outlet port(CubeSide side) => _ports[side]!;
  CubePassage? passage(Outlet? port) => _links[port];
  Outlet? get forward =>
      _ports[CubeSide.south] ??
      _links.keys.where((p) => _links[p]!.gate == CubeGate.open).firstOrNull ??
      _ports.values.firstOrNull;
}

enum CubeSide { north, south, west, east, up, down }

enum CubeGate {
  open('Open'),
  finalDoor('The three seals hold the outer door.'),
  collar('The frozen collar holds the shutter shut.'),
  valve('The pressure valve is closed.'),
  key('An iron key holds the hatch shut.'),
  shoot('The seed needs to spill over the lip of the cup.');

  const CubeGate(this.hint);
  final String hint;
}

class CubePassage {
  const CubePassage(
    this.cell,
    this.side,
    this.address,
    this.title, [
    this.gate = CubeGate.open,
  ]);
  final (int, int) cell;
  final CubeSide side;
  final String address, title;
  final CubeGate gate;

  String? get discovery => switch (address) {
    '3C2' => 'A seed floats beside a patch of dry soil. Two brass wheels hold the shutters.',
    '3C1' => 'The lamp is still cold. Its split wick looks just like Nib.',
    '3C3' => 'Here is the other end of the shoot. Its roots hold fast above the baths.',
    '3D2' => 'One copper fruit has rolled down the stairs. The branch above it has gone dark.',
    '3D1' => 'Three little seals, just like the ones on the North Door. Someone rubbed out a ray to fit the sun under the roof.',
    _ => null,
  };

  String get label =>
      '${side.name[0].toUpperCase()}${side.name.substring(1)}, $title';
  bool open(bool rooted) =>
      gate == CubeGate.open || (gate == CubeGate.shoot && rooted);
}

abstract final class HollowOpening {
  static const links = <String, List<CubePassage>>{
    '3C1': [
      CubePassage((2, 6), CubeSide.north, '', 'Outside', CubeGate.finalDoor),
      CubePassage((2, 0), CubeSide.south, '3C2', 'Vestibule'),
      CubePassage((0, 3), CubeSide.west, '3B1', 'Short Orbit', CubeGate.collar),
      CubePassage((4, 3), CubeSide.east, '3D1', 'Door School'),
      CubePassage((0, 0), CubeSide.up, '4C1', 'Roof Junction', CubeGate.valve),
      CubePassage((4, 6), CubeSide.down, '2C1', 'Wave Light', CubeGate.key),
    ],
    '3C2': [
      CubePassage((0, 7), CubeSide.north, '3C1', 'North Door'),
      CubePassage((2, 0), CubeSide.south, '3C3', 'Crossing', CubeGate.shoot),
      CubePassage(
        (0, 2),
        CubeSide.west,
        '3B2',
        'Spiral Stair',
        CubeGate.collar,
      ),
      CubePassage((4, 0), CubeSide.east, '3D2', 'Map Stair', CubeGate.shoot),
      CubePassage((0, 0), CubeSide.up, '4C2', 'Sliding Index', CubeGate.valve),
      CubePassage((0, 5), CubeSide.down, '2C2', 'Sieve', CubeGate.key),
    ],
  };

  static bool rooted(Attempt run) => run.shootProgress == 1;

  static bool corkInCup(Attempt run) => run.seedBed?.immersed(run) ?? false;

  static final northDoor = CampaignRoom.channels(
    '3C1',
    'North Door',
    Level.kindling,
    5,
    7,
    [
      (0, 0, '^.^'),
      (0, 1, '....'),
      (0, 2, '.....'),
      (0, 3, '<...>'),
      (1, 4, '.P..'),
      (1, 5, '....'),
      (2, 6, 'v.v'),
    ],
    passages: links['3C1']!,
  );

  static final vestibule = CampaignRoom.channels(
    '3C2',
    'Vestibule',
    Level.thinGlass,
    5,
    8,
    [
      (0, 0, '^.^.^'),
      (0, 1, '.....'),
      (0, 2, '<.C.'),
      (2, 3, 'I'),
      (1, 4, '...'),
      (0, 5, '<P..'),
      (0, 6, '..w_'),
      (0, 7, 'v'),
    ],
    passages: links['3C2']!,
    seedBed: const SeedBed(2, 6),
  );

  static CampaignRoom? roomAt(String? address) =>
      rooms.where((r) => r.address == address).firstOrNull;

  static final rooms = List<CampaignRoom>.unmodifiable([northDoor, vestibule]);
}

/// Two connected water cells. A recess in the next solid cell holds the
/// soil, leaving the wall intact behind it and the space above it free.
class SeedBed {
  const SeedBed(this.column, this.row);
  final int column, row;
  int get soil => column + 2;
  static const lipGap = 1 - sillUnits / Body.waterLatent;
  static const leftHeight = .94;
  Map<(int, int), double> banks(Grid grid) => {
    ...containerWalls(grid),
    (column, row): leftHeight,
  };
  static const germination = Body.waterLatent ~/ 10;
  static const sillUnits = Body.waterLatent * 3 ~/ 4;

  void checkContainment(Attempt run) {
    final occupied = <int>{};
    for (final b in lip(run).basin) {
      if (b.row != row || !contains(b.column, row)) {
        if (b.liquidUnits > 0) {
          throw StateError(
            'Water backed up outside the seed cup at step ${run.step}',
          );
        }
        continue;
      }
      if (!occupied.add(b.column)) {
        throw StateError('Overlapping water cells at step ${run.step}');
      }
      if (b.liquidUnits == 0) continue;
      final bank = b.column == column
          ? run.banks[(column, row)] ?? 0
          : 1 - lipGap;
      if (1 - b.surfaceGap() > bank + 1 / Body.waterLatent) {
        throw StateError(
          'Water above bank at (${b.column}, $row) at step ${run.step}',
        );
      }
    }
  }

  void validate(Grid grid) {
    if (row < 0 ||
        row + 1 >= grid.length ||
        column < 0 ||
        soil >= grid.first.length ||
        grid[row].substring(column, soil + 1) != 'w_#' ||
        grid[row + 1].substring(column, soil + 1) != '###') {
      throw ArgumentError(
        'The seed cup needs two supported cells and a soil bank.',
      );
    }
  }

  bool contains(int x, int y) => y == row && (x == column || x == column + 1);

  Body lip(Attempt run) => run.waters.firstWhere(
    (b) => b.initialRow == row && b.initialColumn == column + 1,
  );

  bool immersed(Attempt run) => run.bodies.any(
    (b) =>
        run.grid[b.initialRow][b.initialColumn] == 'C' &&
        b.column == column &&
        b.bottom >= row + lip(run).surfaceGap() &&
        b.top < row + 1 &&
        lip(run).surfaceGap() < 1,
  );
}
