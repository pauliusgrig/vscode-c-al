param(
    [string]$KeywordsFile = "$PSScriptRoot\Book1.txt",
    [string]$GrammarFile  = "$PSScriptRoot\syntaxes\c-al.tmLanguage.json"
)

# ---------------------------------------------------------------------------
# 1. Parse Book1.txt  (tab-separated: "Reserved word<TAB>Type", with header)
# ---------------------------------------------------------------------------
$rows = Get-Content $KeywordsFile | Select-Object -Skip 1 | Where-Object { $_.Trim() -ne "" }

$groups = @{
    Keyword        = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    Function       = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    DataType       = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    Property       = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    Operator       = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    SystemVariable = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    Trigger        = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    Object         = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
}

foreach ($row in $rows) {
    $cols = $row -split "`t", 2
    if ($cols.Count -lt 2) { continue }

    $word = $cols[0].Trim()
    $type = $cols[1].Trim()

    # A single entry can declare multiple types: "Function, Property"
    foreach ($t in ($type -split ',')) {
        switch ($t.Trim()) {
            "Keyword"         { [void]$groups.Keyword.Add($word) }
            "Function"        { [void]$groups.Function.Add($word) }
            "Functions"       { [void]$groups.Function.Add($word) }
            "Data type"       { [void]$groups.DataType.Add($word) }
            "Property"        { [void]$groups.Property.Add($word) }
            "Operator"        { [void]$groups.Operator.Add($word) }
            "System Variable" { [void]$groups.SystemVariable.Add($word) }
            "System variable" { [void]$groups.SystemVariable.Add($word) }
            "Trigger"         { [void]$groups.Trigger.Add($word) }
            "Object"          { [void]$groups.Object.Add($word) }
        }
    }
}

# ---------------------------------------------------------------------------
# 2. Helper – build a \b(A|B|C)\b alternation string for a JSON "match" value
# ---------------------------------------------------------------------------
function Build-AltPattern([System.Collections.Generic.HashSet[string]]$set) {
    $alt = ($set | Sort-Object) -join "|"
    return "\b($alt)\b"
}

# ---------------------------------------------------------------------------
# 3. Load grammar JSON
# ---------------------------------------------------------------------------
$json = Get-Content $GrammarFile -Raw | ConvertFrom-Json

# ---------------------------------------------------------------------------
# 4. Operators: pull out of generic buckets into their dedicated patterns
# ---------------------------------------------------------------------------
$logicalOps = @("AND","IN","NOT","OR","XOR")
$arithOps   = @("DIV","MOD")

foreach ($op in ($logicalOps + $arithOps)) {
    [void]$groups.Keyword.Remove($op)
    [void]$groups.Function.Remove($op)
}

# ---------------------------------------------------------------------------
# 5. Update repository entries
# ---------------------------------------------------------------------------
$json.repository.'builtin_datatypes'.match  = Build-AltPattern $groups.DataType
$json.repository.'builtin_functions'.match  = Build-AltPattern $groups.Function
$json.repository.'builtin_properties'.match = Build-AltPattern $groups.Property
$json.repository.'builtin_variables'.match  = Build-AltPattern $groups.SystemVariable
$json.repository.'language_variables'.match = Build-AltPattern $groups.SystemVariable
$json.repository.'builtin_triggers'.match   = Build-AltPattern $groups.Trigger
$json.repository.'builtin_objects'.match    = Build-AltPattern $groups.Object

# ---------------------------------------------------------------------------
# 6. Update patterns[] entries
# ---------------------------------------------------------------------------

# Flow keywords — also include structural keywords added from cal.tmLanguage
foreach ($extra in @("OBJECT","PROPERTIES","FIELDS","CODE","PROCEDURE","LOCAL PROCEDURE")) {
    [void]$groups.Keyword.Add($extra)
}
$flowPat = $json.patterns | Where-Object { $_.name -eq "keyword.control.flow.c-al" }
if ($flowPat) {
    $flowPat.match = Build-AltPattern $groups.Keyword
} else {
    Write-Warning "Pattern 'keyword.control.flow.c-al' not found"
}

# Logical operators (AND/IN/NOT/OR/XOR)
$logicalSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($op in $logicalOps) { [void]$logicalSet.Add($op) }
$logicalPat = $json.patterns | Where-Object { $_.name -eq "keyword.operator.logical.c-al" }
if ($logicalPat) { $logicalPat.match = Build-AltPattern $logicalSet }

# DIV / MOD
$arithSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($op in $arithOps) { [void]$arithSet.Add($op) }
$otherKwPat = $json.patterns | Where-Object { $_.name -eq "keyword.other.c-al" }
if ($otherKwPat) { $otherKwPat.match = Build-AltPattern $arithSet }

# ---------------------------------------------------------------------------
# 7. Write result
# ---------------------------------------------------------------------------
$json | ConvertTo-Json -Depth 20 | Set-Content $GrammarFile -Encoding UTF8
Write-Host "Done. Updated: $GrammarFile"

Write-Host "`nCounts per category:"
Write-Host "  Keywords        : $($groups.Keyword.Count)"
Write-Host "  Functions       : $($groups.Function.Count)"
Write-Host "  Data types      : $($groups.DataType.Count)"
Write-Host "  Properties      : $($groups.Property.Count)"
Write-Host "  Operators       : $($groups.Operator.Count)"
Write-Host "  System variables: $($groups.SystemVariable.Count)"
Write-Host "  Triggers        : $($groups.Trigger.Count)"
Write-Host "  Objects         : $($groups.Object.Count)"
