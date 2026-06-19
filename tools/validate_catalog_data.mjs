import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve('entry/src/main/resources/rawfile/data');
const domains = ['stations', 'railway_lines', 'train_models', 'railway_terms', 'articles'];
const loaded = new Map();
const errors = [];

for (const domain of domains) {
  const directory = path.join(root, domain);
  const index = JSON.parse(fs.readFileSync(path.join(directory, 'index.json'), 'utf8'));
  const ids = new Set();
  const entries = [];
  for (const descriptor of index.entries.filter(entry => entry.enabled)) {
    const filePath = path.join(directory, descriptor.file);
    if (!fs.existsSync(filePath)) {
      errors.push(`${domain}: missing ${descriptor.file}`);
      continue;
    }
    const item = JSON.parse(fs.readFileSync(filePath, 'utf8'));
    if (item.id !== descriptor.id) {
      errors.push(`${domain}: index id ${descriptor.id} differs from file id ${item.id}`);
    }
    if (ids.has(item.id)) {
      errors.push(`${domain}: duplicate id ${item.id}`);
    }
    ids.add(item.id);
    entries.push(item);
  }
  loaded.set(domain, entries);
}

const stations = loaded.get('stations');
const lines = loaded.get('railway_lines');
const stationIds = new Set(stations.map(item => item.id));
const lineIds = new Set(lines.map(item => item.id));

for (const station of stations) {
  if (station.x < 0 || station.x > 100 || station.y < 0 || station.y > 100) {
    errors.push(`station ${station.id}: map coordinate outside 0..100`);
  }
  for (const lineId of station.lines) {
    if (!lineIds.has(lineId)) {
      errors.push(`station ${station.id}: missing line ${lineId}`);
    }
  }
}

for (const line of lines) {
  for (const stationId of line.stationIds) {
    if (!stationIds.has(stationId)) {
      errors.push(`line ${line.id}: missing station ${stationId}`);
    }
  }
}

if (errors.length > 0) {
  console.error(errors.join('\n'));
  process.exitCode = 1;
} else {
  console.log('Catalog validation passed.');
}
