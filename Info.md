# C/AL Extension Info (v0.0.16)

## Scope map

| Scope | Theme color | Covers |
|---|---|---|
| `keyword.control.flow.c-al` | Blue/purple | `BEGIN`, `END`, `IF`, `THEN`, `ELSE`, `LOCAL`, `PROCEDURE`, `FOR`, `WHILE`, `REPEAT`, `UNTIL`, `CASE`, `EXIT`, `VAR`, `WITH`, `TRUE`, `FALSE`, etc. |
| `keyword.operator.logical.c-al` | Blue/purple | `AND`, `OR`, `NOT`, `IN`, `XOR` |
| `keyword.other.c-al` | Blue/purple | `DIV`, `MOD` |
| `keyword.operator.comparison.c-al` | Default | `<`, `>`, `<>`, `=`, `<=`, `>=` |
| `keyword.operator.arithmetic.c-al` | Default | `+`, `-`, `*`, `/` |
| `keyword.operator.assignment.c-al` | Default | `:=` |
| `storage.type.c-al` | Teal/blue | `Record`, `Integer`, `Decimal`, `Boolean`, `Text`, `Code`, `Date`, `BLOB`, etc. |
| `storage.modifier.c-al` | Blue | `[Integration]`, `[External]`, `[Business]`, `[EventSubscriber]`, etc. |
| `support.function.c-al` | Yellow/gold | All built-in functions (`TESTFIELD`, `CALCFIELDS`, `GET`, `VALIDATE`, ...) and triggers (`OnInitReport`, `OnBeforeInsertRecord`, ...) |
| `support.constant.c-al` | Light blue | Properties (`CaptionML`, `DataItemTable`, `SourceExpr`, `TableRelation`, ...) |
| `variable.language.c-al` | Blue italic | `CurrPage`, `CurrReport`, `Rec`, `xRec`, `RequestOptionsPage` |
| `variable.other.readwrite.c-al` | Light blue | Double-quoted field references: `"Ship-to Post Code"`, `"Location Code"`, etc. |
| `string.quoted.single.c-al` | Red/brown | Single-quoted strings: `'text value'` |
| `string.unquoted.caption.c-al` | Red/brown | CaptionML bracket values: `[ENU=Seller's text;SVE=Text]` |
| `constant.numeric.*.c-al` | Green | Numbers, dates (`0D`), big integers (`100L`), decimals |
| `comment.line.c-al` | Green italic | `// line comments` |

## Rebuild workflow

```bash
# Only needed if Book1.txt keywords changed:
node update-keywords.js

# Always run to package and install:
npx vsce package
code --install-extension vscode-c-al-0.0.16.vsix --force
# Then Ctrl+Shift+P → Developer: Reload Window
```

## Files

| File | Purpose |
|---|---|
| `syntaxes/c-al.tmLanguage.json` | Main grammar — edit scopes/patterns here |
| `update-keywords.js` | Reads `Book1.txt` TSV and updates all keyword lists in the grammar |
| `Book1.txt` | Master keyword source (`Reserved word` + `Type` columns, tab-separated) |
| `package.json` | Extension manifest — bump `version` before each package |