grammar HalsPrimary;

start : primary EOF ;
primary : A | B | C D | pre_primary | pre_primary qualifier ;
pre_primary : E ;
qualifier : F ;

A : 'a' ;
B : 'b' ;
C : 'c' ;
D : 'd' ;
E : 'e' ;
F : 'f' ;
WS : [ \t\r\n]+ -> skip ;
