grammar Nullable;

start : required optional viaChain EOF ;
required : 'r' ;
optional : ('o' required)? ;
zeroOrMore : required* ;
oneOrMore : required+ ;
groupStar : (required 'x')* ;
groupPlus : (emptyRule)+ ;
groupRequiredPlus : (required 'x')+ ;
emptyRule : ;
emptyBranch : 'x' | ;
viaBase : emptyRule ;
viaChain : viaBase ;
nullablePlus : viaBase+ ;
groupNullable : (required? viaChain) ;
guardedA : 'a' guardedB | 'a' ;
guardedB : 'b' guardedA | 'b' ;
explicitTerminal : ID ;
predicateOnly : {true}? ;
unreachable : 'u' ;

ID : [a-z]+ ;
WS : [ \t\r\n]+ -> skip ;