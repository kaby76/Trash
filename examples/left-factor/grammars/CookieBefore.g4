grammar CookieBefore;

document : avPair* EOF ;
avPair : TOKEN '=' TOKEN ';' | TOKEN ';' ;

TOKEN : [a-zA-Z]+ ;
WS : [ \t\r\n]+ -> skip ;
