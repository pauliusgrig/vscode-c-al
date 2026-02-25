# Change Log

## 0.0.16
- Added double-quoted field/identifier reference highlighting (`"Ship-to Post Code"`, `"Location Code"`, etc.) as `variable.other.readwrite.c-al`

## 0.0.15
- Added `PROCEDURE` to control flow keywords
- Added procedure attribute pattern for `[Integration]`, `[External]`, `[Business]`, `[EventSubscriber]`, `[IntegrationEvent]`, etc. as `storage.modifier.c-al`

## 0.0.14
- Fixed apostrophes inside CaptionML values (e.g. `[ENU=Seller's VAT...]`) breaking syntax into string tokens
- Added `string.unquoted.caption.c-al` pattern to match `[ENU=...;SVE=...]` bracket values as a unit

## 0.0.13
- Removed hardcoded `configurationDefaults` token colors — themes now apply their own colors for all scopes, ensuring readability on both dark and light themes

## 0.0.12
- Added `configurationDefaults` with bundled token colors so scopes are visible regardless of active theme

## 0.0.11
- Merged features from `cal.tmLanguage.json` into `c-al.tmLanguage.json`:
  - Block comments `/* ... */`
  - Double-quoted strings
  - `OBJECT`, `PROPERTIES`, `FIELDS`, `CODE` section patterns
  - `PROCEDURE` / `LOCAL PROCEDURE` declaration patterns
  - Object type keywords: `Table`, `Report`, `XMLport`, `MenuSuite`
- Added Node.js keyword import script (`update-keywords.js`) for `Book1.txt` TSV
- Added all built-in functions, properties, triggers, datatypes from keyword list
- Fixed missing `#builtin_datatypes` and `#builtin_triggers` includes in top-level patterns
- Switched to theme-compatible scope names: `storage.type.c-al`, `support.function.c-al`, `support.constant.c-al`, `variable.language.c-al`
- Fix issue [#4](https://github.com/zodiacfireworks/vscode-c-al/issues/4)
- Added more sample files

### 0.0.11 (original)
- Fix issue [#4](https://github.com/zodiacfireworks/vscode-c-al/issues/4)
- Added more sample files

### 0.0.10
- Corrections in `string.quoted.single.c-al` by [@codeunitone](https://github.com/codeunitone)
- Minor updates to builtin functions and datatypes patterns

## 0.0.9
- Corrections in support for operators

## 0.0.8
- Added support for language variables

## 0.0.7
- Added icon and theme for vs code marketplace

## 0.0.6
- Added support for BigIntegers, integers, decimal and datetime type
- Added builtin functions and data types
- Added arithmetic and logic operator

## 0.0.5
- Catch single lines commnets with double slash (//)

## 0.0.4
- I cant remember what I did here :/

## 0.0.3
- Complete list of control statments keyworks for C/AL in Dynamics NAV 2016
- Sample codes to test syntaxhigligth

## 0.0.2
- Update package.json
- Added github repository

## 0.0.1
- Nothing, I only starts this package
