// Lets Dart tests drive the real engine on a computer: one JSON request per
// stdin line ({"method": "...", "args": "<json>"}), one reply per stdout line
// (the same {ok, value|error} the app gets from the bundled engine).
import {createInterface} from 'node:readline';

import {PokedexBattle} from './src/engine.js';

const lines = createInterface({input: process.stdin, crlfDelay: Infinity});
for await (const line of lines) {
  if (!line.trim()) continue;
  const {method, args} = JSON.parse(line);
  process.stdout.write(PokedexBattle.call(method, args) + '\n');
}
