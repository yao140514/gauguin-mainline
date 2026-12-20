$ports = [System.IO.Ports.SerialPort]::GetPortNames()
"PORTS: $($ports -join ',')"
if ($ports -contains 'COM25') {
  try {
    $sp = [System.IO.Ports.SerialPort]::new()
    $sp.PortName = 'COM25'
    $sp.BaudRate = 115200
    $sp.Parity = [System.IO.Ports.Parity]::None
    $sp.DataBits = 8
    $sp.StopBits = [System.IO.Ports.StopBits]::One
    $sp.ReadTimeout = 500
    $sp.Open()
    $out = $sp.ReadExisting()
    Start-Sleep -Seconds 1
    $out += $sp.ReadExisting()
    if ($args -contains '-send') {
      $sp.Write("`r")
      Start-Sleep -Seconds 1
      $out += $sp.ReadExisting()
    }
    $sp.Close()
    "READ_BYTES=$($out.Length)"
    $out
  } catch {
    "COM25_ERROR: $($_.Exception.Message)"
  }
} else {
  "COM25_NOT_FOUND"
}
