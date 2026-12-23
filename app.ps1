param([Parameter(Mandatory=$true, Position=0)][string] $InputPath)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Test-Number($value) {
    return ($value -is [int] -or $value -is [long] -or $value -is [double] -or $value -is [decimal])
}

function Invoke-Analysis($Payload) {
    if (!$Payload.Contains('categories') -or $Payload.categories -isnot [System.Collections.IList] -or !$Payload.categories.Count) {
        throw 'Provide a nonempty array of categories'
    }
    $covered = $weightedPoints = [decimal]0
    $pending = 0
    $gradedTotal = 0
    $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $results = [System.Collections.Generic.List[object]]::new()
    foreach ($category in $Payload.categories) {
        $name = $category.name
        if (!(Test-Number $category.weight)) { throw 'Weight must be numeric' }
        $weight = [decimal]$category.weight
        if ($name -isnot [string] -or [string]::IsNullOrWhiteSpace($name) -or !$seen.Add($name) -or $weight -le 0 -or $category.scores -isnot [System.Collections.IList]) {
            throw 'Each category needs a unique name, positive weight, and scores array'
        }
        $earned = $possible = [decimal]0
        $graded = 0
        foreach ($score in $category.scores) {
            if ($score -isnot [System.Collections.IList] -or $score.Count -ne 2 -or !(Test-Number $score[1]) -or [decimal]$score[1] -le 0) {
                throw 'A score must contain earned points or null followed by positive possible points'
            }
            if ($null -eq $score[0]) { $pending++; continue }
            if (!(Test-Number $score[0])) { throw 'Earned points must be numeric or null' }
            if ([decimal]$score[0] -lt 0 -or [decimal]$score[0] -gt [decimal]$score[1]) { throw 'Earned points are outside the rubric bounds' }
            $earned += [decimal]$score[0]
            $possible += [decimal]$score[1]
            $graded++
        }
        $percent = $null
        if ($graded) {
            $percent = 100 * $earned / $possible
            $covered += $weight
            $weightedPoints += $percent * $weight
            $gradedTotal += $graded
        }
        $results.Add(@{ name=$name; weight=$weight; graded=$graded; percent=$percent })
    }
    $current = if ($covered -gt 0) { [math]::Round($weightedPoints / $covered, 4) } else { $null }
    @{pendingAssignments=$pending; currentPercent=$current; coveredWeight=$covered; gradedAssignments=$gradedTotal; categories=$results}
}

try {
    $payload = Get-Content -LiteralPath $InputPath -Raw | ConvertFrom-Json -AsHashtable -NoEnumerate
    if ($payload -isnot [System.Collections.IDictionary]) { throw 'Input must be a JSON object' }
    Invoke-Analysis $payload | ConvertTo-Json -Depth 30 -Compress
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 2
}
