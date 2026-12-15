string-join(
  for $rule in //lexerRuleSpec[
    lexerRuleBlock/lexerAltList/lexerAlt/lexerElements/
      lexerElement[1][actionBlock and QUESTION]
  ]
  return string($rule/TOKEN_REF),
  ','
)
