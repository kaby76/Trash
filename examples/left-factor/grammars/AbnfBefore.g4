grammar AbnfBefore;

document : rule_* EOF ;
rule_ : ID '=' ID NEWLINE | ID '=/' ID NEWLINE ;

ID : [a-zA-Z]+ ;
NEWLINE : '\r'? '\n' ;
WS : [ \t]+ -> skip ;
