---
aliases:
  - key_path
  - key-path
  - keyPath
  - has key path
confidential: public
cssclasses:
  - Predicate
  - Text
tags:
  - class/Property
  - schema-org/Property/Text
type: Pred_Text
dv_has_domain: "[[../Property|Property]]"
dv_has_range: "[[../Class/is_a_/Data_Type/Text|Text]]"
dv_has_key_path: has_/key_path
dv_has_cardinality_max: 1
dv_has_cardinality_min: 1
---

# [[has_key_path]] 

has_key_path = `=this.dv_has_key_path` 
has_cardinality_max = `=this.dv_has_cardinality_max` 

The tag path of a property or relation, `has_/location_/address_/street`: 
each `/` marks a level of the nested front matter copy (`dv_has_:` > `location_:` > `address_:` > `street:`), 
and the path without `/` is the flat key and the name of the property's note (`has_location_address_street`). 
This note describes itself: its own path is `has_/key_path`, and a property has 1 path. 

Read by `bse fields-lint` and `bse fields-normalize` (ByteSafeEdit plan `fields-dv-flat`, decision F103) 
and by the Templater suggester `_Templates/Field.md`. 
