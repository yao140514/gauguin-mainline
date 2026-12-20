# 通过 COM25 串口与设备交互：读当前输出，可选发送命令
param(
    [string]$Send = "",
    [int]$WaitMs = 3000
)

$port = New-Object System.IO.Ports.SerialPort("COM25", 115200, "None", 8, "One")
$port.ReadTimeout = 1000
$port.NewLine = "`r"
try {
    $port.Open()
} catch {
    Write-Output "OPEN_FAIL: $_"
    exit 1
}

Start-Sleep -Milliseconds 300
$buf = ""
# 先清空并读取当前输出
$deadline = (Get-Date).AddMilliseconds($WaitMs)
while ((Get-Date) -lt $deadline) {
    try {
        $buf += $port.ReadExisting()
    } catch { }
    Start-Sleep -Milliseconds 200
}

if ($Send -ne "") {
    $port.Write("`r")
    Start-Sleep -Milliseconds 500
    $port.Write($Send + "`r")
    $deadline = (Get-Date).AddMilliseconds($WaitMs)
    while ((Get-Date) -lt $deadline) {
        try { $buf += $port.ReadExisting() } catch { }
        Start-Sleep -Milliseconds 200
    }
}

$port.Close()
Write-Output "===== SERIAL OUTPUT ====="
Write-Output $buf
