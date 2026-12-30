grammar MultiRules;

document : assignment command EOF ;
assignment : ID '=' INT ';' | ID ';' ;
command : 'print' ID ';' | 'print' INT ';' ;
recursive : '{' ID recursive '}' | '{' '}' ;

ID : [a-zA-Z]+ ;
INT : [0-9]+ ;
WS : [ \t\r\n]+ -> skip ;
