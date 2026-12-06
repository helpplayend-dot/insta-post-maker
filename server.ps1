# 인스타 게시물 메이커를 내 컴퓨터(localhost)에서만 열어 주는 작은 서버입니다.
$Root = $PSScriptRoot
$Port = 8765
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
try { $l.Start() } catch { Start-Process "http://localhost:$Port/"; exit }
Start-Process "http://localhost:$Port/"
Write-Host "실행 중입니다: http://localhost:$Port/  (사용이 끝나면 이 창을 닫으세요)"
while ($l.IsListening) {
  $ctx = $l.GetContext()
  $p = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
  if (-not $p) { $p = 'index.html' }
  $f = [IO.Path]::GetFullPath((Join-Path $Root $p))
  if ($f.StartsWith($Root) -and $f.EndsWith('.html') -and (Test-Path $f -PathType Leaf)) {
    $b = [IO.File]::ReadAllBytes($f)
    $ctx.Response.ContentType = 'text/html; charset=utf-8'
    $ctx.Response.OutputStream.Write($b, 0, $b.Length)
  } else { $ctx.Response.StatusCode = 404 }
  $ctx.Response.Close()
}
