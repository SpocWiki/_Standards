---
aliases:
  - property
  - Property
  - is_a_property
  - rdf:Property
  - schema:Property
  - Quantity[Properties](property)~Property
  - owl~ObjectProperty
  - itemprop
  - ""
confidential: public
cssclasses:
  - Type
draft: false
equivalent_class: http://www.w3.org/1999/02/22-rdf-syntax-ns#Property
expiryDate: ""
has_time_started: 2023-10-03
isDeleted: false
isReadOnly: false
keywords:
  - property
lang: en
layout: ""
license: CC BY-SA 4.0
linkTitle: is_a_property Class
publish: true
publishDate: ""
tags:
  - schema-org/Class
  - schema-org/Property
title: is_a_property Class
type: Property
dv_has_parent_property: rdf:Property
dv_has_range: "[[Class/is_a_/Data_Type|Data_Type]]"
dv_has_domain: "[[Class/Thing|Thing]]"
dv_is_:
  part_of: https://meta.schema.org
  parent_: 
    class: "[[Class/is_a_/Intangible|Intangible]]"
  same_as:
    - "[[/_Standards/schema-org/Property|Property]]"
    - "[[/_public/schema-org/Property.public|Property.public]]"
    - "[[/_internal/schema-org/Property.internal|Property.internal]]"
    - "[[/_protect/schema-org/Property.protect|Property.protect]]"
    - "[[/_private/schema-org/Property.private|Property.private]]"
    - "[[/_personal/schema-org/Property.personal|Property.personal]]"
    - "[[/_secret/schema-org/Property.secret|Property.secret]]"
    - "[[Property]]"
dv_has_:
  properties: "[ additionalType, alternateName, description, disambiguatingDescription, domainIncludes, identifier, image, inverseOf, mainEntityOfPage, name, potentialAction, rangeIncludes, [[Relation/is_same_as|sameAs]], subjectOf, supersededBy, url ] ]"
dv_is_part_of: https://meta.schema.org
dv_has_parent_class: "[[Class/is_a_/Intangible|Intangible]]"
dv_has_properties: "[ additionalType, alternateName, description, disambiguatingDescription, domainIncludes, identifier, image, inverseOf, mainEntityOfPage, name, potentialAction, rangeIncludes, [[Relation/is_same_as|sameAs]], subjectOf, supersededBy, url ] ]"
dv_is_same_as:
  - "[[Property]]"
  - "[[/_public/schema-org/Property.public|Property.public]]"
  - "[[/_internal/schema-org/Property.internal|Property.internal]]"
  - "[[/_protect/schema-org/Property.protect|Property.protect]]"
  - "[[/_private/schema-org/Property.private|Property.private]]"
  - "[[/_personal/schema-org/Property.personal|Property.personal]]"
  - "[[/_secret/schema-org/Property.secret|Property.secret]]"
---

# [[Property]] 

#is_a_/class  
has_range = `=this.dv_has_range` 
has_domain = `=this.dv_has_domain` 

This is the Type of all Properties that map a [[rdfs:Domain]] to an [[rdfs:Range]]. 

#class/Property 

- has_parent_property = `=this.dv_has_parent_property`  

```turtle
owl:ObjectProperty 
```

A [Quantity](Property) connects a Scalar Value to an Entity. 
A [Relation](Relation) connects to another Entity. 
[Property](Property) unifies both and can be considered a String/Text-Quantity. 

