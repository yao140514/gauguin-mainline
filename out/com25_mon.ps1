param([int]$Secs = 80, [string]$OutFile = "C:\Users\yao14\Documents\Trae-CN\temp_20261204_01\out\com25_mon.txt")
$sp = [System.IO.Ports.SerialPort]::new()
$sp.PortName = 'COM25'
$sp.BaudRate = 115200
$sp.Parity = [System.IO.Ports.Parity]::None
$sp.DataBits = 8
$sp.StopBits = [System.IO.Ports.StopBits]::One
$sp.ReadTimeout = 100
$out = ""
try {
    $sp.Open()
    $deadline = (Get-Date).AddSeconds($Secs)
    while ((Get-Date) -lt $deadline) {
        try { $out += $sp.ReadExisting() } catch {}
        Start-Sleep -Milliseconds 80
    }
} catch {
    $out += "`n[EXC] $($_.Exception.Message)`n"
}
try { $sp.Close() } catch {}
Set-Content -Path $OutFile -Value $out -Encoding utf8
Write-Output ("CAPTURED_LEN=" + $out.Length)
