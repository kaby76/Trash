(: Factor two simple parser alternatives that share one leading and one
   trailing atom. If one middle is empty, the other becomes optional.

   Example: stmt : expr '=' expr EOF | expr EOF ;
       =>   stmt : expr ( '=' expr )? EOF ;

   The rule name is supplied as the first positional argument after -q.
   Recursive rules and alternatives with actions, predicates, labels, or
   grouped elements are deliberately left unchanged. This is a focused
   refactoring, not a general grammar equivalence checker.
:)
declare variable $ruleName external;

(: Follow parser-rule references to reject direct and indirect recursion.
   $seen keeps a grammar with unrelated cycles from looping forever. :)
declare function local:reaches-self($name, $current, $rules, $seen) {
  let $refs := $rules[RULE_REF/text() = $current]/ruleBlock//ruleref/RULE_REF/text()
  return if ($refs = $name) then true()
         else exists(
           for $ref in $refs
           let $next := string($ref)
           where not($next = $seen)
           return if (local:reaches-self($name, $next, $rules, ($seen, $next)))
                  then $next else ()
         )
};

for $rule in //parserRuleSpec[RULE_REF/text() = $ruleName]
let $rules := //parserRuleSpec
let $name := string($rule/RULE_REF/text())
let $alts := $rule/ruleBlock/ruleAltList/labeledAlt/alternative
let $first := $alts[1]/*[name() = 'element']
let $second := $alts[2]/*[name() = 'element']
let $first-middle := $first[position() > 1 and position() < last()]
let $second-middle := $second[position() > 1 and position() < last()]
where count($alts) = 2
  and not(local:reaches-self($name, $name, $rules, ($name)))
  and count($rule/ruleBlock/ruleAltList/labeledAlt/POUND) = 0
  and count($first) >= 2
  and count($second) >= 2
  and count($first) = count($first[atom])
  and count($second) = count($second[atom])
  and normalize-space(string($first[1])) = normalize-space(string($second[1]))
  and normalize-space(string($first[last()])) = normalize-space(string($second[last()]))
  and (count($first-middle) > 0 or count($second-middle) > 0)
let $prefix := normalize-space(string($first[1]))
let $suffix := normalize-space(string($first[last()]))
let $middle-a := string-join(for $e in $first-middle return normalize-space(string($e)), ' ')
let $middle-b := string-join(for $e in $second-middle return normalize-space(string($e)), ' ')
let $group := if (count($first-middle) = 0)
              then concat('( ', $middle-b, ' )?')
              else if (count($second-middle) = 0)
              then concat('( ', $middle-a, ' )?')
              else concat('( ', $middle-a, ' | ', $middle-b, ' )')
return replace value of node $rule/ruleBlock with
  concat($prefix, ' ', $group, ' ', $suffix)
