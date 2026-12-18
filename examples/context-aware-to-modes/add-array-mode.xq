(: Decaf-specific conversion from parser-directed token selection to an
   explicit lexer mode. Split the combined grammar before applying this query.
   A bracket starts an array-size slot, so only that slot needs INT_LITERAL. :)
let $grammar := /grammarSpec
let $rules := $grammar/rules
let $square := $rules/ruleSpec/lexerRuleSpec[TOKEN_REF/text() = 'LSQUARE']
let $decimal := $rules/ruleSpec/lexerRuleSpec[TOKEN_REF/text() = 'DECIMAL_LITERAL']
let $integer := $rules/ruleSpec/lexerRuleSpec[TOKEN_REF/text() = 'INT_LITERAL']
let $right := $rules/ruleSpec/lexerRuleSpec[TOKEN_REF/text() = 'RSQUARE']
return
  if (fn:count($grammar) != 1 or
      fn:string($grammar/grammarDecl/identifier/*[1]) != 'DecafLexer' or
      fn:count($square) != 1 or fn:count($decimal) != 1 or
      fn:count($integer) != 1 or fn:count($right) != 1 or
      fn:exists($grammar/modeSpec))
    then fn:error((), 'Expected the split, unmodified DecafLexer grammar')
    else (
      replace value of node $square with "&#10;LSQUARE : '[' -> pushMode(ARRAY_SIZE) ;&#10;",
      insert node element modeSpec {
        "&#10;mode ARRAY_SIZE;&#10;",
        "ARRAY_INT_LITERAL : DIGIT+ -> type(INT_LITERAL) ;&#10;",
        "ARRAY_RSQUARE : ']' -> type(RSQUARE), popMode ;&#10;",
        "ARRAY_WS : [ \t\r\n]+ -> skip ;&#10;"
      } as last into $grammar
    )
