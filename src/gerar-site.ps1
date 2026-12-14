# Gera site/index.html (arquivo único, imagens embutidas) a partir de src/index.html e src/assets.
# Uso (Windows PowerShell):  powershell -ExecutionPolicy Bypass -File src\gerar-site.ps1
param([string]$Root = $PSScriptRoot, [string]$OutFile = (Join-Path (Split-Path $PSScriptRoot -Parent) 'site\index.html'))
Add-Type -AssemblyName PresentationCore, WindowsBase
$ErrorActionPreference = 'Stop'

function Get-Scaled($path, $max){
  $s=[IO.File]::OpenRead($path); $d=[Windows.Media.Imaging.BitmapDecoder]::Create($s,'PreservePixelFormat','OnLoad'); $f=$d.Frames[0]; $s.Close()
  $k=[Math]::Min(1.0, $max / [Math]::Max($f.PixelWidth,$f.PixelHeight))
  if($k -lt 1){ $t=New-Object Windows.Media.Imaging.TransformedBitmap($f,(New-Object Windows.Media.ScaleTransform($k,$k))); return $t }
  return $f
}
function Get-DataUri($bmp, $kind){
  if($kind -eq 'jpg'){ $e=New-Object Windows.Media.Imaging.JpegBitmapEncoder; $e.QualityLevel=80; $mime='image/jpeg' }
  else { $e=New-Object Windows.Media.Imaging.PngBitmapEncoder; $mime='image/png' }
  $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
  $ms=New-Object IO.MemoryStream; $e.Save($ms)
  return "data:$mime;base64," + [Convert]::ToBase64String($ms.ToArray())
}

$html=[IO.File]::ReadAllText((Join-Path $Root 'index.html'))
$A=Join-Path $Root 'assets'
$IMG=[ordered]@{}
foreach($p in 'brownie','cookie','empada','esfirras','monteiro-lopes','torta-fria'){
  $IMG["produtos/$p.webp"]=Get-DataUri (Get-Scaled "$A\produtos\$p.webp" 900) 'jpg'
}
$IMG['rayssa-e-monique.jpg']=Get-DataUri (Get-Scaled "$A\rayssa-e-monique.jpg" 720) 'jpg'
$IMG['logo-das-manas.png']=Get-DataUri (Get-Scaled "$A\logo-das-manas.png" 440) 'png'
$fav=Get-DataUri (Get-Scaled "$A\favicon-32.png" 32) 'png'
$touch=Get-DataUri (Get-Scaled "$A\apple-touch-icon.png" 180) 'png'

# ícones da aba
$html=[regex]::Replace($html,'(?m)^<link rel="icon"[^\n]*favicon-192[^\n]*\r?\n','')
$html=$html.Replace('href="assets/favicon-32.png"',"href=""$fav""").Replace('href="assets/apple-touch-icon.png"',"href=""$touch""")

# <img src="assets/..."> -> preenchidas por script (cada imagem aparece uma única vez no arquivo)
$blank='data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7'
$html=[regex]::Replace($html,'src="assets/([^"]+)"',{ param($m) $k=$m.Groups[1].Value; if(-not $IMG.Contains($k)){ throw "imagem sem dados: $k" }; "src=""$blank"" data-img=""$k""" })
# imagens usadas pelo JavaScript
$html=[regex]::Replace($html,'P\+"([^"]+)"',{ param($m) "IMG[""produtos/$($m.Groups[1].Value)""]" })
$html=$html.Replace('img:"assets/logo-das-manas.png"','img:IMG["logo-das-manas.png"]')
$html=[regex]::Replace($html,'(?m)^const P = "assets/produtos/";\s*\r?\n','')
if($html -match 'assets/'){ $left=([regex]::Matches($html,'.{0,40}assets/.{0,40}') | % Value) -join "`n"; throw "restou referência a assets:`n$left" }

# dicionário de imagens no <head> + preenchimento logo após o HTML
$json=($IMG.GetEnumerator() | % { '"{0}":"{1}"' -f $_.Key,$_.Value }) -join ",`n"
$head="<script>window.IMG={`n$json`n};document.documentElement.style.setProperty('--logo-mask','url('+IMG['logo-das-manas.png']+')');</script>`n</head>"
$html=$html.Replace('</head>',$head)
$fill='<script>document.querySelectorAll("img[data-img]").forEach(function(i){i.src=IMG[i.dataset.img];});</script>'
$idx=$html.LastIndexOf('<script>'); if($idx -lt 0){ throw 'sem script principal' }
$html=$html.Insert($idx,$fill+"`n")

[IO.File]::WriteAllText($OutFile,$html,(New-Object Text.UTF8Encoding $false))
"{0:N0} KB" -f ((Get-Item $OutFile).Length/1KB)
