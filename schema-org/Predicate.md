---
aliases:
  - Statement
  - Semantic_Triple
  - S-P-O
  - Claim~Logic
  - Proposition
  - ""
  - Predicate
confidential: public
isDeleted: false
isReadOnly: false
license: CC BY-SA 4.0
publish: true
tags:
  - class/Property
  - schema-org/Property
type: Meta
dv_like: this
dv_has_range: "[[Class/is_a_/Data_Type|Data_Type]]"
dv_is_:
  same_as:
    - "[[/_Standards/schema-org/Predicate|Predicate]]"
    - "[[/_public/schema-org/Predicate.public|Predicate.public]]"
    - "[[/_internal/schema-org/Predicate.internal|Predicate.internal]]"
    - "[[/_protect/schema-org/Predicate.protect|Predicate.protect]]"
    - "[[/_private/schema-org/Predicate.private|Predicate.private]]"
    - "[[/_personal/schema-org/Predicate.personal|Predicate.personal]]"
    - "[[/_secret/schema-org/Predicate.secret|Predicate.secret]]"
    - "[[Predicate]]"
dv_is_same_as:
  - "[[Predicate]]"
  - "[[/_public/schema-org/Predicate.public|Predicate.public]]"
  - "[[/_internal/schema-org/Predicate.internal|Predicate.internal]]"
  - "[[/_protect/schema-org/Predicate.protect|Predicate.protect]]"
  - "[[/_private/schema-org/Predicate.private|Predicate.private]]"
  - "[[/_personal/schema-org/Predicate.personal|Predicate.personal]]"
  - "[[/_secret/schema-org/Predicate.secret|Predicate.secret]]"
---

# [[Predicate]] 

#is_a_/class  

Class of Predicates; adds [[Property|Properties]] or [[Relation|Relations]] to Notes in the Form of Key: Value Pairs, 
- either in the Front-Matter [[Property|property]]
- or in the Text using 2 Colons and either round or square Brackets like = `=this.dv_like` . 
These Pairs form Connections/Sentences between the current Note (as the Subject), the Key (as the Verb/Predicate) and the Object (or Value).

#class/Predicate 
has_range = `=this.dv_has_range` 

These S-P-O (Subject-Predicate-Object) Triples are also known as Claims. 
The current Document/Note is always the (implied) Subject of a Relation or Property/Quantity. 
Subjects and Objects are also named `Entities` due to their unique Names which give them an Id`entity` in contrast to Values which don't have/need relations or Metadata.

S-P-O Claims form a semantic Graph, unlike the simple Links, which don't have a specific Meaning. 

Semantic Graphs are much richer and allow for automated inference of Information: 
* Relations: reference another Document/Object. 
	* Tags and Names of Relations start with either #is_/ or #has_/ (Names drop the # and /). Schema.org defines ca. 700 Relations which are imported here
	* TODO: ==Quantities with Enumerations as Values need to be decided on!== Enum Values are Singleton/Flyweight Instances
* Properties: specify a Value. This can be a string, but also JSON Types like double, int, DateTime etc. and even Lists of Values are allowed. 
  Depending on the Value Type we distinguish: 
	* Texts: Labels, Names, URLs, Descriptions etc. start with #has_/text_of_/  
	* Counts: integer Cardinals and Ordinals start with #has_/number_of_/  
	* Quantities: continuous float-point Values (often 1-dimensional Scalars) start with #has_/value_for_/ 
	* geographic Objects: start with #has_/location_/ but also 2D and 3D Vectors for Locations 
	* Date and Time: are written in ISO Format with Tags like #has_/time_/ .  Missing Time indicates Noon; missing Date indicates a periodic Event
	* Durations: start with #has_/duration_/ and are specified using the ISO-Notation P#Y#M#DT#H#M#S.### 
	* Recurrence: start with #has_/recurrence and are specified using the Cron-Notation P#Y#M#DT#H#M#S.### 
	* Urls: usually specify Web-Addresses using #has_/url_for_/, but may also be URIs which are only (unique) Identifiers 
	* Flags: Tags are Boolean Properties/Attribute and can be applied using #is_/ or #is_not_/  
	* Lists: are Values enclosed in [ square Brackets, separated by Commas ] . 
	* Types: common Type(s) of Entities can be specified by Tags #is_a directly followed by the Class Name 
		* do __not__ flex the Predicate when the class starts with a Vowel like so: is_a :: ant, because then you have a special case in each query! These make up only 20% of all classes. 

#is_a 
#is_a 
Entering these Predicates is supported by #Tags of the same name, which are also supported in the FrontMatter (unlike [ [Links]]). These Tags are structured further to support drill-down and to distinguish them from ad-hoc Tags: 
- 

Predicate Names typically...
- start with `is_` or `are` e.g. for passive Relations or...
- start with `has_`, `have`, `does` or end with `-is` (for Type Statement )

Type Names are given in singular Form, because it is usually easy to construct the plural Form.
but that is too close to the Name of arbitrary Collections. 

By generating Folders with dedicated Templates for each Type 
you can promote consistent Naming. 

