param($f)
$e=$null;$t=$null
[void][System.Management.Automation.Language.Parser]::ParseFile($f,[ref]$t,[ref]$e)
"errors: $($e.Count)"; $e | select -First 10 | % { "$($_.Extent.StartLineNumber): $($_.Message)" }
