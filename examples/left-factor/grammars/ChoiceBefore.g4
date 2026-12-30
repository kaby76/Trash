grammar ChoiceBefore;

document : command* EOF ;
command : 'write' STRING ';' | 'write' ID ';' ;

STRING : '"' [a-zA-Z]+ '"' ;
ID : [a-zA-Z]+ ;
WS : [ \t\r\n]+ -> skip ;
