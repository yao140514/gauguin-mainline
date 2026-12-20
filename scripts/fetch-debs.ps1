# 并行下载 .deb 包（Windows 侧，走系统代理/直连均可）
param(
    [string]$List = "C:\Users\yao14\Documents\Trae-CN\temp_20261204_01\wayland-pkgs\dl-list.txt",
    [string]$OutDir = "C:\Users\yao14\Documents\Trae-CN\temp_20261204_01\wayland-pkgs\debs",
    [int]$Threads = 16
)
$base = "http://ports.ubuntu.com/ubuntu-ports/"
New-Item -ItemType Directory -Force $OutDir | Out-Null
$paths = Get-Content $List | Where-Object { $_.Trim() -ne "" }
"待下载: $($paths.Count) 个"

$paths | ForEach-Object -Parallel {
    $p = $_.Trim()
    $dst = Join-Path $using:OutDir (Split-Path $p -Leaf)
    if (Test-Path $dst) { return }
    $url = $using:base + $p
    for ($i = 0; $i -lt 3; $i++) {
        try {
            Invoke-WebRequest -Uri $url -OutFile $dst -TimeoutSec 120 -ErrorAction Stop
            return
        } catch {
            Start-Sleep -Seconds 2
        }
    }
    Write-Output "FAIL $url"
} -ThrottleLimit $Threads

$files = Get-ChildItem $OutDir -Filter *.deb
$size = ($files | Measure-Object Length -Sum).Sum / 1MB
"完成: $($files.Count) 个文件, {0:N1} MB" -f $size
