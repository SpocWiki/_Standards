Columns of Table:

|Column	|Scale|Unit	|Type	|Options	|Description	|
|-	|   -:|-	|-	|-	|-	|
|Box	|     |	|x	|	|checkbox, [ ] or [x]	|
|Date	|     |	|date	|	|ISO date	|
|Int	|     |pcs	|int	|	|whole number	|
|Float	|     |ms	|float	|2	|decimal number, 2 decimals	|
|Currency	| 1000|	|currency	|EUR	|amount in k EUR	|
|Percentage	|     |	|%	|	|percent, 60 shows as 60%	|
|Timespan	|     |	|time	|	|h:mm:ss	|
|Select	|     |	|select	|Todo, Doing, Done	|one of the options	|
|Combo	|     |	|combo	|	|a value already in the column or a new one	|
|Json	|     |	|json	|	|a JSON value, quotes around strings optional	|
|Object	|     |	|object	|	|key: value pairs, braces optional	|
|List	|     |	|list;float	|	|floats separated by ;, brackets optional	|
|Text	|     |	|text	|	|free text	|

|Box	|Date	|Int|  Float|Currency|Percentage|Timespan|Select	|Combo	|Json	|Object	|List	|Text	|
|-	|-	| -:|     -:|      -:|        -:|      -:|-	|-	|-	|-	|-	|-	|
|-	|__f:1	|  -|__s:5>0|       -|         -|       -|__h:Done	|-	|-	|-	|-	|-	|
|[ ]	|2026-12-04	| 42|    1.5|     4.2|        60| 1:30:00|Todo	|Berlin	|{tags: [a, b]}	|city: Berlin, n: 2	|1.5; 2	|abc	|
