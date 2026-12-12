lexer grammar WithPredicateLexer;

FIRST : {true}? 'a';
SECOND : 'b' {true}?;
ACTION_ONLY : 'c' {System.out.println("?");};
NESTED_ONLY : ('x' | {true}? 'y');

mode EXTRA;
IN_MODE : {true}? 'd';
