@echo off
chcp 65001
setlocal

set "DOMAIN=txt.fxxkwall.dpdns.org"
set "TOKEN=kankan"

rem 检查是否提供了文件参数
if "%~1"=="" (
    echo 请拖放文件到本脚本上
    pause
    exit /b 1
)

rem 检查文件是否存在
if not exist "%~1" (
    echo 文件不存在: %~1
    pause
    exit /b 1
)

rem 获取文件名
set "FILENAME=%~nx1"
set "FILEPATH=%~1"

echo 正在上传文件: %FILENAME%

rem 使用 PowerShell 发送 POST 请求，将文件内容放在请求体中
powershell -command "try { $content = Get-Content -Path '%FILEPATH%' -Raw -Encoding UTF8; $url = \"https://%DOMAIN%/%FILENAME%?token=%TOKEN%\"; $body = [System.Text.Encoding]::UTF8.GetBytes($content); $req = [System.Net.WebRequest]::Create($url); $req.Method = 'POST'; $req.ContentType = 'text/plain; charset=utf-8'; $req.ContentLength = $body.Length; $stream = $req.GetRequestStream(); $stream.Write($body, 0, $body.Length); $stream.Close(); $resp = $req.GetResponse(); $reader = New-Object System.IO.StreamReader($resp.GetResponseStream()); $result = $reader.ReadToEnd(); $reader.Close(); Write-Host \"上传成功\"; Write-Host $result } catch { Write-Host \"上传失败: $_\"; exit 1 }"

if errorlevel 1 (
    echo 上传失败
    pause
    exit /b 1
)

endlocal
echo 更新数据完成,倒数5秒后自动关闭窗口...
timeout /t 5 >nul
exit