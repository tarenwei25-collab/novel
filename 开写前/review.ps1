param(
  [Parameter(Mandatory=$true)][string]$Path,
  [string]$Hook = ''
)
if(-not (Test-Path -LiteralPath $Path)){ 'FILE_NOT_FOUND'; exit 1 }
$t = [System.IO.File]::ReadAllText($Path, (New-Object System.Text.UTF8Encoding($false)))
$han = ([regex]::Matches($t,'[\u4e00-\u9fff]')).Count
$issues = @()
"hanzi: $han"
if($Hook){
  $tail = ($t -split "`r?`n") | Where-Object {$_ -match '\S'} | Select-Object -Last 6
  if(($tail -join ' ').Contains($Hook)){ "hook[OK]: $Hook" } else { $issues += "hook-missing: $Hook" }
}
$sents = [regex]::Matches($t,'[\u4e00-\u9fff，。！？、；：]{10,}') | ForEach-Object { $_.Value }
$dups = $sents | Group-Object | Where-Object { $_.Count -ge 2 -and $_.Name.Length -ge 10 }
if($dups){ $dups | ForEach-Object { $issues += "dup x$($_.Count): $($_.Name)" } }
$weak = @('只是冷','只是平静','她没哭','她没叫','安静','缓缓','轻得','冷得','退潮','底片','像一场','慢慢地','轻轻地','仿佛','宛如')
$hits = foreach($w in $weak){ $n=([regex]::Matches($t,[regex]::Escape($w))).Count; if($n -gt 0){"$w`x$n"} }
"weak: $(if($hits){$hits -join ' '}else{'none'})"
"dialog: $(([regex]::Matches($t,'“[^”]*”')).Count)"
$paras = $t -split "`r?`n`r?`n" | Where-Object {$_ -match '\S'}
$long = $paras | Where-Object { ([regex]::Matches($_,'[\u4e00-\u9fff]')).Count -gt 220 }
if($long){ $issues += "long-para: $($long.Count)" }
if($issues){ "problems: " + ($issues -join ' | ') } else { "problems: none" }