param([int]$WaitMs = 6000, [switch]$CtrlC)
$sp = [System.IO.Ports.SerialPort]::new()
$sp.PortName = 'COM25'
$sp.BaudRate = 115200
$sp.Parity = [System.IO.Ports.Parity]::None
$sp.DataBits = 8
$sp.StopBits = [System.IO.Ports.StopBits]::One
try {
  $sp.Open()
  Start-Sleep -Milliseconds 200
  $out = $sp.ReadExisting()
  if ($CtrlC) {
    $sp.Write([char]3)
    Start-Sleep -Milliseconds 300
    $sp.Write("`n")
  }
  $deadline = (Get-Date).AddMilliseconds($WaitMs)
  while ((Get-Date) -lt $deadline) {
    try { $out += $sp.ReadExisting() } catch {}
    Start-Sleep -Milliseconds 100
  }
  $sp.Close()
  $out
} catch {
  "COM25_ERROR: $($_.Exception.Message)"
}
