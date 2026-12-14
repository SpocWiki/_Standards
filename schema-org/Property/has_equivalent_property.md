---
aliases:
  - equivalent_property
  - equivalentProperty
  - owl:equivalentProperty
  - schema:equivalentProperty
  - has equivalent property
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
dv_has_key_path: has_/equivalent_property
dv_has_cardinality_max: n
dv_has_cardinality_min: 0
---

# [[has_equivalent_property]] 

has_key_path = `=this.dv_has_key_path` 
has_cardinality_max = `=this.dv_has_cardinality_max` 
has_equivalent_property = `=this.dv_has_equivalent_property` 

Plain front matter keys that hold the same field as this property, read as 1 field and kept in sync by `bse fields-normalize`: 
[[../Class/is_instance_of|is_instance_of]] names `type`, so `type: City` and `dv_is_instance_of: City` are the same statement. 
A property may have several equivalents, so this note's own maximum is `n`. 

Standards: OWL `owl:equivalentProperty`, schema.org `equivalentProperty`. 
Aliases of a schema note only name the note for lookup; they are no key equivalences. 

Read by `bse fields-lint` and `bse fields-normalize` (ByteSafeEdit plan `fields-dv-flat`, decision F133). 
