$config = "C:\iiq-project\config"
$utf8 = New-Object System.Text.UTF8Encoding($false)

foreach ($file in Get-ChildItem $config -Filter *.xml -File) {
    $doc = New-Object System.Xml.XmlDocument
    $doc.XmlResolver = $null          # don't look for sailpoint.dtd
    $doc.PreserveWhitespace = $true   # keep rule code formatting
    $doc.Load($file.FullName)

    if ($doc.DocumentElement.Name -ne "sailpoint") { continue }

    $count = 0
    foreach ($node in $doc.DocumentElement.ChildNodes) {
        if ($node.NodeType -ne "Element") { continue }

        $type = $node.LocalName
        $name = $node.GetAttribute("name")
        if (-not $name) { $name = $type }
        $name = $name -replace '[\\/:*?"<>|]', '_'

        $folder = Join-Path $config $type
        New-Item -ItemType Directory -Force -Path $folder | Out-Null

        $path = Join-Path $folder "$name.xml"
        $i = 2
        while (Test-Path -LiteralPath $path) {
            $path = Join-Path $folder "$name ($i).xml"
            $i++
        }

        $text = "<?xml version='1.0' encoding='UTF-8'?>`r`n" +
                "<!DOCTYPE $type PUBLIC `"sailpoint.dtd`" `"sailpoint.dtd`">`r`n" +
                $node.OuterXml + "`r`n"
        [System.IO.File]::WriteAllText($path, $text, $utf8)
        $count++
    }
    Write-Host "$($file.Name): $count objects"
}
