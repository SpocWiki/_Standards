---
aliases:
  - cardinality_min
  - min_count
  - minCount
  - sh:minCount
  - owl:minCardinality
  - has cardinality min
confidential: public
cssclasses:
  - Predicate
  - Count
tags:
  - class/Property
  - schema-org/Property/Count
type: Pred_Count
dv_has_domain: "[[../Property|Property]]"
dv_has_range: "[[../Class/is_a_/Data_Type/Number/Integer|Integer]]"
dv_has_key_path: has_/cardinality_/min
dv_has_cardinality_max: 1
dv_has_cardinality_min: 0
---

# [[has_cardinality_min]] 

has_key_path = `=this.dv_has_key_path` 
has_cardinality_max = `=this.dv_has_cardinality_max` 
has_cardinality_min = `=this.dv_has_cardinality_min` 

How many distinct values a property or relation must hold in a note that has it: 
`0` (the default) allows an empty field, `2` asks for a pair. 
A note holding the field with fewer values is reported as `TOO-FEW`; 
a field missing from a note is not reported until note classes say which notes it applies to (its `dv_has_domain`). 
This note describes itself: a property has at most 1 minimum, and none is required, so its own maximum is `1` and its minimum `0`. 

Standards: SHACL `sh:minCount`, OWL `owl:minCardinality`; the upper bound is [[has_cardinality_max]]. 

Read by `bse fields-lint` (ByteSafeEdit plan `fields-dv-flat`, decision F117). 
