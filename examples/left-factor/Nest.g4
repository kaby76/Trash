grammar Nest;

@parser::members {
    // Stands in for a symbol-table lookup: is this name a function?
    private bool IsFunction() => true;
}

// Both alternatives begin with expr and end with EOF.
stmt
    : expr '=' expr EOF
    | expr EOF
    ;

expr
    : {IsFunction()}? ID '(' args ')'
    | ID '(' args ')'
    | ID '(' args ')' '.' ID
    | ID '(' args ')' '!' ID
    | ID
    | INT
    ;

args : expr (',' expr)* ;

ID  : [a-zA-Z]+ ;
INT : [0-9]+ ;
WS  : [ \t\r\n]+ -> skip ;
