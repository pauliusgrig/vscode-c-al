Glad it's working! The key was switching to `storage.type` and `support.function` scopes that themes actually target. 

If you want to tweak further, here's what maps where now:

| Color | Scope | Covers |
|---|---|---|
| Blue | `keyword.control.flow.c-al` | `BEGIN`, `END`, `IF`, `THEN`, etc. |
| Teal | `storage.type.c-al` | `Record`, `Integer`, `Decimal`, `Boolean`, etc. |
| Yellow/green | `support.function.c-al` | `TESTFIELD`, `CALCFIELDS`, `VALIDATE`, etc. |
| Orange | `entity.name.function.c-al` | `OnBefore*`, `OnAfter*` triggers |

Whenever you update Book1.txt, just run `node update-keywords.js` then `npx vsce package` + `code --install-extension vscode-c-al-0.0.11.vsix --force` + reload window.