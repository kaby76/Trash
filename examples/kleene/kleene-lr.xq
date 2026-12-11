(: kleene-lr.xq
   Transform safe directly left-recursive parser rules into repetition.

   Pattern:   a : a SUFFIX | BASE ;
   Result:    a : ( BASE ) ( SUFFIX )* ;

   Pattern:   a : a? SUFFIX ;
   Result:    a : ( SUFFIX )+ ;

   Reconstruction: each top-level `element` child of `alternative` wraps a
   single atom (token or rule ref).  Its string-value gives the token text;
   joining those with a space gives correct ANTLR4 syntax.
:)
for $rule in //parserRuleSpec[
    RULE_REF/text() = ruleBlock/ruleAltList/labeledAlt/alternative
                          /*[name()="element"][1]/atom/ruleref/*[1]/text()
    and not(
        ruleBlock/ruleAltList/labeledAlt/alternative
            /*[name()="element"][position() > 1]/atom/ruleref/*[1]/text() = RULE_REF/text()
    )
]
let $name     := string($rule/RULE_REF/text())
let $alts     := $rule/ruleBlock/ruleAltList/labeledAlt/alternative
let $lrAlts   := $alts[*[name()="element"][1]/atom/ruleref/*[1]/text() = $name]
let $baseAlts := $alts[not(*[name()="element"][1]/atom/ruleref/*[1]/text() = $name)]
let $suffixed := $lrAlts[*[name()="element"][1]/ebnfSuffix]
let $optional := $suffixed[*[name()="element"][1]/ebnfSuffix/QUESTION]
where (count($baseAlts) > 0 and count($suffixed) = 0
       and count($baseAlts[*[name()="element"]]) = count($baseAlts))
   or (count($alts) = 1 and count($lrAlts) = 1
       and count($optional) = 1 and count($baseAlts) = 0)
let $suffixes := for $a in $lrAlts
                 return string-join(
                     for $e in $a/*[name()="element"][position() > 1]
                     return normalize-space(string($e)),
                     ' ')
let $bases    := for $a in $baseAlts
                 return string-join(
                     for $e in $a/*[name()="element"]
                     return normalize-space(string($e)),
                     ' ')
let $new      := if (count($baseAlts) = 0)
                 then concat('( ', string-join($suffixes, ' | '), ' )+')
                 else concat(
                     '( ', string-join($bases, ' | '), ' ) ',
                     '( ', string-join($suffixes, ' | '), ' )*')
return replace value of node $rule/ruleBlock with $new
