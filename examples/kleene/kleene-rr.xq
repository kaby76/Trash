(: kleene-rr.xq
   Transform safe directly right-recursive parser rules into repetition.

   Pattern:   b : PREFIX b | BASE ;
   Result:    b : ( PREFIX )* ( BASE ) ;

   Pattern:   b : PREFIX b? ;
   Result:    b : ( PREFIX )+ ;

   Reconstruction: each top-level `element` child of `alternative` wraps a
   single atom (token or rule ref).  Its string-value gives the token text;
   joining those with a space gives correct ANTLR4 syntax.
:)
for $rule in //parserRuleSpec[
    RULE_REF/text() = ruleBlock/ruleAltList/labeledAlt/alternative
                          /*[name()="element"][last()]/atom/ruleref/*[1]/text()
    and not(
        ruleBlock/ruleAltList/labeledAlt/alternative
            /*[name()="element"][position() < last()]/atom/ruleref/*[1]/text() = RULE_REF/text()
    )
]
let $name     := string($rule/RULE_REF/text())
let $alts     := $rule/ruleBlock/ruleAltList/labeledAlt/alternative
let $rrAlts   := $alts[*[name()="element"][last()]/atom/ruleref/*[1]/text() = $name]
let $baseAlts := $alts[not(*[name()="element"][last()]/atom/ruleref/*[1]/text() = $name)]
let $suffixed := $rrAlts[*[name()="element"][last()]/ebnfSuffix]
let $optional := $suffixed[*[name()="element"][last()]/ebnfSuffix/QUESTION]
where (count($baseAlts) > 0 and count($suffixed) = 0
       and count($baseAlts[*[name()="element"]]) = count($baseAlts))
   or (count($alts) = 1 and count($rrAlts) = 1
       and count($optional) = 1 and count($baseAlts) = 0)
let $prefixes := for $a in $rrAlts
                 return string-join(
                     for $e in $a/*[name()="element"][position() < last()]
                     return normalize-space(string($e)),
                     ' ')
let $bases    := for $a in $baseAlts
                 return string-join(
                     for $e in $a/*[name()="element"]
                     return normalize-space(string($e)),
                     ' ')
let $new      := if (count($baseAlts) = 0)
                 then concat('( ', string-join($prefixes, ' | '), ' )+')
                 else concat(
                     '( ', string-join($prefixes, ' | '), ' )* ',
                     '( ', string-join($bases, ' | '), ' )')
return replace value of node $rule/ruleBlock with $new
