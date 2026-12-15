parser grammar WithPredicateParser;
options { tokenVocab=WithPredicateLexer; }

start : {true}? FIRST EOF;
