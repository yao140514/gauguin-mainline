param([string]$Cmd = "", [int]$WaitMs = 4000, [int]$PromptWaitMs = 20000)
$sp = [System.IO.Ports.SerialPort]::new()
$sp.PortName = 'COM25'
$sp.BaudRate = 115200
$sp.Parity = [System.IO.Ports.Parity]::None
$sp.DataBits = 8
$sp.StopBits = [System.IO.Ports.StopBits]::One
$sp.ReadTimeout = 200
try {
    $sp.Open()
    $pre = ""
    $deadline = (Get-Date).AddMilliseconds($PromptWaitMs)
    while ((Get-Date) -lt $deadline) {
        try { $pre += $sp.ReadExisting() } catch {}
        if ($pre -match 'root@gauguin[^\r\n]*# ') { break }
        Start-Sleep -Milliseconds 100
    }
    Start-Sleep -Milliseconds 250
    if ($Cmd -ne "") { $sp.Write($Cmd + "`r") }
    $out = ""
    $deadline = (Get-Date).AddMilliseconds($WaitMs)
    while ((Get-Date) -lt $deadline) {
        try { $out += $sp.ReadExisting() } catch {}
        Start-Sleep -Milliseconds 80
    }
    try { $sp.Close() } catch {}
    "===PRE==="
    $pre
    "===OUT==="
    $out
} catch {
    "COM25_ERROR: $($_.Exception.Message)"
}
