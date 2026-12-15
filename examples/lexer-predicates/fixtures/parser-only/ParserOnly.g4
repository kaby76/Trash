grammar ParserOnly;

start : {true}? LETTER EOF;
LETTER : 'a' {System.out.println("?");};
