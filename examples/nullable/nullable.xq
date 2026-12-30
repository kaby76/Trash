(: ------------------------------------------------------------------ :)
(: Alternative lookup                                                 :)
(: ------------------------------------------------------------------ :)

declare function local:alternatives($container) {
    (
        $container/ruleAltList/labeledAlt/alternative,
        $container/altList/alternative
    )
};

(: ------------------------------------------------------------------ :)
(: Nullability                                                         :)
(: ------------------------------------------------------------------ :)

declare function local:elements-nullable(
    $elements,
    $nullable
) {
    if (empty($elements)) then
        true()
    else if (
        local:element-nullable($elements[1], $nullable)
    ) then
        local:elements-nullable(
            subsequence($elements, 2),
            $nullable
        )
    else
        false()
};

declare function local:alternative-nullable(
    $alternative,
    $nullable
) {
    local:elements-nullable(
        $alternative/element,
        $nullable
    )
};

declare function local:any-alternative-nullable(
    $alternatives,
    $nullable
) {
    if (empty($alternatives)) then
        false()
    else if (
        local:alternative-nullable(
            $alternatives[1],
            $nullable
        )
    ) then
        true()
    else
        local:any-alternative-nullable(
            subsequence($alternatives, 2),
            $nullable
        )
};

declare function local:block-nullable(
    $block,
    $nullable
) {
    local:any-alternative-nullable(
        local:alternatives($block),
        $nullable
    )
};

declare function local:element-nullable(
    $element,
    $nullable
) {
    if (
        exists($element/ebnf/blockSuffix/ebnfSuffix/QUESTION)
        or exists($element/ebnf/blockSuffix/ebnfSuffix/STAR)
        or exists($element/ebnfSuffix/QUESTION)
        or exists($element/ebnfSuffix/STAR)
    ) then
        true()
    else if (
        exists($element/labeledElement/ebnfSuffix/QUESTION)
        or exists($element/labeledElement/ebnfSuffix/STAR)
    ) then
        true()
    else if (
        exists($element/atom/ruleref/RULE_REF)
    ) then
        string($element/atom/ruleref/RULE_REF) = $nullable
    else if (
        exists($element/labeledElement/atom/ruleref/RULE_REF)
    ) then
        string(
            $element/labeledElement/atom/ruleref/RULE_REF
        ) = $nullable
    else if (
        exists($element/ebnf/block)
    ) then
        local:block-nullable(
            $element/ebnf/block,
            $nullable
        )
    else if (
        exists($element/labeledElement/block)
    ) then
        local:block-nullable(
            $element/labeledElement/block,
            $nullable
        )
    else if (
        exists($element/actionBlock)
        or exists($element/actionBlock/QUESTION)
    ) then
        true()
    else
        false()
};

declare function local:rule-nullable(
    $rule,
    $nullable
) {
    local:any-alternative-nullable(
        local:alternatives($rule/ruleBlock),
        $nullable
    )
};

declare function local:nullable-step(
    $rules,
    $nullable
) {
    distinct-values(
        (
            $nullable,

            for $rule in $rules
            let $name := string($rule/RULE_REF[1])
            where local:rule-nullable($rule, $nullable)
            return $name
        )
    )
};

declare function local:nullable-fixed-point(
    $rules,
    $nullable
) {
    let $next := local:nullable-step($rules, $nullable)
    return
        if (count($next) = count($nullable)) then
            $next
        else
            local:nullable-fixed-point($rules, $next)
};
(: Report every parser rule, including rules not reachable from any start rule. :)
let $rules := //parserRuleSpec
let $nullable := local:nullable-fixed-point($rules, ())
let $lines :=
    for $name in sort(distinct-values(
        for $rule in $rules
        return string($rule/RULE_REF[1])
    ))
    return concat(
        $name,
        " -> ",
        if ($name = $nullable) then "true" else "false"
    )
return string-join($lines, ";&#10;")