The Class/Type of all [Properties](../[Properties](Property) like this: 
#is_a_/property 

is_part_of = `=this.dv_is_part_of` 

[Properties](../Property) are used to indicate attributes and relationships of some Thing; equivalent to rdf:Property.

has_parent_class = `=this.dv_has_parent_class` 

has_properties = `=this.dv_has_properties` 

## Property-Syntax: 
RDFa Lite:
```html
<div vocab="https://schema.org/" typeof="Product">
	<span property="ratingValue">87</span>
</div>
```
Json-LD:
```json-LD
 { "schema:name": "John Doe", }
```

MicroData
```html
<div vocab="https://schema.org/" itemtype="Product">
	<span itemprop="ratingValue">87</span>
</div>
``` 



## Transitive Relation 

| Relation (count per spelling)                                                                                                                                                        | Total | Inverse (count per spelling)                           | Inverse total | Note                                                                                                    |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----: | ------------------------------------------------------ | ------------: | ------------------------------------------------------------------------------------------------------- |
| `is_/same_as` 18944, `dv_is_same_as` 6808, `exact_match` 672, <br>`equivalent_class` 290, `is_/same_as_/en` 34, `is_/same_as_/de` 29, <br>`coextensive_with` 10, `dv_is_/same_as` 10 | 26797 | the same (symmetric)                                   |             - | Equivalences. Probably inflated by the generated twin links (`.public`, `.internal`, ...) in every note |
| `subclass_of` 4549, `dv_has_parent_class` 746, `has_/parent_class` 621                                                                                                               |  5916 | `has_/child_/class` 110, `dv_has_child_class` 82       |           192 | The class hierarchy                                                                                     |
| `part_of` 2293, `is_/part_of` 1374, `dv_is_part_of` 806, `is_part_of` 10                                                                                                             |  4483 | `has_part_s_` 1693, `has_/parts` 25, `dv_has_parts` 12 |          1730 | Holds for containment. Functional parthood can break it                                                 |
| `located_in_the_administrative_territorial_entity` 237, <br>`..._present_day_...` 13                                                                                                 |   250 | `contains_the_administrative_territorial_entity` 242   |           242 | Nesting of territorial units                                                                            |
| `dv_has_parent_property` 151                                                                                                                                                         |   151 | `dv_has_child_property` 56, `has_/child_/property` 13  |            69 | The property hierarchy                                                                                  |
| `is_/better_than` 36                                                                                                                                                                 |    36 | `is_/worse_than` 45                                    |            45 | A strict order, only when both statements use the same criterion                                        |
| `contains` 21                                                                                                                                                                        |    21 | -                                                      |             - | The inverse of containment                                                                              |

### Not transitive themselves, but their chains are

| Relation (count per spelling)                                    | Total | Inverse (count per spelling)                                                       | Inverse total | Chain gives                             |
| ---------------------------------------------------------------- | ----: | ---------------------------------------------------------------------------------- | ------------- | --------------------------------------- |
| `father` 763, `mother` 633, `has_/parent` 59                     |  1455 | `dv_has_child` 896, `child` 695, `has_/child` 122                                  | 1713          | ancestor / descendant                   |
| `has_/next_/item` 306, `followed_by` 270, `dv_has_next_item` 198 |   774 | `follows` 349, `has_/previous_/item` 204, `dv_has_previous_item` 200               | 753           | before / after                          |
| `parent_taxon` 375                                               |   375 | -                                                                                  | -             | higher taxon                            |
| `replaced_by` 84, `superseded_by` 29                             |   113 | `replaces` 300, `supersedes` 84                                                    | 384           | succession                              |
| `parent_organization_or_unit` 34, `parent_organization` 25       |    59 | `child_organization_or_unit` 57, `child_organization_unit` 48, `has_subsidiary` 10 | 115           | parent organization at any level        |
| `parent_astronomical_body` 40                                    |    40 | `child_astronomical_body` 27                                                       | 27            | orbits, at any depth                    |
| `mouth_of_the_watercourse` 27                                    |    27 | `tributary` 28                                                                     | 28            | drains into, at any distance downstream |
| `next_higher_rank` 14                                            |    14 | `next_lower_rank` 18                                                               | 18            | higher / lower rank                     |


| Core relation (spellings) | Count | Core inverse (spellings) | Count | Chain relation | Count | Chain inverse | Count |
|---|---:|---|---:|---|---:|---|---:|
| `father`, `mother`, `has_/parent` | 1455 | `dv_has_child`, `child`, `has_/child` | 1713 | `has_ancestor` (proposed) | - | `has_descendant` (proposed) | - |
| `has_/next_/item`, `followed_by`, `dv_has_next_item` | 774 | `follows`, `has_/previous_/item`, `dv_has_previous_item` | 753 | `is_before` (proposed) | - | `is_after` (proposed) | - |
| `parent_taxon` | 375 | `child_taxon` (proposed) | - | `has_higher_taxon` (proposed) | - | `has_lower_taxon` (proposed) | - |
| `replaced_by`, `superseded_by` | 113 | `replaces`, `supersedes` | 384 | `has_successor` (proposed) | - | `has_predecessor` (proposed) | - |
| `owned_by` | 97 | `owner_of` | 266 | `indirectly_owned_by` (proposed) | - | `indirect_owner_of` (proposed) | - |
| `parent_organization_or_unit`, `parent_organization` | 59 | `child_organization_or_unit`, `child_organization_unit`, `has_subsidiary` | 115 | `has_superior_organization` (proposed) | - | `has_subordinate_organization` (proposed) | - |
| `parent_astronomical_body` | 40 | `child_astronomical_body` | 27 | `is_in_system_of` (proposed) | - | `has_in_system` (proposed) | - |
| `mouth_of_the_watercourse` | 27 | `tributary` | 28 | `drains_into` (proposed) | - | `is_drained_by` (proposed) | - |
| `has_immediate_cause` | 24 | `immediate_cause_of` (Wikidata) | - | `has_cause` | 244 | `has_effect` + `causes` | 357 |
| `next_higher_rank` | 14 | `next_lower_rank` | 18 | `is_higher_rank_than` (proposed) | - | `is_lower_rank_than` (proposed) | - |


I recommend computing the chain relations rather than storing them. Wikidata stores no ancestor property either: a query follows the core relation instead (in SPARQL, a property path such as `wdt:P22+` follows father links to any depth). 
A stored chain relation goes stale with every new core link. 
Storing only the core relation and its inverse is enough, 
and DataviewJS or a C# verb could do the traversal when needed.



### **Debatable**

|Relation (count per spelling)|Total|Inverse|Inverse total|Why|
|---|---|---|---|---|
|`is_a` 1060, `dv_is_a` 526, `dv_is_a_` 2661|4247|-|-|Transitive as a subclass, not as an instance|
|`sibling` 528|528|the same (symmetric)|-|Holds for full siblings. Half-siblings break it|
|`has_effect` 338, `causes` 19|357|`has_cause` 244|244|A weak link in the middle can make the end-to-end claim misleading|
|`based_on` 101|101|-|-|Indirect derivation holds, but it is rarely what a statement means|
|`derived_from_base_unit` 16|16|-|-|The same as `based_on`|

### Not transitive: 

`instance_of` 6950 (incl. `is_/instance_of`), `different_from` 4114 (incl. `is_/different_from` and the `dv_` form), `member_of` 1043 (all 4 spellings), `is_similar_to` 523 (`is_/similar_to` and the `dv_` form), `influenced_by` 404, `shares_border_with` 386, `partially_coincident_with` 325 and `contributing_factor_of` 30.

## Promotes / fosters

| Property                                              |      Count | Direction              | Inverse                              | Inverse count | Note                                                                           |
| ----------------------------------------------------- | ---------: | ---------------------- | ------------------------------------ | ------------: | ------------------------------------------------------------------------------ |
| `has_result_positive` (alias `has_pros`, facilitates) | 117 + 4199 | subject fosters object | `is_result_positive_due_to` (vault)  |             - | Your own property. 117 as `has_/result_/positive`, 4199 as `#has_/Pros`        |
| `influenced_by`                                       |        404 | object fosters subject | `has_influenced` (proposed)          |             - | Intellectual or creative influence. Weak                                       |
| `has_effect` (aliases `causes`, is_cause_for)         |   338 + 19 | subject fosters object | `has_cause` (vault + Wikidata)       |           244 | 19 more as `causes`, inline only. E.g. Industrial_Revolution → economic_growth |
| `has_cause`                                           |        244 | object fosters subject | `has_effect` (vault + Wikidata)      |           338 | Inverse of `has_effect` / `causes`                                             |
| `has_contributing_factor`                             |         39 | object fosters subject | `contributing_factor_of` (Wikidata)  |            30 | Inverse of `contributing_factor_of`                                            |
| `contributing_factor_of`                              |         30 | subject fosters object | `has_contributing_factor` (Wikidata) |            39 | E.g. Traffic → air_pollution                                                   |
| `inspired_by`                                         |         28 | object fosters subject | `has_inspired` (proposed)            |             - | Intellectual or creative influence. Weak                                       |
| `has_immediate_cause`                                 |         24 | object fosters subject | `immediate_cause_of` (Wikidata)      |             - | Direct trigger rather than a background cause                                  |
| `risk_factor`                                         |         18 | object fosters subject | `risk_factor_of` (proposed)          |             - | The object raises the subject's likelihood                                     |

### Inhibits / reduces

| Property                                           |      Count | Direction               | Inverse                                                             | Inverse count | Note                                                                      |
| -------------------------------------------------- | ---------: | ----------------------- | ------------------------------------------------------------------- | ------------: | ------------------------------------------------------------------------- |
| `has_result_negative` (alias `has_cons`, inhibits) | 109 + 4199 | subject inhibits object | `is_result_negative_due_to` (vault)                                 |             - | Your own property. 109 as `has_/result_/negative`, 4199 as `#has_/Cons`   |
| `cause_of_death`                                   |        616 | object ends subject     | `is_cause_of_death_of` (proposed)                                   |             - | The extreme case: elimination rather than reduction                       |
| `drug_or_therapy_used_for_treatment`               |         74 | object reduces subject  | `medical_condition_treated` (Wikidata)                              |            37 | A disease and its treatment                                               |
| `handled_mitigated_or_managed_by`                  |         51 | object reduces subject  | `handles_mitigates_or_manages` (proposed)                           |             - | Generic mitigation, e.g. Endangered_Species                               |
| `possible_treatment`                               |         38 | object reduces subject  | `medical_condition_treated` (uncertain)                             |            37 | Like the row above, but the treatment is only possible                    |
| `medical_condition_treated`                        |         37 | subject reduces object  | `drug_or_therapy_used_for_treatment` (Wikidata)                     |            74 | A drug or therapy acting on a disease                                     |
| `killed_by`                                        |         22 | object ends subject     | `has_killed` (proposed)                                             |             - | The extreme case: elimination rather than reduction                       |
| `has_destroyer`                                    |         18 | object ends subject     | `has_destroyed` (proposed, following `has_creator` / `has_created`) |             - | Not related to `has_time_destroyed` (22) or `has_location_destroyed` (21) |
| `afflicts`                                         |         11 | subject harms object    | `afflicted_by` (proposed)                                           |             - | A disease and the organism or organ it affects                            |



## Confidential Links & Embeds: 

### #is_/same_as :: [[/_Standards/schema-org/Property|Property]] 

### #is_/same_as :: [[/_public/schema-org/Property.public|Property.public]] 

### #is_/same_as :: [[/_internal/schema-org/Property.internal|Property.internal]] 

### #is_/same_as :: [[/_protect/schema-org/Property.protect|Property.protect]] 

### #is_/same_as :: [[/_private/schema-org/Property.private|Property.private]] 

### #is_/same_as :: [[/_personal/schema-org/Property.personal|Property.personal]] 

### #is_/same_as :: [[/_secret/schema-org/Property.secret|Property.secret]] 

