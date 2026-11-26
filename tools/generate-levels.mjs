import {writeFileSync} from 'node:fs';

// Rebuilding a chapter must not change already published puzzles.
const bandEnds = [12, 42, 104, 204, 340, 516, 712, 940, 1200];
const offsets = [[-1, 0, 1], [0, 1, 2], [1, 0, 4], [0, -1, 8]];

function randomFor(stage) {
  let state = Math.imul(stage, 2654435761) >>> 0;
  return limit => {
    state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
    return Math.floor((state / 4294967296) * limit);
  };
}

function shuffled(values, roll) {
  const result = [...values];
  for (let i = result.length - 1; i > 0; --i) {
    const j = roll(i + 1);
    [result[j], result[i]] = [result[i], result[j]];
  }
  return result;
}

function adjacent(id, size) {
  const result = [];
  for (const [dy, dx, bit] of offsets) {
    const y = Math.floor(id / size) + dy, x = id % size + dx;
    if (x >= 0 && y >= 0 && x < size && y < size) result.push([y * size + x, bit]);
  }
  return result;
}

function pairBlock(depth, classes, roll) {
  const open = shuffled(classes, roll).slice(0, depth);
  return [...open, ...open.slice().reverse()];
}

function fillPairs(count, depth, classes, roll) {
  const result = [];
  while (result.length < count) {
    const available = Math.min(depth, (count - result.length) / 2);
    result.push(...pairBlock(result.length === 0 ? available : 1 + roll(available), classes, roll));
  }
  return result;
}

// Randomly grow a directed forest from the initially playable row. Consuming a
// parent certifies the order in which its children can enter the witness.
function branchingBoard(size, roll) {
  const area = size * size, bottom = area - size;
  const hole = size % 2 ? roll(bottom) : -1;
  for (let trial = 0; trial < 32; trial++) {
    const arrows = Array(area).fill(0), discovered = new Set();
    const available = [], route = [];
    for (let id = bottom; id < area; id++) {
      available.push(id);
      discovered.add(id);
    }
    while (available.length) {
      const index = roll(available.length);
      const [parent] = available.splice(index, 1);
      route.push(parent);
      const candidates = shuffled(adjacent(parent, size), roll)
        .filter(([id]) => id !== hole && !discovered.has(id));
      for (const [id, bit] of candidates.slice(0, 2)) {
        discovered.add(id);
        available.push(id);
        arrows[parent] |= bit;
      }
    }
    if (route.length === area - (hole >= 0 ? 1 : 0)) return {route, arrows};
  }
  // Guaranteed connected fallback with independent lanes.
  const arrows = Array(area).fill(0), route = [];
  for (const x of shuffled(Array.from({length:size}, (_, i) => i), roll)) {
    for (let id = bottom + x; id >= 0; id -= size) {
      if (size % 2 && id === hole % size) continue;
      route.push(id);
      if (id >= size && !(size % 2 && id - size === hole % size)) arrows[id] = 1;
    }
  }
  return {route, arrows};
}

// Only one entry opens the corridor. Its nested, distinct pairs force the
// advertised tray depth. Bottom-row decoys share a fifth, independent class.
function corridorBoard(size, depth, classes, roll) {
  const area = size * size, bottom = area - size;
  const arrows = Array(area).fill(0), chain = [];
  let reverse = !!roll(2);
  const gate = reverse ? area - 1 : bottom;
  for (let y = size - 2; y >= 0; y--) {
    for (let step = 0; step < size; step++) {
      chain.push(y * size + (reverse ? size - 1 - step : step));
    }
    reverse = !reverse;
  }
  if (size % 2) chain.pop();
  const path = [gate, ...chain];
  for (let i = 1; i < path.length; i++) {
    arrows[path[i - 1]] = adjacent(path[i - 1], size).find(([id]) => id === path[i])[1];
  }
  const roots = shuffled(Array.from({length:size}, (_, i) => bottom + i).filter(id => id !== gate), roll);
  const route = [...roots, ...path];
  const decoys = size % 2 ? size - 1 : size;
  const digits = [...Array(decoys).fill(classes[4]),
    ...fillPairs(route.length - decoys, depth, classes.slice(0, 4), roll)];
  return {route, arrows, digits};
}

function generate(number) {
  const band = bandEnds.findIndex(end => number <= end);
  const size = band + 2, start = (bandEnds[band - 1] || 0) + 1;
  const fraction = (number - start) / (bandEnds[band] - start);
  const roll = randomFor(number);
  const classes = shuffled([1, 2, 3, 4, 5], roll);
  const isVault = size >= 3 && fraction >= .4 && (number % 4 === 0 || number === bandEnds[band]);
  const depth = Math.min(4, 1 + Math.floor(fraction * 2.99) + (size >= 4 ? 1 : 0));
  const board = isVault ? corridorBoard(size, depth, classes, roll) : branchingBoard(size, roll);
  const digits = board.digits ?? fillPairs(board.route.length, depth, classes, roll);
  const tiles = Array(size * size).fill(0);
  for (let i = 0; i < digits.length; i++) {
    const kind = digits[i], id = board.route[i];
    // Looks can mislead. Identical pigments may carry unrelated digits.
    const pigment = fraction > .55 && roll(4) === 0 ? number % 6 : roll(6);
    tiles[id] = pigment * 10 + (roll(2) ? kind : 10 - kind);
  }
  return {n:number, s:size, t:tiles, a:board.arrows, p:board.route,
    m:isVault ? depth + 1 : 0, version:2};
}

for (let chapter = 1; chapter <= 24; chapter++) {
  const levels = Array.from({length:50}, (_, i) => generate((chapter - 1) * 50 + i + 1));
  writeFileSync(new URL('../assets/levels/chapter_' + chapter + '.json', import.meta.url),
    JSON.stringify(levels) + '\n');
}
