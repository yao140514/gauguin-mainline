# 通过 USB 网络把 rootfs 镜像推送到手机的 initramfs（手机端先执行 nc -l -p 8000 > 文件）
param(
    [string]$File = "C:\Users\yao14\Documents\Trae-CN\temp_20261204_01\out\ubuntu-rootfs-2g.img.gz",
    [string]$DeviceIp = "172.16.42.1",
    [int]$Port = 8000
)
if (!(Test-Path $File)) { throw "文件不存在: $File" }
$size = (Get-Item $File).Length
"发送 $([math]::Round($size/1MB,1)) MB -> ${DeviceIp}:${Port}"

$client = [System.Net.Sockets.TcpClient]::new()
try { $client.Connect($DeviceIp, $Port) } catch { throw "连接失败（手机端 nc 没起来？IP 不对？）: $($_.Exception.Message)" }
$client.SendTimeout = 60000
$stream = $client.GetStream()
$fs = [System.IO.File]::OpenRead($File)
$buf = New-Object byte[] (1MB)
$sent = 0
$sw = [System.Diagnostics.Stopwatch]::StartNew()
while (($n = $fs.Read($buf, 0, $buf.Length)) -gt 0) {
    $stream.Write($buf, 0, $n)
    $sent += $n
    if ($sw.ElapsedMilliseconds -gt 500) {
        $mb = $sent / 1MB
        $speed = $mb / $sw.Elapsed.TotalSeconds
        Write-Progress -Activity "发送中" -Status ("{0:N1} / {1:N1} MB  ({2:N1} MB/s)" -f $mb, ($size/1MB), $speed) `
            -PercentComplete (($sent / $size) * 100)
        $sw.Restart()
    }
}
$stream.Flush()
$client.Client.Shutdown([System.Net.Sockets.SocketShutdown]::Send)
$fs.Close()
$client.Close()
Write-Progress -Activity "发送中" -Completed
"完成: $([math]::Round($sent/1MB,1)) MB"
