const DESCRIPTION = /^\s*description\s*$/;
const LANGUAGE = /^\s*lang\s+"([^"]+)"\s*$/;
const STAT_KEYS = /^\s*\d+\s+\S/;
const VARIANT_TEXT = /"(?:[^"\\]|\\.)*"/;

function nonblank(lines, first, limit) {
  while (first < limit && lines[first].trim() === '') first++;
  return first;
}

function readVariants(lines, first, limit, context) {
  const start = nonblank(lines, first, limit);
  const token = lines[start]?.trim();
  if (start >= limit || !/^\d+$/.test(token)) throw new Error(`${context}: missing variant count at line ${start + 1}`);
  const count = Number(token);
  let end = start + 1;
  for (let variant = 0; variant < count; variant++) {
    end = nonblank(lines, end, limit);
    if (end >= limit || !VARIANT_TEXT.test(lines[end]) || LANGUAGE.test(lines[end])) {
      throw new Error(`${context}: invalid variant ${variant + 1} of ${count} at line ${end + 1}`);
    }
    end++;
  }
  return { start, end, count, lines: lines.slice(start, end) };
}

export function putTraditionalChineseInSegment(asset, path, locale = null) {
  if (asset.length < 2 || asset.length % 2 || asset.readUInt16LE(0) !== 0xfeff) {
    throw new Error(`${path}: expected a UTF-16LE byte-order mark`);
  }
  const text = asset.toString('utf16le', 2);
  const parts = text.split(/(\r\n|\n)/);
  const lines = parts.filter((line, index) => index % 2 === 0);
  const starts = [];
  for (let line = 0; line < lines.length; line++) {
    if (DESCRIPTION.test(lines[line])) starts.push(line);
  }
  const edits = [];
  const statistics = { descriptions: starts.length, withTraditional: 0, changed: 0, inserted: 0, fallback: 0 };
  for (let block = 0; block < starts.length; block++) {
    const start = starts[block];
    const limit = starts[block + 1] ?? lines.length;
    const langs = [];
    for (let line = start + 1; line < limit; line++) {
      const language = LANGUAGE.exec(lines[line]);
      if (language) langs.push({ name: language[1], line });
    }
    const traditionalGroup = langs.findIndex(language => language.name === 'Traditional Chinese');
    if (traditionalGroup < 0) {
      statistics.fallback++;
      continue;
    }
    if (langs.slice(traditionalGroup + 1).some(language => language.name === 'Traditional Chinese')) {
      throw new Error(`${path}: repeated Traditional Chinese group at line ${start + 1}`);
    }
    const keys = nonblank(lines, start + 1, langs[0].line);
    if (keys >= langs[0].line || !STAT_KEYS.test(lines[keys])) throw new Error(`${path}: invalid stat list at line ${keys + 1}`);
    const traditional = readVariants(lines, langs[traditionalGroup].line + 1, langs[traditionalGroup + 1]?.line ?? limit, path);
    if (traditional.count === 0) {
      statistics.fallback++;
      continue;
    }
    statistics.withTraditional++;
    let destination;
    if (locale === null) {
      destination = readVariants(lines, keys + 1, langs[0].line, path);
    } else {
      const slots = langs.filter(language => language.name === locale);
      if (slots.length > 1) throw new Error(`${path}: repeated ${locale} group at line ${start + 1}`);
      if (slots.length === 0) {
        const marker = lines[langs[traditionalGroup].line].replace('"Traditional Chinese"', `"${locale}"`);
        edits.push({ start: traditional.end, end: traditional.end, lines: [marker, ...traditional.lines] });
        statistics.inserted++;
        continue;
      }
      const slot = langs.indexOf(slots[0]);
      destination = readVariants(lines, langs[slot].line + 1, langs[slot + 1]?.line ?? limit, path);
    }
    if (destination.lines.join('\n') !== traditional.lines.join('\n')) {
      edits.push({ start: destination.start, end: destination.end, lines: traditional.lines });
    }
  }
  statistics.changed = edits.length;
  if (edits.length === 0) return { data: asset, statistics };

  // Some CSDs mix LF and CRLF. Preserve delimiters outside the edited variants.
  const output = [];
  let position = 0;
  for (const edit of edits) {
    output.push(parts.slice(position * 2, edit.start * 2).join(''));
    const ending = parts[edit.start * 2 + 1] ?? parts[edit.start * 2 - 1] ?? parts[1] ?? '\n';
    if (edit.start === lines.length) output.push(ending);
    for (const [index, line] of edit.lines.entries()) {
      const oldLine = edit.start + index;
      const hasMore = index < edit.lines.length - 1 || edit.end < lines.length;
      const originalEnding = oldLine < edit.end ? parts[oldLine * 2 + 1] : undefined;
      output.push(line, hasMore ? originalEnding ?? ending : '');
    }
    position = edit.end;
  }
  output.push(parts.slice(position * 2).join(''));
  return { data: Buffer.from('\ufeff' + output.join(''), 'utf16le'), statistics };
}
