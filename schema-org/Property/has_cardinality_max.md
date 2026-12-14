---
aliases:
  - cardinality_max
  - max_count
  - maxCount
  - sh:maxCount
  - owl:maxCardinality
  - has cardinality max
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
dv_has_key_path: has_/cardinality_/max
dv_has_cardinality_max: 1
dv_has_cardinality_min: 0
---

# [[has_cardinality_max]] 

has_key_path = `=this.dv_has_key_path` 
has_cardinality_max = `=this.dv_has_cardinality_max` 

How many values a property or relation may hold in 1 note: 
`1` a unique value, written as a scalar; `n` a list without bound; a number a list up to that many items. 
A property without it counts as `n`. 
This note describes itself: a property has 1 maximum, so its own `dv_has_cardinality_max` is `1`. 

Standards: SHACL `sh:maxCount`, OWL `owl:maxCardinality`; 
the lower bound is [[has_cardinality_min]]. 

Read by `bse fields-lint` (`TOO-MANY`, `NO-CARDINALITY`) and `bse fields-normalize` (ByteSafeEdit plan `fields-dv-flat`, decision F109). 
