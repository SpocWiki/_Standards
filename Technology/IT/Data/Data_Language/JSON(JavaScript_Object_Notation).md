---
has_id_wikidata: Q2063
dv_has_:
  name_:
    ar: جسون
    be-tarask: JSON
    bg: JSON
    bn: জেসন
    br: JavaScript Object Notation
    ca: JSON
    cs: JavaScript Object Notation
    de: JSON
    en: JSON
    en-us: JSON
    eo: JavaScript Object Notation
    es: JavaScript Object Notation
    eu: JavaScript Object Notation
    fa: جیسن
    fi: JSON
    fr: JavaScript Object Notation
    ga: JSON
    gl: JSON
    he: JSON
    hi: जावास्क्रिप्ट ऑब्जेक्ट नोडेशन
    hu: JSON
    hy: JSON
    id: JSON
    io: JSON
    it: JSON
    ja: JavaScript Object Notation
    kaa: JSON
    ko: JSON
    ky: JSON
    lt: JSON
    lv: JSON
    mk: JSON
    ml: ജെസൺ
    ms: JSON
    mul: JSON
    nb: JSON
    ne: जाभास्क्रिप्ट अब्जेक्ट नोटेसन
    nl: JSON
    nn: JSON
    pl: JSON
    pt: JSON
    pt-br: JSON
    ro: JSON
    ru: JSON
    sl: JSON
    sv: JSON
    sw: JSON
    ta: யேசண்
    th: เจซัน
    tr: JSON
    uk: JSON
    vi: JavaScript Object Notation
    zh: JSON
    zh-cn: JSON
    zh-hans: JSON
    zh-hant: JSON
aliases:
  - JavaScript Object Notation
  - JSON
  - جسون
  - جیسن
  - जाभास्क्रिप्ट अब्जेक्ट नोटेसन
  - जावास्क्रिप्ट ऑब्जेक्ट नोडेशन
  - জেসন
  - யேசண்
  - ജെസൺ
  - เจซัน
  - json
subclass_of: "[[/_Standards/Technology/IT/Data/Data_Language|Data_Language]]"
---

# [[JSON(JavaScript_Object_Notation)]] 

JSON (JavaScript Object Notation) is a lightweight, text-based data interchange format 
built from objects, arrays, strings, numbers, booleans and null.

is the most common Data Exchange and Storage Format due to 
- efficient Representation (better than [[../../../../../_internal/Philosophy/Epistemology/Knowledge/PKM(Personal_Knowledge_Management)/Obsidian(SW)/XML(eXtensible_Markup_Language)|XML(eXtensible_Markup_Language)]]) 
- human Readable, esp. when formatted well, 
  though [[YAML(Yet_another_Markup_Language)]] Superset is even better 


## #has_/text_of_/abstract 

