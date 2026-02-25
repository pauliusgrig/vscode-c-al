// update-keywords.js
// Reads Book1.txt (tab-separated: "Reserved word\tType")
// and updates syntaxes/c-al.tmLanguage.json in-place.
//
// Usage:  node update-keywords.js

'use strict';

const fs   = require('fs');
const path = require('path');

const KEYWORDS_FILE = path.join(__dirname, 'Book1.txt');
const GRAMMAR_FILE  = path.join(__dirname, 'syntaxes', 'c-al.tmLanguage.json');

// ---------------------------------------------------------------------------
// 1. Parse Book1.txt
//    Format: header line, then "Word\tType" rows.
//    A word can appear multiple times with different types ("Function, Property").
// ---------------------------------------------------------------------------
const groups = {
    keyword  : new Set(),
    function : new Set(),
    datatype : new Set(),
    property : new Set(),
    operator : new Set(),
    sysvar   : new Set(),
    trigger  : new Set(),
    object   : new Set(),
};

const lines = fs.readFileSync(KEYWORDS_FILE, 'utf8').split(/\r?\n/);

for (let i = 1; i < lines.length; i++) {          // skip header row
    const line = lines[i].trim();
    if (!line) continue;

    const tab = line.indexOf('\t');
    if (tab === -1) continue;

    const word  = line.substring(0, tab).trim();
    const types = line.substring(tab + 1).trim().split(',').map(t => t.trim().toLowerCase());

    for (const t of types) {
        switch (t) {
            case 'keyword':         groups.keyword.add(word);   break;
            case 'function':
            case 'functions':       groups.function.add(word);  break;
            case 'data type':       groups.datatype.add(word);  break;
            case 'property':        groups.property.add(word);  break;
            case 'operator':        groups.operator.add(word);  break;
            case 'system variable': groups.sysvar.add(word);    break;
            case 'trigger':         groups.trigger.add(word);   break;
            case 'object':          groups.object.add(word);    break;
        }
    }
}

// Separate operator buckets — these stay in their own dedicated patterns.
// They must NOT appear in the keyword flow pattern.
const LOGICAL_OPS = new Set(['AND', 'IN', 'NOT', 'OR', 'XOR']);
const ARITH_OPS   = new Set(['DIV', 'MOD']);

for (const op of [...LOGICAL_OPS, ...ARITH_OPS]) {
    groups.keyword.delete(op);
    groups.function.delete(op);
    groups.operator.delete(op);  // operators are handled via their own fixed patterns
}

// ---------------------------------------------------------------------------
// 2. Build a case-insensitive word-boundary alternation pattern.
//    Producing e.g.  \b(?i:(Abs|Action|...))\\b
//    JSON.stringify will correctly escape the backslashes back to \\b in JSON.
// ---------------------------------------------------------------------------
function altPattern(words) {
    const sorted = [...words].sort((a, b) =>
        a.localeCompare(b, 'en', { sensitivity: 'base' }) || a.localeCompare(b)
    );
    return `\\b(?i:(${sorted.join('|')}))\\b`;
}

// Fixed patterns that don't come from Book1.txt
function altPatternFixed(words) {
    return `\\b(${[...words].sort().join('|')})\\b`;
}

// ---------------------------------------------------------------------------
// 3. Load grammar
// ---------------------------------------------------------------------------
const grammar = JSON.parse(fs.readFileSync(GRAMMAR_FILE, 'utf8'));

// ---------------------------------------------------------------------------
// 4. Update repository entries (each has a single "match" property)
// ---------------------------------------------------------------------------
const repo = grammar.repository;

repo.builtin_datatypes.match  = altPattern(groups.datatype);
repo.builtin_functions.match  = altPattern(groups.function);
repo.builtin_properties.match = altPattern(groups.property);
repo.builtin_variables.match  = altPattern(groups.sysvar);
repo.language_variables.match = altPattern(groups.sysvar);
repo.builtin_triggers.match   = altPattern(groups.trigger);
repo.builtin_objects.match    = altPattern(groups.object);

// ---------------------------------------------------------------------------
// 5. Update patterns[] entries — find by exact "name" value
// ---------------------------------------------------------------------------
function findPattern(name) {
    const p = grammar.patterns.find(p => p.name === name);
    if (!p) console.warn(`WARNING: pattern "${name}" not found in patterns[]`);
    return p;
}

const flowPat    = findPattern('keyword.control.flow.c-al');
const logicalPat = findPattern('keyword.operator.logical.c-al');
const otherPat   = findPattern('keyword.other.c-al');

if (flowPat)    flowPat.match    = altPattern(groups.keyword);
if (logicalPat) logicalPat.match = altPatternFixed(LOGICAL_OPS);
if (otherPat)   otherPat.match   = altPatternFixed(ARITH_OPS);

// ---------------------------------------------------------------------------
// 6. Write result — JSON.stringify has lossless \\b round-trip, unlike PS
// ---------------------------------------------------------------------------
fs.writeFileSync(GRAMMAR_FILE, JSON.stringify(grammar, null, 4), 'utf8');
console.log('Done. Updated:', GRAMMAR_FILE);

console.log('\nCounts:');
console.log(`  Keywords:         ${groups.keyword.size}`);
console.log(`  Functions:        ${groups.function.size}`);
console.log(`  Data types:       ${groups.datatype.size}`);
console.log(`  Properties:       ${groups.property.size}`);
console.log(`  System variables: ${groups.sysvar.size}`);
console.log(`  Triggers:         ${groups.trigger.size}`);
console.log(`  Objects:          ${groups.object.size}`);
console.log(`  Logical ops:      ${LOGICAL_OPS.size} (AND/IN/NOT/OR/XOR)`);
console.log(`  Arith ops:        ${ARITH_OPS.size} (DIV/MOD)`);
