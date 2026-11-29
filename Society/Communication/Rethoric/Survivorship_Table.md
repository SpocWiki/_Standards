---
aliases:
  - life table
  - mortality table
  - actuarial table
has_id_wikidata: Q632184
---

# [[Survivorship_Table]] 

#is_/same_as :: [[WD~Survivorship_Table,632184]] 

Yes. The continuous representation is a **life table**, also called a _survivorship table_ or _actuarial life table_.

Instead of selecting a few starting ages, it describes life expectancy for every age \(x\).

### **Mathematical continuous form**

Let:
- \(S(x)\) = probability of surviving from birth to age \(x\).
- \(e(x)\) = remaining life expectancy at age \(x\).

Then:
$\LARGE{e(x)=\frac{1}{S(x)}\int_x^\infty S(t)\,dt}$

And the expected age at death, conditional on reaching age \(x\), is:
$\LARGE{E[T\mid T\geq x]=x+e(x)}$

This is the continuous equivalent of your table.

**One important distinction:** The expected age at death does 
***not* necessarily increase continuously with starting age**. 
Its development depends on the age-specific mortality rates.

For empirical data, you can obtain this representation from the Human Mortality Database: 
[Mortality.org](https://www.mortality.org/?utm_source=chatgpt.com). 
It provides age-specific mortality and life-table data for many countries and historical periods.

## #has_/text_of_/abstract  

> In actuarial science and demography, a **life table** (also called a mortality table or actuarial table) 
> is a table which shows, for each age, the probability 
> that a person of that age will die before their next birthday ("probability of death"). 
> 
> In other words, it represents the survivorship of people from a certain population. 
> They can also be explained as a long-term mathematical way to measure a population's longevity. 
> Tables have been created by demographers including 
> John Graunt, Lowell Reed, Margaret Merrell, Nathan Keyfitz, and Thomas N. E. Greville.
> 
> There are two types of life tables used in actuarial science. 
> The period life table represents mortality rates during a specific time period for a certain population. 
> A cohort life table, often referred to as a generation life table, 
> is used to represent the overall mortality rates of a certain population's entire lifetime. 
> 
> They must have had to be born during the same specific time interval. 
> A cohort life table is more frequently used because it is able to make a prediction of any expected changes in the mortality rates of a population in the future. This type of table also analyzes patterns in mortality rates that can be observed over time. Both of these types of life tables are created based on an actual population from the present, as well as an educated prediction of the experience of a population in the near future. In order to find the true life expectancy average, 100 years would need to pass and by then finding that data would be of no use as healthcare is continually advancing.
> 
> Other life tables in historical demography may be based on historical records, although these often undercount infants and understate infant mortality, on comparison with other regions with better records, and on mathematical adjustments for varying mortality levels and life expectancies at birth.
> 
> From this starting point, a number of inferences can be derived.
> 
> 
> 
> The probability of surviving any particular year of age
> 
> The remaining life expectancy for people at different ages
> 
> Life tables are also used extensively in biology and epidemiology. An area that uses this tool is Social Security. It examines the mortality rates of all the people who have Social Security to decide which actions to take.
> 
> The concept is also of importance in product life cycle management.
> 
> All mortality tables are specific to environmental and life circumstances, and are used to probabilistically determine expected maximum age within those environmental conditions.
>
> [Wikipedia](https://en.wikipedia.org/wiki/Life%20table)  