> **JSON** (JavaScript Object Notation) is an open standard file format and data interchange format 
> that uses human-readable text to store and transmit data objects consisting of 
> - name–value pairs and 
> - arrays (or other serializable values). 
> It is a commonly used data format with diverse uses in electronic data interchange, 
> including that of web applications with servers.
>
> JSON is a language-independent data format. It was derived from JavaScript, 
> but many modern programming languages include code to generate and parse JSON-format data. 
> JSON filenames use the extension .json.
>
> [[../../../../../_internal/Technology/IT/Software/SW~Programming/SW~Architecture/Crockford,Douglas|Crockford,Douglas]] originally specified the JSON format in the early 2000s. 
> He and Chip Morningstar sent the first JSON message in April 2001.
>
> [Wikipedia](https://en.wikipedia.org/wiki/JSON) 


| Format               | Example                   |                   Standard JSON? |
| -------------------- | ------------------------- | -------------------------------: |
| JSON array           | `[{"id":1},{"id":2}]`     | multiple single-property Objects |
| JSON5                |                           |                   human-editable |
| **Newtonsoft**       |                           |         `SupportMultipleContent` |
|                      | `{"id":1}` `{"id":2}`     |          whitespace-separated... |
|                      | `1 2 3`                   |             ...no Commas allowed |
| JSONL / NDJSON       | `{"id":1}` <br>`{"id":2}` |       one JSON document per line |
|                      |                           |                                  |
| List                 | 1, 2                      |      Fragment, validate with [ ] |
| Multiple JSON values | `{"id":1},{"id":2}`       |      Fragment, validate with [ ] |
| Property-List        | "id":1, "id":2            |      Fragment, validate with { } |

## JSON5 

particularly useful for configuration files, 
because it is not sensitive to WhiteSpace like e.g. [[YAML(Yet_another_Markup_Language)|YAML]] 

| Feature                                  | Example                               |
| ---------------------------------------- | ------------------------------------- |
| **Unquoted property names**              | `name: 'Alice'`                       |
| **Single-quoted** strings                | `'Alice'`                             |
| **Trailing commas**                      | `{ name: 'Alice', }`                  |
| Leading/**trailing decimal point**       | `value: .5` or `value: 5.`            |
| EoL-Comments                             | `// This is a comment`                |
| Multi-Line-Comments                      | `/* This is also a comment */`        |
| 0x Hexadecimal numbers                   | `value: 0xFF`                         |
| `+` sign on numbers                      | `value: +42`                          |
| Multiline strings by escaping Line-Break | `'This is a \`<br>`multiline string'` |

## Simplified JSON and YAML styles 

Each row writes the same record, `{"name": "Anna", "tags": ["a", "b"]}` in strict JSON, 
in one of the relaxed, simplified or neighbouring styles. 
Most drop the quotes around keys and strings, the commas between items, the outer brackets, or all three. 
The record streams (JSONL, Newtonsoft multiple content) are in the table above. 

Columns of [Styles](#styles) <a id="styles-meta"></a>:

|Column	|Description	|
|-	|-	|
|Quotes	|whether keys and string values need quotes	|
|Commas	|whether items of objects and arrays are separated by commas	|
|Comments	|comment markers the style allows	|
|Spec	|specification or main parser; superset or subset of JSON or YAML	|

Styles <a id="styles"></a>:

| Format                  | Example                                          | Quotes                                                  | Commas                                         | Comments              | Spec                                                                                                                                            |
| ----------------------- | ------------------------------------------------ | ------------------------------------------------------- | ---------------------------------------------- | --------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| __text                  | __text                                           | __text                                                  | __text                                         | __text                | __text                                                                                                                                          |
| JSON                    | `{"name": "Anna", "tags": ["a", "b"]}`           | required                                                | required, no trailing                          | none                  | RFC 8259, the reference                                                                                                                         |
| JSONC                   | `{"name": "Anna" /* who */, "tags": ["a", "b"]}` | required                                                | required; trailing allowed in VS Code settings | `//` `/* */`          | VS Code `jsonc-parser`; JSON with comments                                                                                                      |
| JSON5                   | `{name: 'Anna', tags: ['a', 'b',],}`             | keys optional, strings `'` or `"`                       | required, trailing allowed                     | `//` `/* */`          | json5.org; details in [JSON5](#json5)                                                                                                           |
| Hjson                   | `name: Anna`<br>`tags: ["a", "b"]`               | optional; a quoteless value runs to the line end        | optional at the line end                       | `#` `//` `/* */`      | hjson.github.io; root braces optional                                                                                                           |
| RJSON                   | `{name: Anna tags: [a b]}`                       | optional ("bare strings")                               | optional, trailing allowed                     | varies by parser      | relaxedjson.org (`really-relaxed-json`); Perl `JSON::Relaxed` adds `//` `/* */`; Go `rjson` instead inserts commas at line ends                 |
| HOCON                   | `name = Anna`<br>`tags = [a, b]`                 | optional                                                | optional at the line end                       | `#` `//`              | Lightbend (Typesafe) Config; `=` or `:`, `a.b.c` path keys, `${x}` substitutions, `include`                                                     |
| CSON                    | `name: 'Anna'`<br>`tags: ['a', 'b']`             | strings required                                        | optional at the line end                       | `#`                   | CoffeeScript Object Notation (`cson`); indentation instead of braces                                                                            |
| YAML flow               | `{name: Anna, tags: [a, b]}`                     | optional (plain scalars)                                | required                                       | `#` after a space     | YAML 1.2, which reads JSON as well; Obsidian `parseYaml`; Table Fields `__json`                                                                 |
| YAML block              | `name: Anna`<br>`tags:`<br>`  - a`<br>`  - b`    | optional                                                | none, indentation                              | `#`                   | YAML 1.2, [[YAML(Yet_another_Markup_Language)\|YAML]]; Obsidian front matter                                                                    |
| KYAML                   | `{name: "Anna", tags: ["a", "b"]}`               | strings `"` required, keys bare unless ambiguous        | required                                       | `#`                   | Kubernetes KEP-5295, `kubectl get -o kyaml`; YAML subset, flow style only, not whitespace-sensitive; alpha 1.34, beta 1.35                      |
| StrictYAML              | `name: Anna`<br>`tags:`<br>`- a`<br>`- b`        | optional; every value a string unless a schema types it | none, indentation                              | `#`                   | Python `strictyaml`; YAML subset without flow style, anchors, tags, duplicate keys or implicit typing                                           |
| NestedText              | `name: Anna`<br>`tags:`<br>`  - a`<br>`  - b`    | none, no escaping; every value a string                 | none, indentation                              | `#` at the line start | nestedtext.readthedocs.io (Python `nestedtext`); not a YAML subset                                                                              |
| TOON                    | `name: Anna`<br>`tags[2]: a,b`                   | optional                                                | required in inline arrays and table rows       | unconfirmed           | Token-Oriented Object Notation (toon-format spec, draft); for LLM prompts; uniform arrays as a header `users[2]{id,name}:` and one row per item |
| TOML                    | `name = "Anna"`<br>`tags = ["a", "b"]`           | strings required, keys bare                             | required in arrays                             | `#`                   | toml.io v1.0; `[section]` tables instead of nested braces                                                                                       |
| EDN                     | `{:name "Anna" :tags ["a" "b"]}`                 | strings required, `:keywords` bare                      | none (a comma is whitespace)                   | `;`                   | Extensible Data Notation (Clojure); sets `#{}`, tagged literals `#inst`                                                                         |
| JSON Text Sequences     | `␞{"name": "Anna"}`<br>`␞{"name": "Ben"}`        | required                                                | required inside each record                    | none                  | RFC 7464; each record starts with RS (U+001E) and ends with LF                                                                                  |
| Table Fields `__object` | `name: Anna, tags: [a, b]`                       | optional                                                | required                                       | none                  | YAML flow mapping without the outer `{}` (Obsidian plugin Table Fields)                                                                         |
| Table Fields `__list`   | `a, 2, true`<br>`1.5; 2` (`__list;float`)        | optional                                                | the separator after `__list`, default `,`      | none                  | YAML flow sequence without the outer `[]`; items optionally typed (`__list,int`)                                                                |

- KYAML's versions differ between sources: the Kubernetes reference says alpha in 1.34 and beta in 1.35, the KEP also lists stable in 1.37. 
- TOON's spec was still a draft (versions 3.x-4.x) when checked on 2026-12-06; whether it allows comments was not confirmed. 
- RJSON is the name of several incompatible formats; check the parser before relying on its comma or comment rules. 


