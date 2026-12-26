grammar RecursiveBlock;

start : block EOF ;
block : '{' ID block '}' | '{' '}' ;

ID : [a-zA-Z]+ ;
WS : [ \t\r\n]+ -> skip ;
