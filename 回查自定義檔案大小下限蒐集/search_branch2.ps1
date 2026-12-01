$root = $env:SEARCH_ROOT

$startText = $env:SEARCH_START.Trim()
$endText   = $env:SEARCH_END.Trim()

Write-Host "[DEBUG] PowerShell Start Date = $startText"
Write-Host "[DEBUG] PowerShell End Date = $endText"

$culture = [Globalization.CultureInfo]::InvariantCulture

try {
    $start = [datetime]::ParseExact(
        $startText,
        'yyyy-MM-dd',
        $culture
    ).Date

    $end = [datetime]::ParseExact(
        $endText,
        'yyyy-MM-dd',
        $culture
    ).Date
}
catch {
    Write-Host "[ERROR] 日期格式錯誤，必須為 yyyy-MM-dd"
    Write-Host $_.Exception.Message
    exit 1
}

$min = [long]$env:SEARCH_MIN
$max = [long]$env:SEARCH_MAX
$out = $env:SEARCH_OUTPUT

if ($start -gt $end) {
    Write-Host '[ERROR] Start Date cannot be later than End Date.'
    exit 1
}

if ($min -gt $max) {
    Write-Host '[ERROR] Min Size cannot be greater than Max Size.'
    exit 1
}

$writer = [System.IO.StreamWriter]::new(
    $out,
    $false,
    [System.Text.UTF8Encoding]::new($true)
)

$count = 0

try {
    Get-ChildItem -LiteralPath $root -File -Recurse -ErrorAction SilentlyContinue |
    ForEach-Object {

        $file = $_
        $modifyDate = $file.LastWriteTime

        # 第一階段：日期判斷
        if (
            $modifyDate.Date -ge $start -and
            $modifyDate.Date -le $end
        ) {

            # 第二階段：檔案大小判斷
            $size = $file.Length

            if (
                $size -ge $min -and
                $size -le $max
            ) {

                $dateText = $modifyDate.ToString('yyyyMMdd')

                # 日期放最前面，供 sort /R 排序
                $line = '{0}|{1}|{2} bytes' -f $dateText,$file.Name,$size

                $writer.WriteLine($line)

                $count++

                Write-Host ('Matched: {0} | {1} bytes | {2}' -f `
                    $file.FullName,
                    $size,
                    $dateText)
            }
        }
    }
}
finally {
    $writer.Close()
}

Write-Host ''
Write-Host ('Search Completed. Total Matched Files: {0}' -f $count)
