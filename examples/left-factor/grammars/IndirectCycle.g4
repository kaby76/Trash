grammar IndirectCycle;

start : block EOF ;
block : '{' item '}' | '{' '}' ;
item : ID block? ;

ID : [a-zA-Z]+ ;
WS : [ \t\r\n]+ -> skip ;
