---
aliases:
has_id_wikidata: Q28449455
---

# [[TOML]] 

#is_/same_as :: [[WD~TOML,28449455]] 

## #has_/text_of_/abstract 

> Tom's Obvious, Minimal Language (**TOML**, originally Tom's Own Markup Language) 
> is a file format for configuration files. 
> 
> It is designed to be easy to read and write by being minimal (unlike the more-complex YAML) 
> and by using human-readable syntax. 
> 
> The project standardizes the implementation of the ubiquitous INI file format, 
> removing ambiguity from its interpretation. 
> 
> Originally created by Tom Preston-Werner, the TOML specification is open source. 
> TOML is used in a number of software projects and has 
> libraries implemented in all popular programming languages.
>
> [Wikipedia](https://en.wikipedia.org/wiki/TOML)  

## Description 

TOML is essentially INI with a real type system and nesting. Every key belongs to a record declared in square brackets, and the record header carries the structure instead of indentation.

```toml
# comments use hash

title = "Pipeline config"
enabled = true
retries = 3
timeout = 30.5
created = 2026-09-09T14:30:00Z

[database]
host = "db.internal"
port = 5432
tags = ["primary", "eu-west"]

[database.pool]
min = 2
max = 20

[[stage]]
name = "build"
script = "dotnet build"

[[stage]]
name = "test"
script = "dotnet test"

```

The dotted header `[database.pool]` is what nesting looks like. 
The YAML version is shorter, but depth is carried by leading whitespace. 

```yaml
title: Pipeline config
enabled: true
retries: 3
timeout: 30.5
created: 2026-09-09T14:30:00Z

database:
  host: db.internal
  port: 5432
  tags: [primary, eu-west]
  pool:
    min: 2
    max: 20

stage:
  - name: build
    script: dotnet build
  - name: test
    script: dotnet test
    
```

In TOML the full path is restated in the header, so a line's position in the tree is stated explicitly and locally. 
That redundancy is the cost in tokens and the reason it survives in-place edits better.

Arrays of records use double brackets and repeat.
Inline records can be used for short flat values, `owner = { name = "Matthias", team = "platform" }`, 
though the convention is to keep them small.

Types are inferred from syntax rather than declared: 
bare `3` is an integer, `"3"` a string, `true` a boolean, and dates are first-class. 
Multi-line strings use triple quotes, with `'''` for literal strings where 
backslashes are NOT escapes, which is convenient for Windows paths and regexes.

For .NET, `Tomlyn` is the usual parser, and 
`taplo` is a good standalone formatter and validator for checking generated files before they land.