Derived from [Schema.org](https://schema.org/docs/developers.html) 


```dataviewjs
// Scope: '' = whole vault, or a Dataview source such as '"Projects"' or '#tag'
const source = '';
const minTotal = 10;                     // show rows with totalCount > 9
const path = 'property-types.tsv';       // export target, relative to the vault root
const kinds = ['text', 'list', 'number', 'checkbox', 'date', 'datetime', 'link', 'duration', 'empty', 'object'];
const listTypes = new Set(['multitext', 'tags', 'aliases']);
const mtm = app.metadataTypeManager;

// Dataview's key normalisation (canonicalizeVarName): whitespace -> '-', drop other symbols, lowercase
const canon = k => k.replace(/\s/gu, '-')
  .replace(/[^0-9\p{Letter}_\-\p{Extended_Pictographic}]/gu, '').toLocaleLowerCase();

// Type of one value: raw YAML (frontmatter) or Dataview-parsed (inline)
const kindOf = v => {
  if (v === null || v === undefined || v === '') return 'empty';
  if (Array.isArray(v) || (typeof v?.array === 'function' && Array.isArray(v.values))) return 'list';
  if (typeof v === 'boolean') return 'checkbox';
  if (typeof v === 'number') return 'number';
  if (v instanceof Date) return 'date';
  if (v?.isLuxonDateTime) return (v.hour || v.minute || v.second) ? 'datetime' : 'date';
  if (v?.isLuxonDuration) return 'duration';
  if (typeof v?.markdown === 'function' && v.path !== undefined) return 'link';
  if (typeof v === 'object') return 'object';
  const s = String(v);
  if (/^\d{4}-\d{2}-\d{2}$/.test(s)) return 'date';
  if (/^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}/.test(s)) return 'datetime';
  return 'text';
};

// Type assigned in Properties view (types.json), normalised to the kinds above
const assignedOf = key => {
  const k = key.toLowerCase();
  const t = mtm?.getAssignedType?.(k) ?? mtm?.types?.[k]?.type ?? '';
  return listTypes.has(t) ? 'list' : t;
};

const stats = new Map();
const count = (key, value, origin) => {
  const id = key.toLowerCase();                      // Obsidian property names ignore case
  const row = stats.get(id) ?? { name: key, fm: 0, inline: 0, mismatch: 0, ...Object.fromEntries(kinds.map(k => [k, 0])) };
  const kind = kindOf(value);
  row[kind]++;
  row[origin]++;
  if (origin === 'fm') {
    const assigned = assignedOf(key);
    if (assigned && kind !== 'empty' && kind !== assigned) row.mismatch++;
  }
  stats.set(id, row);
};

for (const page of dv.pages(source)) {
  // Frontmatter: raw YAML from Obsidian's cache
  const fm = app.metadataCache.getCache(page.file.path)?.frontmatter ?? {};
  const fmKeys = new Set();
  for (const [key, value] of Object.entries(fm)) {
    if (key === 'position' && value?.start) continue; // older Obsidian: internal field
    fmKeys.add(key).add(canon(key));
    count(key, value, 'fm');
  }
  // Inline fields: Dataview page keys that are not frontmatter, raw keys only
  const keys = Object.keys(page).filter(k => k !== 'file' && !fmKeys.has(k));
  for (const key of keys) {
    const isNormalisedCopy = keys.some(other => other !== key && canon(other) === key);
    if (!isNormalisedCopy) count(key, page[key], 'inline');
  }
}

const all = [...stats.values()].map(r => ({
  ...r,
  totalCount: kinds.reduce((n, k) => n + r[k], 0),
  source: r.fm && r.inline ? 'fm+inline' : r.fm ? 'fm' : 'inline',
  assigned: assignedOf(r.name),
}));
const shown = all
  .filter(r => r.totalCount >= minTotal)
  .sort((a, b) => b.totalCount - a.totalCount || a.name.localeCompare(b.name));
const header = ['Property', 'totalCount', 'Query key', ...kinds, 'Mismatch', 'Source', 'Assigned'];
const rows = shown.map(r => [r.name, r.totalCount, canon(r.name), ...kinds.map(k => r[k] || ''), r.mismatch || '', r.source, r.assigned]);

dv.paragraph(`${shown.length} of ${all.length} fields with totalCount > ${minTotal - 1}`);
dv.table(header, rows);

// TSV export: quote a cell only when it holds a tab or line break, doubling inner quotes
const cell = v => {
  const s = String(v ?? '');
  return /[\t\r\n]/.test(s) ? '"' + s.replace(/"/g, '""') + '"' : s;
};
const tsv = [header, ...rows].map(r => r.map(cell).join('\t')).join('\n') + '\n';

const btn = dv.el('button', `Export ${rows.length} rows to ${path}`);
btn.onclick = async () => {
  await app.vault.adapter.write(path, tsv);
  await navigator.clipboard.writeText(tsv);
  btn.textContent = `Wrote ${rows.length} rows to ${path} (also on clipboard) at ${new Date().toLocaleTimeString()}`;
};
```




#has_/Pros 


## Confidential Links & Embeds: 

### #is_/same_as :: [[/_Standards/schema-org/Predicate|Predicate]] 

### #is_/same_as :: [[/_public/schema-org/Predicate.public|Predicate.public]] 

### #is_/same_as :: [[/_internal/schema-org/Predicate.internal|Predicate.internal]] 

### #is_/same_as :: [[/_protect/schema-org/Predicate.protect|Predicate.protect]] 

### #is_/same_as :: [[/_private/schema-org/Predicate.private|Predicate.private]] 

### #is_/same_as :: [[/_personal/schema-org/Predicate.personal|Predicate.personal]] 

### #is_/same_as :: [[/_secret/schema-org/Predicate.secret|Predicate.secret]] 

