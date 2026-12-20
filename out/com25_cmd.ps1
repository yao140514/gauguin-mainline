param([string]$Cmd = "", [int]$WaitMs = 3000)
$sp = [System.IO.Ports.SerialPort]::new()
$sp.PortName = 'COM25'
$sp.BaudRate = 115200
$sp.Parity = [System.IO.Ports.Parity]::None
$sp.DataBits = 8
$sp.StopBits = [System.IO.Ports.StopBits]::One
$sp.ReadTimeout = 200
try {
  $sp.Open()
  Start-Sleep -Milliseconds 150
  $pre = $sp.ReadExisting()
  if ($Cmd -ne "") {
    $sp.Write($Cmd + "`r")
  }
  $out = ""
  $deadline = (Get-Date).AddMilliseconds($WaitMs)
  while ((Get-Date) -lt $deadline) {
    try { $out += $sp.ReadExisting() } catch {}
    Start-Sleep -Milliseconds 80
  }
  $sp.Close()
  "===PRE==="
  $pre
  "===OUT==="
  $out
} catch {
  "COM25_ERROR: $($_.Exception.Message)"
}
