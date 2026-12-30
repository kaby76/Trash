grammar DirectLeftExpr;

start : expr EOF ;
expr : expr '+' INT | expr '-' INT | INT ;

INT : [0-9]+ ;
WS : [ \t\r\n]+ -> skip ;
